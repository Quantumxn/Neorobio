#!/bin/bash

# Cron Job Setup for Scheduled AI Tasks
# Sets up automated AI task scheduling

set -e

echo "⏰ Cron Job Setup for AI Tasks"
echo "=============================="
echo ""

# Check if running as root (needed for system-wide cron)
if [ "$EUID" -eq 0 ]; then
    CRON_FILE="/etc/crontab"
    USE_SUDO=""
else
    CRON_FILE="$HOME/.crontab"
    USE_SUDO=""
    echo "ℹ️  Setting up user cron (not system-wide)"
fi

# Create AI task script
AI_CRON_SCRIPT="$HOME/ai_cron_task.sh"

cat > "$AI_CRON_SCRIPT" << 'CRONEOF'
#!/bin/bash

# AI Cron Task Script
# This script runs AI tasks on schedule

# Load AI environment
if [ -f "$HOME/ai_env_config.sh" ]; then
    source "$HOME/ai_env_config.sh"
fi

# Configuration
AI_SCRIPT="${1:-$HOME/run_ai_model.py}"
INPUT_FILE="${2:-$HOME/input.txt}"
OUTPUT_FILE="${3:-$HOME/output_$(date +%Y%m%d_%H%M%S).txt}"
LOG_FILE="$HOME/logs/ai_cron_$(date +%Y%m%d).log"

# Create logs directory
mkdir -p "$HOME/logs"

# Log start
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting AI cron task" >> "$LOG_FILE"
echo "   Script: $AI_SCRIPT" >> "$LOG_FILE"
echo "   Input: $INPUT_FILE" >> "$LOG_FILE"
echo "   Output: $OUTPUT_FILE" >> "$LOG_FILE"

# Run AI task
if python3 "$AI_SCRIPT" "$INPUT_FILE" "$OUTPUT_FILE" >> "$LOG_FILE" 2>&1; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✅ Task completed successfully" >> "$LOG_FILE"
    exit 0
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ❌ Task failed" >> "$LOG_FILE"
    exit 1
fi
CRONEOF

chmod +x "$AI_CRON_SCRIPT"
echo "✅ Created cron task script: $AI_CRON_SCRIPT"

# Interactive cron setup
echo ""
echo "📋 Schedule Options:"
echo "   1. Every hour"
echo "   2. Every day at 2 AM"
echo "   3. Every week (Sunday at 2 AM)"
echo "   4. Custom schedule"
echo "   5. Skip (manual setup)"
echo ""
read -p "Select option (1-5): " choice

case $choice in
    1)
        CRON_SCHEDULE="0 * * * *"
        SCHEDULE_DESC="Every hour"
        ;;
    2)
        CRON_SCHEDULE="0 2 * * *"
        SCHEDULE_DESC="Every day at 2 AM"
        ;;
    3)
        CRON_SCHEDULE="0 2 * * 0"
        SCHEDULE_DESC="Every Sunday at 2 AM"
        ;;
    4)
        echo ""
        echo "Enter cron schedule (minute hour day month weekday):"
        echo "Example: '0 2 * * *' = Every day at 2 AM"
        read -p "Schedule: " CRON_SCHEDULE
        SCHEDULE_DESC="Custom: $CRON_SCHEDULE"
        ;;
    5)
        echo "Skipping automatic setup."
        echo "Add manually with: crontab -e"
        exit 0
        ;;
    *)
        echo "Invalid option. Skipping."
        exit 1
        ;;
esac

# Add to crontab
CRON_ENTRY="$CRON_SCHEDULE $AI_CRON_SCRIPT"

if [ "$EUID" -eq 0 ]; then
    # System-wide cron
    CRON_ENTRY="$CRON_SCHEDULE root $AI_CRON_SCRIPT"
    if ! grep -q "$AI_CRON_SCRIPT" "$CRON_FILE"; then
        echo "$CRON_ENTRY" >> "$CRON_FILE"
        echo "✅ Added to system crontab: $CRON_FILE"
    else
        echo "ℹ️  Entry already exists in crontab"
    fi
else
    # User cron
    (crontab -l 2>/dev/null | grep -v "$AI_CRON_SCRIPT"; echo "$CRON_ENTRY") | crontab -
    echo "✅ Added to user crontab"
fi

echo ""
echo "✅ Cron job configured!"
echo "   Schedule: $SCHEDULE_DESC"
echo "   Script: $AI_CRON_SCRIPT"
echo "   Logs: $HOME/logs/"
echo ""
echo "📋 Useful commands:"
echo "   View cron jobs: crontab -l"
echo "   Edit cron jobs: crontab -e"
echo "   View logs: tail -f $HOME/logs/ai_cron_*.log"
echo ""
