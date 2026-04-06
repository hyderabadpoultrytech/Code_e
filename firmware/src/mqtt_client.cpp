#include "mqtt_client.h"
#include <ArduinoJson.h>

// Placeholders for AWS IoT Certificates
static const char AWS_CERT_CA[] PROGMEM = R"EOF(
-----BEGIN CERTIFICATE-----
...
-----END CERTIFICATE-----
)EOF";

static const char AWS_CERT_CRT[] PROGMEM = R"KEY(
-----BEGIN CERTIFICATE-----
...
-----END CERTIFICATE-----
)KEY";

static const char AWS_CERT_PRIVATE[] PROGMEM = R"KEY(
-----BEGIN RSA PRIVATE KEY-----
...
-----END RSA PRIVATE KEY-----
)KEY";

PoultryMQTTClient::PoultryMQTTClient(const char* wifiSsid, const char* wifiPass, const char* endpoint, const char* id)
    : ssid(wifiSsid), password(wifiPass), awsEndpoint(endpoint), deviceId(id), client(net) {}

void PoultryMQTTClient::begin() {
    connectWiFi();

    net.setCACert(AWS_CERT_CA);
    net.setCertificate(AWS_CERT_CRT);
    net.setPrivateKey(AWS_CERT_PRIVATE);

    client.setServer(awsEndpoint, 8883);
    connectMQTT();
}

void PoultryMQTTClient::connectWiFi() {
    Serial.print("Connecting to Wi-Fi...");
    WiFi.begin(ssid, password);
    while (WiFi.status() != WL_CONNECTED) {
        delay(500);
        Serial.print(".");
    }
    Serial.println("\nWi-Fi Connected.");
}

void PoultryMQTTClient::connectMQTT() {
    while (!client.connected()) {
        Serial.print("Connecting to AWS IoT...");
        if (client.connect(deviceId)) {
            Serial.println("Connected.");
        } else {
            Serial.print("Failed, rc=");
            Serial.print(client.state());
            Serial.println(" Retrying in 5s...");
            delay(5000);
        }
    }
}

void PoultryMQTTClient::loop() {
    if (!client.connected()) {
        connectMQTT();
    }
    client.loop();
}

bool PoultryMQTTClient::publishTelemetry(float temp, float hum, float nh3, float flow, float stressDb) {
    if (!client.connected()) return false;

    StaticJsonDocument<200> doc;
    doc["device_id"] = deviceId;
    doc["timestamp"] = "2023-10-01T12:00:00Z"; // In a real scenario, use NTP or omit if AWS adds it
    doc["temperature"] = temp;
    doc["humidity"] = hum;
    doc["ammonia_ppm"] = nh3;
    doc["water_flow"] = flow;
    doc["stress_level"] = stressDb;

    char payload[256];
    serializeJson(doc, payload);

    String topic = String("telemetry/sensor/") + deviceId;
    
    Serial.print("Publishing: ");
    Serial.println(payload);
    
    return client.publish(topic.c_str(), payload);
}
