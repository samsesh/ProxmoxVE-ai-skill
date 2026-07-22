#!/bin/bash
# Proxmox VE AI Skill Validation Script
# Run: ./scripts/validate.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

echo "Validating Proxmox VE AI Skill..."

# Run the validation tests
exec "$ROOT_DIR/tests/validate.sh"
