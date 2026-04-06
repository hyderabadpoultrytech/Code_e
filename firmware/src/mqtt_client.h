#ifndef MQTT_CLIENT_H
#define MQTT_CLIENT_H

#include <Arduino.h>
#include <WiFiClientSecure.h>
#include <PubSubClient.h>

class PoultryMQTTClient {
private:
    const char* ssid;
    const char* password;
    const char* awsEndpoint;
    const char* deviceId;

    WiFiClientSecure net;
    PubSubClient client;

    void connectWiFi();
    void connectMQTT();

public:
    PoultryMQTTClient(const char* wifiSsid, const char* wifiPass, const char* endpoint, const char* id);
    
    void begin();
    void loop();
    bool publishTelemetry(float temp, float hum, float nh3, float flow, float stressDb);
};

#endif // MQTT_CLIENT_H
