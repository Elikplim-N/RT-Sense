/*
  T-Sense Gateway Firmware
  ESP32 + DS18B20 Temperature Monitor
  
  Features:
  1. Serial JSON output for Desktop Dashboard (USB)
  2. Local Web Server for Mobile Dashboard (Wi-Fi)
*/

#include <WiFi.h>
#include <WebServer.h>
#include <OneWire.h>
#include <DallasTemperature.h>
#include <ArduinoJson.h>

// --- CONFIGURATION ---
const char* ssid = "YOUR_WIFI_SSID";
const char* password = "YOUR_WIFI_PASSWORD";
const int SENSOR_PIN = 4; // GPIO4 (D4) for DS18B20 data

// --- OBJECTS ---
OneWire oneWire(SENSOR_PIN);
DallasTemperature sensors(&oneWire);
WebServer server(80);

float currentTemp = 0.0;
unsigned long lastMeasureTime = 0;
const int measureInterval = 2000; // 2 seconds

void setup() {
  Serial.begin(115200);
  
  // Initialize DS18B20
  sensors.begin();
  
  // Connect to Wi-Fi
  Serial.print("Connecting to WiFi...");
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nWiFi Connected!");
  Serial.print("IP Address: ");
  Serial.println(WiFi.localIP());

  // API Route for Mobile App
  server.on("/data", HTTP_GET, []() {
    StaticJsonDocument<200> doc;
    doc["temp"] = currentTemp;
    doc["status"] = "STABLE";
    doc["device"] = "T-Sense Gateway v1";
    
    String json;
    serializeJson(doc, json);
    server.send(200, "application/json", json);
  });

  server.begin();
}

void loop() {
  server.handleClient();
  
  unsigned long now = millis();
  if (now - lastMeasureTime >= measureInterval) {
    lastMeasureTime = now;
    
    // Read Temperature
    sensors.requestTemperatures();
    currentTemp = sensors.getTempCByIndex(0);
    
    // 1. Output JSON to Serial for Desktop App
    StaticJsonDocument<200> serialDoc;
    serialDoc["t"] = currentTemp;
    serialDoc["h"] = 0; // Humidity if you add DHT
    serialDoc["s"] = "ACTIVE";
    
    serializeJson(serialDoc, Serial);
    Serial.println(); // New line for parser
  }
}
