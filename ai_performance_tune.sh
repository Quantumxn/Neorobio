#!/bin/bash

# AI Performance Tuning Script
# Optimizes environment for ChatGPT/LLM and AI models

set -e

echo "🤖 AI Performance Tuning Script"
echo "==============================="
echo ""

# Get CPU count
CPU_COUNT=$(nproc)
THREAD_COUNT=$((CPU_COUNT * 2))  # Hyperthreading considered

echo "📋 Detected System Resources:"
echo "   CPU Cores: $CPU_COUNT"
echo "   Recommended Threads: $THREAD_COUNT"
echo "   Total RAM: $(free -h | awk '/^Mem:/ {print $2}')"
echo ""

# Create environment configuration file
ENV_FILE="ai_env_config.sh"

echo "📋 Creating AI Environment Configuration"
echo "----------------------------------------"

cat > "$ENV_FILE" << EOF
#!/bin/bash
# AI Performance Environment Variables
# Source this file before running AI models: source ai_env_config.sh

# Multi-threading optimization
export OMP_NUM_THREADS=$THREAD_COUNT
export MKL_NUM_THREADS=$CPU_COUNT
export NUMEXPR_NUM_THREADS=$CPU_COUNT
export OPENBLAS_NUM_THREADS=$CPU_COUNT

# GPU configuration (if available)
# Uncomment if you have NVIDIA GPU:
# export CUDA_VISIBLE_DEVICES=0
# export NVIDIA_VISIBLE_DEVICES=all

# Memory optimization
export PYTORCH_CUDA_ALLOC_CONF=max_split_size_mb:512

# Python optimization
export PYTHONUNBUFFERED=1
export PYTHONDONTWRITEBYTECODE=1

# TensorFlow optimization (if using)
export TF_FORCE_GPU_ALLOW_GROWTH=true
export TF_CPP_MIN_LOG_LEVEL=2

# JAX optimization (if using)
export XLA_PYTHON_CLIENT_PREALLOCATE=false

echo "✅ AI environment variables loaded"
echo "   OMP_NUM_THREADS=$THREAD_COUNT"
echo "   MKL_NUM_THREADS=$CPU_COUNT"
EOF

chmod +x "$ENV_FILE"
echo "   ✅ Created: $ENV_FILE"

# Create Python AI runner script
PYTHON_SCRIPT="run_ai_model.py"

cat > "$PYTHON_SCRIPT" << 'PYEOF'
#!/usr/bin/env python3
"""
AI Model Runner with Performance Optimization
Supports batch processing and memory management
"""

import os
import sys
import argparse
import psutil
from pathlib import Path


def get_system_info():
    """Get system resource information"""
    mem = psutil.virtual_memory()
    cpu_count = os.cpu_count()
    
    return {
        'cpu_count': cpu_count,
        'total_ram_gb': mem.total / (1024**3),
        'available_ram_gb': mem.available / (1024**3),
        'ram_percent': mem.percent
    }


def optimize_environment(batch_size=16, max_memory_gb=None):
    """Set optimal environment variables"""
    sys_info = get_system_info()
    
    # Set thread counts
    threads = sys_info['cpu_count'] * 2
    os.environ['OMP_NUM_THREADS'] = str(threads)
    os.environ['MKL_NUM_THREADS'] = str(sys_info['cpu_count'])
    
    print(f"🔧 Environment Optimized:")
    print(f"   CPU Cores: {sys_info['cpu_count']}")
    print(f"   Threads: {threads}")
    print(f"   Total RAM: {sys_info['total_ram_gb']:.2f} GB")
    print(f"   Available RAM: {sys_info['available_ram_gb']:.2f} GB")
    print(f"   Batch Size: {batch_size}")
    
    if max_memory_gb:
        print(f"   Max Memory: {max_memory_gb} GB")
    
    return sys_info


def main():
    parser = argparse.ArgumentParser(description='AI Model Runner with Performance Optimization')
    parser.add_argument('--model', type=str, help='Path to AI model')
    parser.add_argument('--input', type=str, help='Input file path')
    parser.add_argument('--output', type=str, help='Output file path')
    parser.add_argument('--batch_size', type=int, default=16, help='Batch size (default: 16)')
    parser.add_argument('--device', type=str, default='cpu', choices=['cpu', 'cuda'], help='Device to use')
    parser.add_argument('--max_memory', type=float, help='Max memory in GB')
    
    args = parser.parse_args()
    
    # Optimize environment
    sys_info = optimize_environment(args.batch_size, args.max_memory)
    
    # Check memory availability
    if args.max_memory and sys_info['available_ram_gb'] < args.max_memory:
        print(f"⚠️  Warning: Requested {args.max_memory} GB but only {sys_info['available_ram_gb']:.2f} GB available")
    
    print("\n✅ Ready to run AI model")
    print(f"   Model: {args.model or 'Not specified'}")
    print(f"   Input: {args.input or 'Not specified'}")
    print(f"   Output: {args.output or 'Not specified'}")
    print(f"   Device: {args.device}")
    
    # Here you would load and run your actual AI model
    # Example:
    # model = load_model(args.model)
    # result = model.process(args.input)
    # save_result(result, args.output)


if __name__ == '__main__':
    main()
PYEOF

chmod +x "$PYTHON_SCRIPT"
echo "   ✅ Created: $PYTHON_SCRIPT"

# Install required Python package if not available
if ! python3 -c "import psutil" 2>/dev/null; then
    echo ""
    echo "📦 Installing required Python package (psutil)..."
    pip3 install psutil --user 2>/dev/null || echo "   ⚠️  Could not install psutil. Install manually: pip3 install psutil"
fi

echo ""
echo "✅ AI Performance Tuning Setup Complete!"
echo ""
echo "📋 Usage:"
echo "   1. Load environment: source ai_env_config.sh"
echo "   2. Run AI model: python3 run_ai_model.py --model model.pth --input input.txt --output output.txt"
echo ""
