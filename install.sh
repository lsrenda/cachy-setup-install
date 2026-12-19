#!/usr/bin/env bash
# ==============================================================================
# Standalone Hyprland CachyOS Setup Installer
# ==============================================================================
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
  echo "Error: Do not run this installation script as root." >&2
  exit 1
fi

DRY_RUN=false
for arg in "$@"; do
  if [[ $arg == "--dry-run" ]]; then
    DRY_RUN=true
  fi
done

echo "=== Starting Standalone Hyprland Setup Installer ==="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OFFICIAL_PKGS_FILE="$SCRIPT_DIR/packages-official.txt"
AUR_PKGS_FILE="$SCRIPT_DIR/packages-aur.txt"

if [[ ! -f "$OFFICIAL_PKGS_FILE" || ! -f "$AUR_PKGS_FILE" ]]; then
  echo "Error: Package lists not found!" >&2
  exit 1
fi

# Read packages, filtering out comments and empty lines
readarray -t REPO_PACKAGES < <(grep -v '^\s*#' "$OFFICIAL_PKGS_FILE" | grep -v '^\s*$')
readarray -t AUR_PACKAGES < <(grep -v '^\s*#' "$AUR_PKGS_FILE" | grep -v '^\s*$')

echo "--- Installing Repository Packages via Pacman ---"
if [[ $DRY_RUN == false ]]; then
  sudo pacman -S --needed --noconfirm "${REPO_PACKAGES[@]}"
else
  echo "DRY RUN: sudo pacman -S --needed --noconfirm ${REPO_PACKAGES[*]}"
fi

echo "--- Installing AUR Packages via Paru ---"
if ! command -v paru >/dev/null 2>&1; then
  echo "paru not found. Installing paru-bin from AUR..."
  if [[ $DRY_RUN == false ]]; then
    sudo pacman -S --needed --noconfirm base-devel git
    git clone https://aur.archlinux.org/paru-bin.git /tmp/paru-bin
    (cd /tmp/paru-bin && makepkg -si --noconfirm)
    rm -rf /tmp/paru-bin
  else
    echo "DRY RUN: install paru-bin"
  fi
fi

if [[ $DRY_RUN == false ]]; then
  # Use --skipreview --noconfirm --mflags "--noconfirm" to prevent any hanging or prompting during AUR package compilation/building
  paru -S --needed --noconfirm --skipreview "${AUR_PACKAGES[@]}"
else
  echo "DRY RUN: paru -S --needed --noconfirm --skipreview ${AUR_PACKAGES[*]}"
fi

# Deploy Dotfiles with Stow
echo "--- Deploying Dotfiles with Stow ---"
DOTFILES_DIR="$SCRIPT_DIR/dotfiles"
cd "$DOTFILES_DIR"

COMPONENTS=(hypr kitty walker waybar swaync nvim zshrc bashrc fastfetch starship swayosd xcompose)
TIMESTAMP=$(date +'%Y%m%d_%H%M%S')

for comp in "${COMPONENTS[@]}"; do
  if [[ -d $comp ]]; then
    echo "Stowing $comp..."
    if [[ $DRY_RUN == false ]]; then
      stow -n -t "$HOME" "$comp" 2>&1 | grep "existing target" | while read -r line; do
        target_file=$(echo "$line" | awk '{print $NF}')
        full_target="$HOME/$target_file"
        if [[ -e $full_target && ! -L $full_target ]]; then
          echo "Backing up conflicting file: $full_target -> $full_target.bak.$TIMESTAMP"
          cp -a "$full_target" "$full_target.bak.$TIMESTAMP"
          rm -rf "$full_target"
        fi
      done
      stow -R -t "$HOME" "$comp"
    fi
  fi
done

cd "$SCRIPT_DIR"

# Initialize Themes
echo "--- Initializing Theme ---"
THEMES_DEST="$HOME/themes"
if [[ $DRY_RUN == false ]]; then
  mkdir -p "$THEMES_DEST"
  if [[ -d themes/.themes ]]; then
    cp -r themes/.themes/* "$THEMES_DEST/" 2>/dev/null || true
  fi
  if [[ -d "$THEMES_DEST/default" ]]; then
    ln -sfn "$THEMES_DEST/default" "$THEMES_DEST/current"
  fi
fi

echo "=== Installation Completed Successfully! ==="
