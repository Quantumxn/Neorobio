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
