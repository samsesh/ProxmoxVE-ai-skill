#!/bin/bash
# Proxmox VE AI Skill Validation Tests
# Run: ./scripts/validate.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

ERRORS=0
WARNINGS=0

pass() {
  echo "  PASS: $1"
}

fail() {
  echo "  FAIL: $1"
  ERRORS=$((ERRORS + 1))
}

warn() {
  echo "  WARN: $1"
  WARNINGS=$((WARNINGS + 1))
}

# Test 1: Required files exist
echo "=== Testing Required Files ==="

required_files=(
  "README.md"
  "LICENSE"
  "CONTRIBUTING.md"
  "CHANGELOG.md"
  "CODE_OF_CONDUCT.md"
  "SECURITY.md"
  ".gitignore"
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
  "docs/README.md"
  "examples/README.md"
  "tests/validate.sh"
)

for file in "${required_files[@]}"; do
  if [ -f "$ROOT_DIR/$file" ]; then
    pass "$file exists"
  else
    fail "$file does not exist"
  fi
done

# Test 2: Directories exist
echo ""
echo "=== Testing Required Directories ==="

required_dirs=(
  "skill"
  "docs"
  "examples"
  "tests"
  "scripts"
  "assets"
  ".github"
)

for dir in "${required_dirs[@]}"; do
  if [ -d "$ROOT_DIR/$dir" ]; then
    pass "$dir directory exists"
  else
    fail "$dir directory does not exist"
  fi
done

# Test 3: Skill modules have required sections
echo ""
echo "=== Testing Skill Module Structure ==="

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

for module in "${skill_modules[@]}"; do
  filepath="$ROOT_DIR/skill/$module"
  if [ -f "$filepath" ]; then
    # Check for overview/section header
    if grep -q -E "^#|Overview" "$filepath"; then
      pass "$module has overview/sections"
    else
      warn "$module may be missing overview"
    fi

    # Check for command examples
    if grep -q '```bash' "$filepath"; then
      pass "$module has command examples"
    else
      warn "$module may be missing command examples"
    fi
  fi
done

# Test 4: SKILL.md has core rules
echo ""
echo "=== Testing SKILL.md Core Rules ==="

if grep -q "Never hallucinate" "$ROOT_DIR/skill/SKILL.md"; then
  pass "SKILL.md has 'Never hallucinate' rule"
else
  fail "SKILL.md missing 'Never hallucinate' rule"
fi

if grep -q "Never invent commands" "$ROOT_DIR/skill/SKILL.md"; then
  pass "SKILL.md has 'Never invent commands' rule"
else
  fail "SKILL.md missing 'Never invent commands' rule"
fi

if grep -q "Risk level" "$ROOT_DIR/skill/SKILL.md"; then
  pass "SKILL.md has risk levels"
else
  fail "SKILL.md missing risk levels"
fi

# Test 5: LICENSE is MIT
echo ""
echo "=== Testing LICENSE ==="

if grep -q "MIT License" "$ROOT_DIR/LICENSE"; then
  pass "LICENSE is MIT"
else
  fail "LICENSE is not MIT"
fi

# Test 6: README.md has project structure
echo ""
echo "=== Testing README.md ==="

if grep -q "Project Structure" "$ROOT_DIR/README.md"; then
  pass "README.md has project structure section"
else
  fail "README.md missing project structure section"
fi

if grep -q "Quick Start" "$ROOT_DIR/README.md"; then
  pass "README.md has quick start section"
else
  fail "README.md missing quick start section"
fi

# Summary
echo ""
echo "================================="
echo "Test Summary"
echo "================================="
echo "Errors: $ERRORS"
echo "Warnings: $WARNINGS"

if [ $ERRORS -gt 0 ]; then
  echo "FAILED"
  exit 1
else
  echo "PASSED"
  exit 0
fi
