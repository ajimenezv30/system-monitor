#system-monitor
A small Bash script that logs disk usage, memory usage and CPU load average with a timestamp. Built on Ubuntu 26.04 while learning Linux.
## Usage

    chmod +x monitor.sh
    ./monitor.sh

Each run prints one line and appends it to `monitor.log`:

    2026-12-22 20:23:18 | disk: 8% | mem: 2236/6651 MB | load: 0.11, 0.08, 0.07

## How it works

- `df` reads disk usage of `/`
- `free` reads memory usage
- `uptime` reads the load average
- `awk` extracts the values and `tee -a` prints and appends to the log

## Roadmap

- [ ] Run automatically with cron or a systemd timer
- [ ] Add temperature reading
- [ ] Add alerts when usage passes a threshold
- [ ] Add ESP32 sensor data over WiFi
