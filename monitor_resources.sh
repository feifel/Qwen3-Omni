#!/bin/bash

echo "=========================================="
echo "SYSTEM RESOURCE MONITORING"
echo "=========================================="
echo ""

echo "1. MEMORY (RAM) USAGE:"
echo "----------------------------------------"
free -h
echo ""

echo "2. DISK I/O STATISTICS (SSD Activity):"
echo "----------------------------------------"
if command -v iostat &> /dev/null; then
    iostat -x 1 2 | tail -n +4
else
    echo "iostat not available. Install with: sudo apt-get install sysstat"
fi
echo ""

echo "3. DOCKER CONTAINER STATS:"
echo "----------------------------------------"
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.BlockIO}}"
echo ""

echo "4. DOCKER SYSTEM INFO:"
echo "----------------------------------------"
docker system df
echo ""

echo "5. SWAP USAGE:"
echo "----------------------------------------"
swapon --show
echo ""
cat /proc/meminfo | grep -E "SwapTotal|SwapFree|SwapCached"
echo ""

echo "6. TOP PROCESSES BY MEMORY:"
echo "----------------------------------------"
ps aux --sort=-%mem | head -n 11
echo ""

echo "7. DISK USAGE:"
echo "----------------------------------------"
df -h | grep -E "Filesystem|/$|/home"
echo ""

echo "=========================================="
echo "CONTINUOUS MONITORING (Press Ctrl+C to stop)"
echo "=========================================="
echo ""
echo "Monitoring every 2 seconds..."
echo ""

while true; do
    clear
    echo "=== LIVE MONITORING ($(date)) ==="
    echo ""
    echo "MEMORY:"
    free -h | grep -E "Mem:|Swap:"
    echo ""
    echo "DOCKER CONTAINERS:"
    docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.BlockIO}}"
    echo ""
    if command -v iostat &> /dev/null; then
        echo "DISK I/O:"
        iostat -x 1 1 | tail -n +4 | head -n 10
    fi
    sleep 2
done
