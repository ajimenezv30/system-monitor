#!/bin/bash
# monitor.sh - logs disk, memory, CPU load and CPU temperature with a timestamp

LOG_FILE="monitor.log"

timestamp=$(date '+%Y-%m-%d %H:%M:%S')
disk_used=$(df -h / | awk 'NR==2 {print $5}')
mem_used=$(free -m | awk '/Mem:/ {printf "%d/%d MB", $3, $2}')
load=$(uptime | awk -F'load average: ' '{print $2}')
cpu_temp=$(sensors | awk '/Tctl:/ {print $2}')

echo "$timestamp | disk: $disk_used | mem: $mem_used | load: $load | temp: $cpu_temp" | tee -a "$LOG_FILE"
