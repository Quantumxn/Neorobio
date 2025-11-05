#!/bin/bash

# Master Setup Script - Complete AI System Optimization
# Runs all optimization scripts in sequence

set -e

echo "🚀 Complete AI System Optimization Setup"
echo "========================================="
echo ""
echo "This script will set up:"
echo "  1. System-level optimizations (RAM, CPU, I/O)"
echo "  2. AI performance tuning"
echo "  3. Automation scripts"
echo "  4. Docker configuration (optional)"
echo "  5. Cron job setup (optional)"
echo ""

read -p "Continue? (y/n): " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "Setup cancelled."
    exit 0
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Phase 1: System Optimization"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ "$EUID" -eq 0 ]; then
    ./system_optimize.sh
else
    echo "⚠️  System optimization requires root. Run manually:"
    echo "   sudo ./system_optimize.sh"
    echo ""
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Phase 2: AI Performance Tuning"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

./ai_performance_tune.sh

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Phase 3: Environment Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ -f "ai_env_config.sh" ]; then
    source ai_env_config.sh
    echo "✅ AI environment loaded"
else
    echo "⚠️  AI environment config not found"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Optional: Docker Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

read -p "Setup Docker for AI models? (y/n): " docker_setup
if [ "$docker_setup" == "y" ] || [ "$docker_setup" == "Y" ]; then
    ./setup_docker_ai.sh
else
    echo "Skipping Docker setup"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Optional: Cron Job Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

read -p "Setup cron jobs for scheduled AI tasks? (y/n): " cron_setup
if [ "$cron_setup" == "y" ] || [ "$cron_setup" == "Y" ]; then
    ./setup_cron_ai.sh
else
    echo "Skipping cron setup"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Setup Complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📋 Next Steps:"
echo ""
echo "1. Load AI environment (add to ~/.bashrc for permanent):"
echo "   source $(pwd)/ai_env_config.sh"
echo ""
echo "2. Run AI models:"
echo "   python3 run_ai_model.py --model model.pth --input input.txt --output output.txt"
echo ""
echo "3. View documentation:"
echo "   cat SYSTEM_OPTIMIZATION_GUIDE.md"
echo ""
echo "4. For system optimizations (if not done):"
echo "   sudo ./system_optimize.sh"
echo ""
