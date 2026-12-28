#!/bin/bash

NUM=$#

if [ "$NUM" -eq 1  ]; then
echo "Linux Process Diagnostics"
echo "Hostname: $(hostname)"
echo "Current user: $USER"
echo "Script PID: $$"
echo "Date: $(date)"
echo "Uptime: $(uptime)"
echo "CPU: $(nproc)"
echo "RAM:"
free -h
echo
echo "=== Arguments ==="
echo "Scripts name: $0"
TARGET_PID=$1
echo "Target PID: $TARGET_PID"
echo "Process explore: "
ps -o pid,ppid,user,stat,ni,%cpu,%mem,rss,vsz,comm -p "$TARGET_PID"
else
    echo "Usage: ./process-diagnostic.sh <PID>"
    exit 1
fi
