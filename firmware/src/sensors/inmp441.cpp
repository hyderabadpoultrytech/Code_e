#include "sensors/inmp441.h"
#include <driver/i2s.h>
#include <math.h>

#define I2S_PORT I2S_NUM_0
#define SAMPLE_RATE 16000
#define READ_LEN 1024

INMP441Sensor::INMP441Sensor(uint8_t bclk, uint8_t ws, uint8_t data) 
    : bclkPin(bclk), wsPin(ws), dataPin(data), currentStressDb(40.0) {}

void INMP441Sensor::begin() {
    i2s_config_t i2s_config = {
        .mode = (i2s_mode_t)(I2S_MODE_MASTER | I2S_MODE_RX),
        .sample_rate = SAMPLE_RATE,
        .bits_per_sample = I2S_BITS_PER_SAMPLE_32BIT,
        .channel_format = I2S_CHANNEL_FMT_ONLY_LEFT,
        .communication_format = I2S_COMM_FORMAT_STAND_I2S,
        .intr_alloc_flags = ESP_INTR_FLAG_LEVEL1,
        .dma_buf_count = 8,
        .dma_buf_len = 64,
        .use_apll = false,
        .tx_desc_auto_clear = false,
        .fixed_mclk = 0
    };

    i2s_pin_config_t pin_config = {
        .bck_io_num = bclkPin,
        .ws_io_num = wsPin,
        .data_out_num = I2S_PIN_NO_CHANGE,
        .data_in_num = dataPin
    };

    i2s_driver_install(I2S_PORT, &i2s_config, 0, NULL);
    i2s_set_pin(I2S_PORT, &pin_config);
    i2s_zero_dma_buffer(I2S_PORT);

    // Create FreeRTOS task pinned to core 0 for audio processing
    xTaskCreatePinnedToCore(
        i2sReadTask,
        "I2S_Read_Task",
        4096,
        this,
        1, // Priority
        NULL,
        0  // Core 0
    );
    
    Serial.println("INMP441 I2S initialized and task started.");
}

float INMP441Sensor::getStressLevel() {
    return currentStressDb;
}

void INMP441Sensor::i2sReadTask(void *pvParameters) {
    INMP441Sensor *sensor = (INMP441Sensor *)pvParameters;
    size_t bytesRead;
    int32_t i2sData[READ_LEN / 4]; // 32-bit samples

    for (;;) {
        // Block until DMA buffer has data
        esp_err_t result = i2s_read(I2S_PORT, &i2sData, READ_LEN, &bytesRead, portMAX_DELAY);
        
        if (result == ESP_OK && bytesRead > 0) {
            int samples = bytesRead / 4;
            double sumSq = 0.0;
            
            for (int i = 0; i < samples; i++) {
                // Shift to get 24-bit effective data, simple RMS
                int32_t val = i2sData[i] >> 8; 
                sumSq += ((double)val * val);
            }
            
            double rms = sqrt(sumSq / samples);

            // Guard against log10(0)
            if (rms < 1) rms = 1;

            // Simple proxy for dB SPL calculation
            double db = 20.0 * log10(rms) - 20.0; 
            
            // Optional: Basic thresholding or filtering here
            sensor->currentStressDb = (float)db; 
        }
        
        // Yield just slightly just in case
        vTaskDelay(10 / portTICK_PERIOD_MS);
    }
}
