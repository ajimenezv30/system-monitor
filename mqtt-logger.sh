#!/bin/bash
# mqtt-logger.sh - logs every ESP32 temperature reading with a timestamp

LOG_FILE="esp32.log"
TOPIC="home/esp32/temperature"

mosquitto_sub -h localhost -t "$TOPIC" | while read -r value; do
  echo "$(date '+%Y-%m-%d %H:%M:%S') | esp32 temp: ${value} C" | tee -a "$LOG_FILE"
done
