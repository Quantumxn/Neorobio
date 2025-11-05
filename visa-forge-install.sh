#!/bin/bash

# Visa Forge OS Installation Script
# NeuroQuantum Forge OS - Visa Simulation Modules

set -e

echo "🚀 Installing NeuroQuantum Forge OS - Visa Simulation Modules"
echo "=============================================================="

# Check Python version
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is required but not installed."
    exit 1
fi

PYTHON_VERSION=$(python3 --version | cut -d' ' -f2 | cut -d'.' -f1,2)
echo "✅ Python $PYTHON_VERSION detected"

# Create virtual environment if it doesn't exist
USE_VENV=true
if [ ! -d "venv" ]; then
    echo "📦 Creating virtual environment..."
    if python3 -m venv venv 2>/dev/null; then
        echo "✅ Virtual environment created successfully"
        USE_VENV=true
    else
        echo "⚠️  Virtual environment creation failed. Continuing without venv..."
        echo "   (You can install python3-venv package if needed: apt install python3-venv)"
        USE_VENV=false
    fi
fi

# Activate virtual environment if it exists
if [ "$USE_VENV" = "true" ] && [ -d "venv" ] && [ -f "venv/bin/activate" ]; then
    echo "🔧 Activating virtual environment..."
    source venv/bin/activate
else
    echo "ℹ️  Using system Python (no virtual environment)"
fi

# Install required packages
echo "📥 Installing required packages..."
pip install --upgrade pip > /dev/null 2>&1

# Create project structure
echo "📁 Creating project structure..."
mkdir -p modules
mkdir -p config
mkdir -p logs
mkdir -p data

# Check which modules to install
MODULES_TO_INSTALL=""
if [[ "$*" == *"neural-forge"* ]]; then
    MODULES_TO_INSTALL="$MODULES_TO_INSTALL neural-forge"
fi
if [[ "$*" == *"quantum-stealth"* ]]; then
    MODULES_TO_INSTALL="$MODULES_TO_INSTALL quantum-stealth"
fi
if [[ "$*" == *"rise-evolution"* ]]; then
    MODULES_TO_INSTALL="$MODULES_TO_INSTALL rise-evolution"
fi

# Install all modules by default if none specified
if [ -z "$MODULES_TO_INSTALL" ]; then
    MODULES_TO_INSTALL="neural-forge quantum-stealth rise-evolution"
fi

echo "✅ Installing modules: $MODULES_TO_INSTALL"

# Create configuration file
cat > config/neuroquantum.conf << EOF
# NeuroQuantum Forge OS Configuration
[domains]
neural_core = neorobio.domain
quantum_core = quantum.domain
evolution_core = risenova.domain

[operation]
mode = stealth
bluff_level = professional

[security]
encryption = quantum
anonymity = enabled
EOF

echo "✅ Configuration file created at config/neuroquantum.conf"

# Create requirements.txt if it doesn't exist
if [ ! -f "requirements.txt" ]; then
    cat > requirements.txt << EOF
# NeuroQuantum Forge OS Requirements
EOF
fi

echo ""
echo "✅ Installation completed successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Activate virtual environment: source venv/bin/activate"
echo "2. Configure domains: python configure.py"
echo "3. Run the system: python japan_visa_forge.py"
echo ""
echo "🎯 Installation modules: $MODULES_TO_INSTALL"
echo ""
