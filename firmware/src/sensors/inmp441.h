#ifndef INMP441_H
#define INMP441_H

#include <Arduino.h>

class INMP441Sensor {
private:
    uint8_t bclkPin;
    uint8_t wsPin;
    uint8_t dataPin;
    float currentStressDb;

public:
    INMP441Sensor(uint8_t bclk, uint8_t ws, uint8_t data);
    
    void begin();
    
    // Returns the latest computed stress level (in "dB" or an arbitrary scale)
    float getStressLevel();

    // The freeRTOS task function needs to be static or standalone
    static void i2sReadTask(void *pvParameters);
};

#endif // INMP441_H
