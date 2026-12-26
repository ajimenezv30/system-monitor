#!/bin/bash
# Logs temperature readings published by the ESP32 over MQTT.
# Credentials come from the environment (see systemd/mqtt-logger.service).
: "${MQTT_USER:?MQTT_USER is not set}"
: "${MQTT_PASS:?MQTT_PASS is not set}"

LOG_FILE="esp32.log"
TOPIC="home/esp32/temperature"

mosquitto_sub -h localhost -u "$MQTT_USER" -P "$MQTT_PASS" -t "$TOPIC" | while read -r value; do
  echo "$(date '+%Y-%m-%d %H:%M:%S') | esp32 temp: ${value} C" | tee -a "$LOG_FILE"
done
