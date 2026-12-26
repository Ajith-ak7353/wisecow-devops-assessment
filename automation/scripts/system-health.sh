#!/bin/bash

# Resource thresholds
CPU_THRESHOLD=${CPU_THRESHOLD:-80}
MEM_THRESHOLD=${MEM_THRESHOLD:-80}
DISK_THRESHOLD=${DISK_THRESHOLD:-80}

# Log file configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/../logs"
LOG_FILE="$LOG_DIR/system-health.log"

mkdir -p "$LOG_DIR"

# Function to display and save log messages
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Function to check resource usage
check_threshold() {
    local resource=$1
    local usage=$2
    local threshold=$3

    if [ "$usage" -gt "$threshold" ]; then
        log_message "[ALERT] $resource usage: ${usage}% (Threshold: ${threshold}%)"
    else
        log_message "[OK] $resource usage: ${usage}%"
    fi
}

# Function to read CPU statistics
read_cpu() {
    read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

    CPU_IDLE=$((idle + iowait))
    CPU_TOTAL=$((user + nice + system + idle + iowait + irq + softirq + steal))
}

# Calculate CPU usage over one second
read_cpu
PREV_IDLE=$CPU_IDLE
PREV_TOTAL=$CPU_TOTAL

sleep 1

read_cpu

IDLE_DIFF=$((CPU_IDLE - PREV_IDLE))
TOTAL_DIFF=$((CPU_TOTAL - PREV_TOTAL))

CPU_USAGE=$((100 * (TOTAL_DIFF - IDLE_DIFF) / TOTAL_DIFF))

# Calculate memory usage
MEM_USAGE=$(free | awk '/^Mem:/ {printf "%d", ($2-$7)/$2*100}')

# Calculate root filesystem disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')

# Count running processes
PROCESS_COUNT=$(ps -e -o pid= | wc -l)

# Generate health report
log_message "========== SYSTEM HEALTH REPORT =========="
log_message "Hostname: $(hostname)"

check_threshold "CPU" "$CPU_USAGE" "$CPU_THRESHOLD"
check_threshold "Memory" "$MEM_USAGE" "$MEM_THRESHOLD"
check_threshold "Disk" "$DISK_USAGE" "$DISK_THRESHOLD"

log_message "Total processes: $PROCESS_COUNT"

log_message "Top 5 CPU-consuming processes:"

ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 | tee -a "$LOG_FILE"

log_message "========== END OF REPORT =========="
