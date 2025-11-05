#!/bin/bash
# AI Performance Environment Variables
# Source this file before running AI models: source ai_env_config.sh

# Multi-threading optimization
export OMP_NUM_THREADS=8
export MKL_NUM_THREADS=4
export NUMEXPR_NUM_THREADS=4
export OPENBLAS_NUM_THREADS=4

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
echo "   OMP_NUM_THREADS=8"
echo "   MKL_NUM_THREADS=4"
