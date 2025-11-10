#!/bin/bash
################################################################################
# Validation Script - Check installation readiness
################################################################################

echo "================================================================"
echo "   INSTALLATION VALIDATION"
echo "================================================================"
echo ""

ERRORS=0
WARNINGS=0

# Test 1: Bash syntax
echo "1. Checking bash syntax..."
if bash -n ./full-install.sh 2>&1; then
    echo "   ✓ Syntax OK"
else
     Syntax errors found"echo "   
    ((ERRORS++))
fi
echo ""

# Test 2: Required commands
echo "2. Checking required commands..."
for cmd in go git curl wget; do
    if command -v "$cmd" &>/dev/null; then
        echo "   ✓ $cmd: $(command -v $cmd)"
    else
        echo "   ✗ $cmd: NOT FOUND"
        ((ERRORS++))
    fi
done
echo ""

# Test 3: Network connectivity
echo "3. Testing download URLs..."
URLS=(
    "https://github.com/neovim/neovim/releases/latest/download/nvim.appimage"
    "https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh"
    "https://github.com/iampowerangers/nerd-fonts-installer"
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
)

for url in "${URLS[@]}"; do
    if curl -sfI "$url" >/dev/null 2>&1; then
        echo "   ✓ Accessible: $url"
    else
        echo "   ⚠ Cannot reach: $url"
        ((WARNINGS++))
    fi
done
echo ""

# Test 4: System detection
echo "4. System information:"
if [ -f /etc/os-release ]; then
    . /etc/os-release
    echo "   OS: $ID $VERSION_ID"
    echo "   Architecture: $(uname -m)"
    echo "   Shell: $(basename "$SHELL")"
else
    echo "   ✗ Cannot detect OS"
    ((ERRORS++))
fi
echo ""

# Test 5: Directory structure
echo "5. Checking directory structure..."
if [ -f "../build.sh" ]; then
    echo "   ✓ build.sh found"
else
    echo "   ✗ build.sh not found"
    ((ERRORS++))
fi

if [ -d "./scripts" ]; then
    echo "   ✓ scripts directory found ($(ls ./scripts 2>/dev/null | wc -l) files)"
else
     scripts directory not found"echo "   
    ((WARNINGS++))
fi

if [ -d "./configs" ]; then
    echo "   ✓ configs directory found"
else
     configs directory not found"echo "   
    ((WARNINGS++))
fi
echo ""

# Test 6: Permissions
echo "6. Checking permissions..."
if [ -x "./full-install.sh" ]; then
    echo "   ✓ full-install.sh is executable"
else
    echo "   ✗ full-install.sh not executable"
    ((ERRORS++))
fi
echo ""

# Summary
echo "================================================================"
echo "   VALIDATION SUMMARY"
echo "================================================================"
echo ""
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo "✓ All checks passed - Ready to install!"
    echo ""
    echo "Run: ./full-install.sh"
elif [ $ERRORS -eq 0 ]; then
    echo "⚠ $WARNINGS warnings found - Installation should work"
    echo ""
    echo "Run: ./full-install.sh"
else
    echo "✗ $ERRORS errors found - Fix before installing"
     $WARNINGS warnings"echo "
fi
echo ""
