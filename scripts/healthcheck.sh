#!/bin/bash
# Proxmox VE AI Skill Health Check Script
# Checks that the skill is properly structured and complete

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

echo "==================================="
echo "Proxmox VE AI Skill Health Check"
echo "==================================="
echo ""

# Check required files
echo "Checking required files..."
required_files=(
  "README.md"
  "LICENSE"
  "CONTRIBUTING.md"
  "CHANGELOG.md"
  "CODE_OF_CONDUCT.md"
  "SECURITY.md"
  "skill/SKILL.md"
  "skill/architecture.md"
  "skill/cluster.md"
  "skill/storage.md"
  "skill/networking.md"
  "skill/virtual-machines.md"
  "skill/backup-restore.md"
  "skill/high-availability.md"
  "skill/security.md"
  "skill/api-cli.md"
  "skill/performance.md"
  "skill/troubleshooting.md"
)

MISSING=0
for file in "${required_files[@]}"; do
  if [ ! -f "$ROOT_DIR/$file" ]; then
    echo "  MISSING: $file"
    MISSING=$((MISSING + 1))
  fi
done

if [ $MISSING -eq 0 ]; then
  echo "  All required files present"
fi

# Check skill modules have commands
echo ""
echo "Checking skill modules..."
skill_modules=(
  "architecture.md"
  "cluster.md"
  "storage.md"
  "networking.md"
  "virtual-machines.md"
  "backup-restore.md"
  "high-availability.md"
  "security.md"
  "api-cli.md"
  "performance.md"
  "troubleshooting.md"
)

MODULES_OK=0
for module in "${skill_modules[@]}"; do
  filepath="$ROOT_DIR/skill/$module"
  if [ -f "$filepath" ]; then
    if grep -q '```bash' "$filepath"; then
      MODULES_OK=$((MODULES_OK + 1))
    else
      echo "  WARNING: $module has no bash commands"
    fi
  fi
done
echo "  $MODULES_OK modules with commands"

# Check for version references
echo ""
echo "Checking version references..."
if grep -r "9.2" "$ROOT_DIR/skill/" > /dev/null 2>&1; then
  echo "  Version 9.2 references found"
else
  echo "  WARNING: No version 9.2 references"
fi

# Check for risk levels
echo ""
echo "Checking risk levels..."
RISK_COUNT=$(grep -r "Risk level" "$ROOT_DIR/skill/" | wc -l)
echo "  $RISK_COUNT risk level declarations found"

# Summary
echo ""
echo "==================================="
echo "Health Check Complete"
echo "==================================="
if [ $MISSING -eq 0 ]; then
  echo "Status: HEALTHY"
else
  echo "Status: ISSUES FOUND"
  exit 1
fi
