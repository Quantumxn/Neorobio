#!/bin/bash

# Docker Setup for AI Models
# Creates optimized Docker configuration for running AI models

set -e

echo "🐳 Docker AI Setup Script"
echo "========================"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed."
    echo "   Install with: sudo apt install docker.io"
    echo "   Or: curl -fsSL https://get.docker.com -o get-docker.sh && sudo sh get-docker.sh"
    exit 1
fi

echo "✅ Docker found: $(docker --version)"
echo ""

# Get system resources
CPU_COUNT=$(nproc)
TOTAL_RAM_GB=$(free -g | awk '/^Mem:/ {print $2}')
ALLOCATED_RAM=$((TOTAL_RAM_GB - 2))  # Leave 2GB for system
ALLOCATED_CPU=$((CPU_COUNT - 1))     # Leave 1 core for system

echo "📋 System Resources:"
echo "   CPU Cores: $CPU_COUNT"
echo "   Total RAM: ${TOTAL_RAM_GB}GB"
echo "   Allocated for Docker: ${ALLOCATED_CPU} CPUs, ${ALLOCATED_RAM}GB RAM"
echo ""

# Create Dockerfile for AI models
cat > Dockerfile.ai << 'DOCKEREOF'
FROM python:3.11-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy requirements
COPY requirements-ai.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements-ai.txt

# Copy application code
COPY . .

# Set environment variables for AI optimization
ENV OMP_NUM_THREADS=16
ENV MKL_NUM_THREADS=8
ENV PYTHONUNBUFFERED=1

# Expose port (if needed)
EXPOSE 8000

# Default command
CMD ["python3", "run_ai_model.py"]
DOCKEREOF

echo "✅ Created: Dockerfile.ai"

# Create requirements file for AI
cat > requirements-ai.txt << 'REQEOF'
# AI Model Requirements
torch>=2.0.0
transformers>=4.30.0
numpy>=1.24.0
psutil>=5.9.0
# Add your specific AI library requirements here
REQEOF

echo "✅ Created: requirements-ai.txt"

# Create docker-compose file
cat > docker-compose.ai.yml << EOF
version: '3.8'

services:
  ai-model:
    build:
      context: .
      dockerfile: Dockerfile.ai
    container_name: ai-model-container
    deploy:
      resources:
        limits:
          cpus: '${ALLOCATED_CPU}'
          memory: ${ALLOCATED_RAM}G
        reservations:
          cpus: '2'
          memory: 4G
    volumes:
      - ./data:/app/data
      - ./models:/app/models
      - ./output:/app/output
    environment:
      - OMP_NUM_THREADS=${ALLOCATED_CPU}
      - MKL_NUM_THREADS=$((ALLOCATED_CPU / 2))
      - CUDA_VISIBLE_DEVICES=0
    restart: unless-stopped
    # Uncomment if you have GPU:
    # deploy:
    #   resources:
    #     reservations:
    #       devices:
    #         - driver: nvidia
    #           count: 1
    #           capabilities: [gpu]
EOF

echo "✅ Created: docker-compose.ai.yml"

# Create Docker run script
cat > run_docker_ai.sh << 'RUNEOF'
#!/bin/bash

# Run AI model in Docker with optimized settings

CPU_COUNT=$(nproc)
RAM_GB=$(free -g | awk '/^Mem:/ {print $2}')
ALLOCATED_RAM=$((RAM_GB - 2))

echo "🐳 Running AI Model in Docker"
echo "============================="
echo "   CPUs: $((CPU_COUNT - 1))"
echo "   RAM: ${ALLOCATED_RAM}GB"
echo ""

# Build image if needed
if [ "$1" == "build" ] || [ ! -f ".docker_built" ]; then
    echo "📦 Building Docker image..."
    docker build -f Dockerfile.ai -t ai-model:latest .
    touch .docker_built
    echo "✅ Image built"
    echo ""
fi

# Run container
echo "🚀 Starting container..."
docker run -d \
    --name ai-model-container \
    --cpus="$((CPU_COUNT - 1))" \
    --memory="${ALLOCATED_RAM}g" \
    -v "$(pwd)/data:/app/data" \
    -v "$(pwd)/models:/app/models" \
    -v "$(pwd)/output:/app/output" \
    -e OMP_NUM_THREADS=$((CPU_COUNT * 2)) \
    -e MKL_NUM_THREADS=$CPU_COUNT \
    ai-model:latest

echo "✅ Container started"
echo ""
echo "📋 Useful commands:"
echo "   View logs: docker logs -f ai-model-container"
echo "   Stop: docker stop ai-model-container"
echo "   Remove: docker rm ai-model-container"
RUNEOF

chmod +x run_docker_ai.sh
echo "✅ Created: run_docker_ai.sh"

echo ""
echo "✅ Docker AI Setup Complete!"
echo ""
echo "📋 Usage:"
echo "   1. Build and run: ./run_docker_ai.sh build"
echo "   2. Or use docker-compose: docker-compose -f docker-compose.ai.yml up -d"
echo ""
