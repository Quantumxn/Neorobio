#!/bin/bash

# System-Level Optimization Script for ThinkPad X13 (32GB RAM, Ryzen 5 Pro)
# AI-Friendly and High-Performance Mode Configuration

set -e

echo "🚀 System Optimization Script - ThinkPad X13"
echo "=============================================="
echo ""

# Check if running as root for system-level changes
if [ "$EUID" -ne 0 ]; then 
    echo "⚠️  Some operations require root privileges."
    echo "   Please run with sudo for full optimization."
    echo ""
fi

# 1. RAM and Swappiness Optimization
echo "📋 1. RAM and Swappiness Optimization"
echo "-------------------------------------"

CURRENT_SWAPPINESS=$(cat /proc/sys/vm/swappiness 2>/dev/null || echo "60")
echo "   Current swappiness: $CURRENT_SWAPPINESS"

if [ "$EUID" -eq 0 ]; then
    # Set swappiness to 10 for better RAM usage
    sysctl vm.swappiness=10
    echo "   ✅ Swappiness set to 10"
    
    # Make it permanent
    if ! grep -q "vm.swappiness=10" /etc/sysctl.conf; then
        echo "vm.swappiness=10" >> /etc/sysctl.conf
        echo "   ✅ Added to /etc/sysctl.conf (permanent)"
    else
        echo "   ℹ️  Already configured in /etc/sysctl.conf"
    fi
    
    # Additional memory optimizations
    sysctl vm.vfs_cache_pressure=50
    if ! grep -q "vm.vfs_cache_pressure=50" /etc/sysctl.conf; then
        echo "vm.vfs_cache_pressure=50" >> /etc/sysctl.conf
    fi
    echo "   ✅ VFS cache pressure optimized"
else
    echo "   ⚠️  Skipping (requires root)"
fi

# 2. CPU Performance Mode
echo ""
echo "📋 2. CPU Performance Mode"
echo "--------------------------"

if command -v cpupower &> /dev/null; then
    if [ "$EUID" -eq 0 ]; then
        # Set CPU governor to performance
        cpupower frequency-set --governor performance 2>/dev/null || echo "   ⚠️  Could not set CPU governor"
        echo "   ✅ CPU governor set to performance mode"
        
        # Get CPU info
        CPU_COUNT=$(nproc)
        echo "   ℹ️  CPU cores detected: $CPU_COUNT"
    else
        echo "   ⚠️  Skipping (requires root and cpupower)"
    fi
else
    echo "   ⚠️  cpupower not installed. Install with: sudo apt install linux-cpupower"
fi

# Alternative method using sysfs
if [ -w /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor ]; then
    echo "performance" > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null && \
    echo "   ✅ CPU governor set via sysfs" || echo "   ⚠️  Could not set via sysfs"
fi

# 3. I/O Scheduler Optimization (SSD)
echo ""
echo "📋 3. I/O Scheduler Optimization (SSD)"
echo "--------------------------------------"

# Find block devices
for device in /sys/block/sd* /sys/block/nvme*; do
    if [ -d "$device" ]; then
        DEVICE_NAME=$(basename "$device")
        SCHEDULER_FILE="$device/queue/scheduler"
        
        if [ -f "$SCHEDULER_FILE" ]; then
            CURRENT_SCHED=$(cat "$SCHEDULER_FILE" | grep -o '\[.*\]' | tr -d '[]')
            echo "   Device: $DEVICE_NAME, Current scheduler: $CURRENT_SCHED"
            
            if [ "$EUID" -eq 0 ]; then
                # Try 'none' first (best for NVMe), fallback to 'deadline' for SATA SSD
                if echo "none" > "$SCHEDULER_FILE" 2>/dev/null; then
                    echo "   ✅ Set to 'none' scheduler"
                elif echo "deadline" > "$SCHEDULER_FILE" 2>/dev/null; then
                    echo "   ✅ Set to 'deadline' scheduler"
                else
                    echo "   ⚠️  Could not change scheduler"
                fi
            else
                echo "   ⚠️  Skipping (requires root)"
            fi
        fi
    fi
done

# 4. Additional System Optimizations
echo ""
echo "📋 4. Additional System Optimizations"
echo "-------------------------------------"

if [ "$EUID" -eq 0 ]; then
    # Increase file descriptor limits
    if ! grep -q "fs.file-max = 2097152" /etc/sysctl.conf; then
        echo "fs.file-max = 2097152" >> /etc/sysctl.conf
        sysctl -p > /dev/null 2>&1
        echo "   ✅ File descriptor limit increased"
    fi
    
    # Network optimizations
    sysctl net.core.rmem_max=134217728 2>/dev/null || true
    sysctl net.core.wmem_max=134217728 2>/dev/null || true
    echo "   ✅ Network buffer sizes optimized"
    
    # Transparent huge pages (can help with large memory allocations)
    echo always > /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null && \
    echo "   ✅ Transparent huge pages enabled" || echo "   ⚠️  Could not enable THP"
else
    echo "   ⚠️  Skipping (requires root)"
fi

# 5. Display Current System Status
echo ""
echo "📋 5. Current System Status"
echo "---------------------------"
echo "   CPU Cores: $(nproc)"
echo "   Total RAM: $(free -h | awk '/^Mem:/ {print $2}')"
echo "   Available RAM: $(free -h | awk '/^Mem:/ {print $7}')"
echo "   Current Swappiness: $(cat /proc/sys/vm/swappiness 2>/dev/null || echo 'N/A')"

# Check if running on ThinkPad
if [ -f /sys/class/dmi/id/product_name ]; then
    PRODUCT=$(cat /sys/class/dmi/id/product_name)
    echo "   System: $PRODUCT"
fi

echo ""
echo "✅ System optimization completed!"
echo ""
echo "📋 Next Steps:"
echo "   1. Run AI performance tuning: ./ai_performance_tune.sh"
echo "   2. Set up automation: ./setup_automation.sh"
echo "   3. Configure Docker for AI: ./setup_docker_ai.sh"
echo ""
