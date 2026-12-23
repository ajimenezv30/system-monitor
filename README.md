# system-monitor

A small Bash tool that logs disk usage, memory usage, CPU load and CPU temperature with a timestamp, and flags an `ALERT` when a value passes its threshold. Built on Ubuntu 26.04 while learning Linux.

## Usage

    chmod +x monitor.sh
    ./monitor.sh

Each run prints one line and appends it to `monitor.log`:

    2026-12-22 21:18:32 | disk: 8% | mem: 3082/6651 MB | load: 0.18, 0.29, 0.27 | temp: +38.5°C | OK

## Thresholds

Defaults are disk 80%, memory 85% and CPU temperature 80°C. Override them per run:

    DISK_MAX=5 ./monitor.sh

which logs `| ALERT: disk` when a value is exceeded.

## Run automatically

Add this line with `crontab -e` to log every minute:

    * * * * * cd /path/to/system-monitor && ./monitor.sh > /dev/null

## How it works

- `df`, `free` and `uptime` read disk, memory and load
- `sensors` (from `lm-sensors`) reads the CPU temperature
- `awk` extracts the values and `if` compares them with the thresholds
- `tee -a` prints the line and appends it to the log

## Roadmap

- [x] Run automatically with cron
- [x] Add temperature reading
- [x] Add alerts when usage passes a threshold
- [ ] Add ESP32 sensor data over WiFi
