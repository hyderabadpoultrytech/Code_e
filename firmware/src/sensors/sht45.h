#ifndef SHT45_H
#define SHT45_H

#include <Arduino.h>

class SHT45Sensor {
public:
    void begin() {
        // Initialize I2C for SHT45
        Serial.println("SHT45 initialized.");
    }

    float readTemperature() {
        // Stub: return a realistic dummy value
        return 28.5 + ((random(0, 10) - 5) * 0.1);
    }

    float readHumidity() {
        // Stub: return a realistic dummy value
        return 65.0 + ((random(0, 10) - 5) * 0.1);
    }
};

#endif // SHT45_H
