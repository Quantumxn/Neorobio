#!/bin/bash

# Deployment script for NeuroQuantum Forge OS
# Follows README.md deployment instructions

set -e

echo "🚀 NeuroQuantum Forge OS - Deployment Script"
echo "============================================="
echo ""

# Phase 1: Foundation
echo "📋 Phase 1: Foundation Setup"
echo "----------------------------"

# Check if we're on master branch
CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" != "master" ]; then
    echo "⚠️  Warning: Not on master branch (currently on: $CURRENT_BRANCH)"
    echo "   Continuing anyway..."
fi

# Run installation script
echo "1. Running NeuroQuantum Forge OS installation..."
if [ -f "visa-forge-install.sh" ]; then
    chmod +x visa-forge-install.sh
    ./visa-forge-install.sh --modules neural-forge quantum-stealth rise-evolution
else
    echo "❌ Installation script not found!"
    exit 1
fi

echo ""
echo "📋 Phase 2: Visa Forge Setup"
echo "----------------------------"

# Test Python modules
echo "2. Testing Python modules..."
python3 -c "
from neural_forge import NeuralForge
from quantum_lock import QuantumLock
from rise_nova import RiseNova
from aether_lock import AetherLock
from japan_visa_forge import JapanVisaForge

print('✅ All modules imported successfully')

# Test basic functionality
forge = JapanVisaForge()
test_data = {'financial_documents': True}
result = forge.forge_application(test_data)
print('✅ JapanVisaForge operational')
print('✅ Deployment test passed')
"

# Create configuration if it doesn't exist
if [ ! -f "config/neuroquantum.conf" ]; then
    echo "3. Creating default configuration..."
    mkdir -p config
    cat > config/neuroquantum.conf << EOF
[domains]
neural_core = neorobio.domain
quantum_core = quantum.domain
evolution_core = risenova.domain

[operation]
mode = consultation
bluff_level = professional

[security]
encryption = quantum
anonymity = enabled
EOF
    echo "✅ Default configuration created"
else
    echo "✅ Configuration already exists"
fi

echo ""
echo "📋 Phase 3: Verification"
echo "----------------------------"

# Verify all files exist
echo "4. Verifying deployment files..."
REQUIRED_FILES=(
    "neural_forge.py"
    "quantum_lock.py"
    "rise_nova.py"
    "aether_lock.py"
    "japan_visa_forge.py"
    "visa-forge-install.sh"
    "configure.py"
)

MISSING_FILES=0
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "   ✅ $file"
    else
        echo "   ❌ $file (missing)"
        MISSING_FILES=$((MISSING_FILES + 1))
    fi
done

if [ $MISSING_FILES -eq 0 ]; then
    echo "✅ All required files present"
else
    echo "❌ Missing $MISSING_FILES file(s)"
    exit 1
fi

echo ""
echo "🎉 Deployment completed successfully!"
echo ""
echo "📋 Next Steps:"
echo "1. Configure domains: python3 configure.py"
echo "2. Test the system: python3 japan_visa_forge.py"
echo "3. Start using the system for visa consultation services"
echo ""
