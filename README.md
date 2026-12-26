# system-monitor

A small Bash toolkit for Linux that logs system health and ESP32 sensor readings. Built on Ubuntu 26.04 while learning Linux.

- `monitor.sh` logs disk usage, memory usage, CPU load and CPU temperature, and flags an `ALERT` when a value passes its threshold.
- `mqtt-logger.sh` subscribes to an MQTT topic and logs the temperature published by an ESP32 (see [esp32-temp-sender](https://github.com/ajimenezv30/esp32-temp-sender)).

## System monitor

    chmod +x monitor.sh
    ./monitor.sh

Each run prints one line and appends it to `monitor.log`:

    2026-12-22 21:18:32 | disk: 8% | mem: 3082/6651 MB | load: 0.18, 0.29, 0.27 | temp: +38.5°C | OK

### Thresholds

Defaults are disk 80%, memory 85% and CPU temperature 80°C. Override them per run:

    DISK_MAX=5 ./monitor.sh

which logs `| ALERT: disk` when a value is exceeded.

### Run automatically

Add this line with `crontab -e` to log every minute:

    * * * * * cd /path/to/system-monitor && ./monitor.sh > /dev/null

## MQTT logger

Logs every reading published by the ESP32 to `esp32.log`:

    ESP32 --WiFi/MQTT--> Mosquitto (Ubuntu) --> mqtt-logger.sh --> esp32.log

Requirements: `mosquitto` and `mosquitto-clients`.

    sudo apt install mosquitto mosquitto-clients
    chmod +x mqtt-logger.sh
    MQTT_USER=logger MQTT_PASS=your-password ./mqtt-logger.sh

Output:

    2026-12-24 15:56:32 | esp32 temp: 39.9 C

### Run as a service

`systemd/mqtt-logger.service` starts the logger at boot and restarts it if it fails. Edit `User`, `WorkingDirectory` and `ExecStart` to match your paths, then:

    sudo cp systemd/mqtt-logger.service /etc/systemd/system/
    sudo systemctl daemon-reload
    sudo systemctl enable --now mqtt-logger
    systemctl status mqtt-logger

## How it works

- `df`, `free` and `uptime` read disk, memory and load
- `sensors` (from `lm-sensors`) reads the CPU temperature
- `awk` extracts the values and `if` compares them with the thresholds
- `mosquitto_sub` receives the ESP32 messages and `while read` processes them one by one
- `tee -a` prints each line and appends it to the log

## Roadmap

- [x] Run automatically with cron
- [x] Add temperature reading
- [x] Add alerts when usage passes a threshold
- [x] Add ESP32 sensor data over WiFi and MQTT
- [x] Run the MQTT logger as a systemd service
- [x] MQTT authentication
- [ ] External sensor (BME280 or DHT22)

## Network note

The broker host needs a stable IP, because the ESP32 connects to it by address. If your router supports DHCP reservations, reserve the IP there. Otherwise set a static IP on the host with NetworkManager:

    nmcli connection modify "<wifi-name>" ipv4.method manual ipv4.addresses 192.168.0.102/24 ipv4.gateway 192.168.0.1 ipv4.dns "192.168.0.1,8.8.8.8"
    nmcli connection up "<wifi-name>"

## MQTT authentication

The broker rejects anonymous clients. Create one user per client (`-c` creates the file, so use it only for the first user):

    sudo mosquitto_passwd -c /etc/mosquitto/passwd esp32
    sudo mosquitto_passwd /etc/mosquitto/passwd logger

`/etc/mosquitto/conf.d/lan.conf`:

    listener 1883
    allow_anonymous false
    password_file /etc/mosquitto/passwd

`mqtt-logger.sh` reads `MQTT_USER` and `MQTT_PASS` from the environment. For the systemd service, keep them in a root-only file that the unit loads with `EnvironmentFile`:

    printf 'MQTT_USER=logger\nMQTT_PASS=<password>\n' | sudo tee /etc/mqtt-logger.env > /dev/null
    sudo chmod 600 /etc/mqtt-logger.env

This file lives outside the repository and must never be committed.
