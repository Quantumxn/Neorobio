#!/usr/bin/env python3
"""
NeuroQuantum Forge OS Configuration Script
"""

import configparser
import sys
import os


def configure_domains():
    """Configure domains for visa operations"""
    config = configparser.ConfigParser()
    
    # Check if config file exists
    config_file = 'config/neuroquantum.conf'
    if not os.path.exists(config_file):
        print("❌ Configuration file not found. Please run installation script first.")
        return False
    
    config.read(config_file)
    
    print("🌐 NeuroQuantum Forge OS - Domain Configuration")
    print("=" * 50)
    
    # Get domain inputs
    neural_core = input("Enter Neural Core domain [neorobio.domain]: ").strip() or "neorobio.domain"
    quantum_core = input("Enter Quantum Core domain [quantum.domain]: ").strip() or "quantum.domain"
    evolution_core = input("Enter Evolution Core domain [risenova.domain]: ").strip() or "risenova.domain"
    
    operation_mode = input("Enter operation mode [stealth/consultation/analysis]: ").strip() or "consultation"
    bluff_level = input("Enter bluff level [professional/standard]: ").strip() or "professional"
    
    # Update configuration
    config['domains']['neural_core'] = neural_core
    config['domains']['quantum_core'] = quantum_core
    config['domains']['evolution_core'] = evolution_core
    config['operation']['mode'] = operation_mode
    config['operation']['bluff_level'] = bluff_level
    
    # Write configuration
    os.makedirs('config', exist_ok=True)
    with open(config_file, 'w') as f:
        config.write(f)
    
    print("\n✅ Configuration saved successfully!")
    print(f"   Neural Core: {neural_core}")
    print(f"   Quantum Core: {quantum_core}")
    print(f"   Evolution Core: {evolution_core}")
    print(f"   Operation Mode: {operation_mode}")
    print(f"   Bluff Level: {bluff_level}")
    
    return True


if __name__ == '__main__':
    try:
        configure_domains()
    except KeyboardInterrupt:
        print("\n\n❌ Configuration cancelled.")
        sys.exit(1)
    except Exception as e:
        print(f"\n❌ Error: {e}")
        sys.exit(1)
