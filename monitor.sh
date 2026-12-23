#!/bin/bash
# monitor.sh - logs disk, memory, CPU load and CPU temperature.
# Flags an ALERT when a value passes its threshold.

LOG_FILE="monitor.log"

# Thresholds (can be overridden: DISK_MAX=5 ./monitor.sh)
DISK_MAX="${DISK_MAX:-80}"   # percent
MEM_MAX="${MEM_MAX:-85}"     # percent
TEMP_MAX="${TEMP_MAX:-80}"   # degrees Celsius

timestamp=$(date '+%Y-%m-%d %H:%M:%S')
disk_pct=$(df / | awk 'NR==2 {gsub("%",""); print $5}')
mem_pct=$(free -m | awk '/Mem:/ {printf "%d", $3/$2*100}')
mem_used=$(free -m | awk '/Mem:/ {printf "%d/%d MB", $3, $2}')
load=$(uptime | awk -F'load average: ' '{print $2}')
cpu_temp=$(sensors | awk '/Tctl:/ {print $2}')
temp_num=$(sensors | awk '/Tctl:/ {gsub(/[+°C]/,"",$2); printf "%d", $2}')
temp_num="${temp_num:-0}"    # fallback if sensors is unavailable

alerts=""
if [ "$disk_pct" -gt "$DISK_MAX" ]; then alerts="$alerts disk"; fi
if [ "$mem_pct" -gt "$MEM_MAX" ]; then alerts="$alerts mem"; fi
if [ "$temp_num" -gt "$TEMP_MAX" ]; then alerts="$alerts temp"; fi

if [ -z "$alerts" ]; then status="OK"; else status="ALERT:$alerts"; fi

echo "$timestamp | disk: ${disk_pct}% | mem: $mem_used | load: $load | temp: $cpu_temp | $status" | tee -a "$LOG_FILE"
