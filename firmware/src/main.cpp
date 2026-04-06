#include <Arduino.h>
#include "mqtt_client.h"
#include "sensors/sht45.h"
#include "sensors/mq137.h"
#include "sensors/yfg1.h"
#include "sensors/inmp441.h"

// Configuration
const char* WIFI_SSID = "POULTRY_FARM_WIFI";
const char* WIFI_PASS = "securepassword";
const char* AWS_ENDPOINT = "a1b2c3d4e5f6g7-ats.iot.us-east-1.amazonaws.com";
const char* DEVICE_ID = "esp32-barn1-aabbcc";

// Intervals
const unsigned long PUBLISH_INTERVAL_MS = 10000;
unsigned long lastPublishTime = 0;

// Hardware Definitions
#define I2S_BCLK_PIN  4
#define I2S_WS_PIN    5
#define I2S_DATA_PIN  6
#define MQ137_PIN     34
#define YFG1_PIN      7

// Objects
PoultryMQTTClient *mqttClient;
SHT45Sensor sht45;
MQ137Sensor mq137(MQ137_PIN);
YFG1Sensor yfg1(YFG1_PIN);
INMP441Sensor inmp441(I2S_BCLK_PIN, I2S_WS_PIN, I2S_DATA_PIN);

// Interrupt Service Routine for Water Flow
void IRAM_ATTR flowInterrupt() {
    yfg1.incrementPulse();
}

void setup() {
    Serial.begin(115200);
    delay(1000); // Give serial console time to open

    Serial.println("--- PoultryGuard Pro Firmware Booting ---");

    // Initialize sensors
    sht45.begin();
    mq137.begin();
    
    yfg1.begin();
    attachInterrupt(digitalPinToInterrupt(YFG1_PIN), flowInterrupt, FALLING);

    // This sets up the FreeRTOS task internally
    inmp441.begin();

    // Setup MQTT & WiFi
    mqttClient = new PoultryMQTTClient(WIFI_SSID, WIFI_PASS, AWS_ENDPOINT, DEVICE_ID);
    mqttClient->begin();
}

void loop() {
    // Maintain MQTT connection and process incoming callbacks
    mqttClient->loop();

    unsigned long currentMillis = millis();
    if (currentMillis - lastPublishTime >= PUBLISH_INTERVAL_MS) {
        lastPublishTime = currentMillis;

        // Collect Data
        float t = sht45.readTemperature();
        float h = sht45.readHumidity();
        float nh3 = mq137.readAmmoniaPPM();
        float flow = yfg1.readFlowLtrPerMin();
        
        // I2S Task is running on another core, just grab the latest processed value
        float stress = inmp441.getStressLevel();

        // Publish to AWS IoT Core
        mqttClient->publishTelemetry(t, h, nh3, flow, stress);
    }
}
