#!/bin/bash

# AI Task Automation Script
# Runs AI tasks at specified intervals

set -e

# Load AI environment
if [ -f "ai_env_config.sh" ]; then
    source ai_env_config.sh
else
    echo "⚠️  AI environment config not found. Run ai_performance_tune.sh first."
    exit 1
fi

# Configuration
AI_SCRIPT="${1:-/path/to/your/ai_model.py}"
INPUT_FILE="${2:-input.txt}"
OUTPUT_FILE="${3:-output.txt}"
INTERVAL="${4:-3600}"  # Default: 1 hour in seconds

echo "🤖 AI Task Automation Script"
echo "============================"
echo ""
echo "Configuration:"
echo "   AI Script: $AI_SCRIPT"
echo "   Input File: $INPUT_FILE"
echo "   Output File: $OUTPUT_FILE"
echo "   Interval: $INTERVAL seconds ($(($INTERVAL / 60)) minutes)"
echo ""

# Check if AI script exists
if [ ! -f "$AI_SCRIPT" ]; then
    echo "⚠️  Warning: AI script not found at: $AI_SCRIPT"
    echo "   Creating example script..."
    
    cat > "$AI_SCRIPT" << 'PYEOF'
#!/usr/bin/env python3
"""Example AI Model Script"""
import sys
from datetime import datetime

def process_ai_task(input_file, output_file):
    """Process AI task"""
    print(f"[{datetime.now()}] Processing AI task...")
    print(f"   Input: {input_file}")
    print(f"   Output: {output_file}")
    
    # Your AI model code here
    # result = your_ai_model.process(input_file)
    # save_result(result, output_file)
    
    print(f"[{datetime.now()}] Task completed!")

if __name__ == '__main__':
    input_file = sys.argv[1] if len(sys.argv) > 1 else 'input.txt'
    output_file = sys.argv[2] if len(sys.argv) > 2 else 'output.txt'
    process_ai_task(input_file, output_file)
PYEOF
    chmod +x "$AI_SCRIPT"
    echo "   ✅ Created example script at: $AI_SCRIPT"
fi

# Create input file if it doesn't exist
if [ ! -f "$INPUT_FILE" ]; then
    echo "Creating sample input file: $INPUT_FILE"
    echo "Sample AI task input data" > "$INPUT_FILE"
fi

echo ""
echo "🔄 Starting automated AI task processing..."
echo "   Press Ctrl+C to stop"
echo ""

# Main automation loop
ITERATION=1
while true; do
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Iteration #$ITERATION"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Run AI script
    if python3 "$AI_SCRIPT" "$INPUT_FILE" "$OUTPUT_FILE"; then
        echo "✅ Task completed successfully"
    else
        echo "❌ Task failed with error code: $?"
    fi
    
    ITERATION=$((ITERATION + 1))
    
    echo ""
    echo "⏳ Waiting $INTERVAL seconds until next run..."
    echo ""
    sleep "$INTERVAL"
done
