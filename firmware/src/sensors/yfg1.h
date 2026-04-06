#ifndef YFG1_H
#define YFG1_H

#include <Arduino.h>

class YFG1Sensor {
private:
    uint8_t pin;
    volatile uint32_t pulseCount;
    unsigned long lastReadTime;

public:
    YFG1Sensor(uint8_t interruptPin) : pin(interruptPin), pulseCount(0), lastReadTime(0) {}

    void incrementPulse() {
        pulseCount++;
    }

    void begin() {
        pinMode(pin, INPUT_PULLUP);
        // Note: attachInterrupt should be called in main.cpp wrapper
        Serial.println("YFG1 initialized.");
        lastReadTime = millis();
    }

    float readFlowLtrPerMin() {
        unsigned long currentMillis = millis();
        // Calculate flow based on pulses over time
        // Stub: return dummy value
        float flow = 1.5 + ((random(0, 10) - 5) * 0.05);
        pulseCount = 0; // reset for next measure
        lastReadTime = currentMillis;
        return flow;
    }
};

#endif // YFG1_H
