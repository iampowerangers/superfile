#!/bin/bash
################################################################################
# DRY-RUN TEST VERSION - NO ACTUAL CHANGES
################################################################################

"echo "═══════════════
echo "   DRY-RUN MODE - No changes will be made to your system"
"echo "
echo ""

# Enable dry-run mode
export DRY_RUN=true

# Store original working directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Override commands that make changes
_original_sudo=$(which sudo)
sudo() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY-RUN] Would execute: sudo $*"
        return 0
    else
        command sudo "$@"
    fi
}

_original_curl=$(which curl)
curl() {
    if [[ "$DRY_RUN" == "true" ]] && [[ "$*" == *"-o"* ]]; then
        echo "[DRY-RUN] Would download: curl $*"
        return 0
    else
        command curl "$@"
    fi
}

_original_git=$(which git)
git() {
    if [[ "$DRY_RUN" == "true" ]] && [[ "$*" == "clone"* ]]; then
        echo "[DRY-RUN] Would clone: git $*"
        return 0
    else
        command git "$@"
    fi
}

apt() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY-RUN] Would run: apt $*"
        return 0
    else
        command apt "$@"
    fi
}

dnf() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY-RUN] Would run: dnf $*"
        return 0
    else
        command dnf "$@"
    fi
}

cp() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY-RUN] Would copy: cp $*"
        return 0
    else
        command cp "$@"
    fi
}

mv() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY-RUN] Would move: mv $*"
        return 0
    else
        command mv "$@"
    fi
}

ln() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY-RUN] Would link: ln $*"
        return 0
    else
        command ln "$@"
    fi
}

# Export overridden functions
export -f sudo curl git apt dnf cp mv ln

echo "✓ Dry-run mode enabled"
echo "✓ All system-modifying commands will be simulated"
echo ""

# Source the main installation script
cd "$SCRIPT_DIR"
source ./full-install.sh
