#!/usr/bin/env bash
# ==============================================================================
# Standalone Omarchy-free Hyprland CachyOS Setup Installer
# Target: Fresh CachyOS install, GRUB, no DE, latam keyboard
# ==============================================================================
set -euo pipefail

# 1. Non-root execution check
if [[ $EUID -eq 0 ]]; then
  echo "Error: Do not run this installation script as root." >&2
  echo "Run it as your regular user (it will ask for sudo password when needed)." >&2
  exit 1
fi

DRY_RUN=false
for arg in "$@"; do
  if [[ $arg == "--dry-run" ]]; then
    DRY_RUN=true
  fi
done

echo "=== Starting Standalone Hyprland Setup Installer ==="
if [[ $DRY_RUN == true ]]; then
  echo "[DRY RUN MODE ENABLED]"
fi

# 2. Package Installation Lists & Verification
# PACMAN REPO PACKAGES (Verified via pacman/paru -Si):
REPO_PACKAGES=(
  hyprland
  hyprpaper
  hyprlock
  hypridle
  waybar
  swaync
  kitty
  stow
  fuzzel
  walker
  neovim
  git
  grim
  slurp
  wl-clipboard
  satty
  tesseract
  v4l-utils
  ffmpeg
  gpu-screen-recorder
  xdg-desktop-portal-hyprland
  xdg-desktop-portal-gtk
  polkit-gnome
  pipewire
  wireplumber
  pipewire-pulse
  pipewire-alsa
  ttf-nerd-fonts-symbols
  inter-font
)

# AUR PACKAGES VIA PARU (Verified via paru -Si):
AUR_PACKAGES=(
  elephant
  elephant-desktopapplications
  elephant-windows
  elephant-archlinuxpkgs
  elephant-clipboard
  elephant-calc
  elephant-files
  elephant-menus
  elephant-providerlist
)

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
  paru -S --needed --noconfirm "${AUR_PACKAGES[@]}"
else
  echo "DRY RUN: paru -S --needed --noconfirm ${AUR_PACKAGES[*]}"
fi

# 3. Stow Dotfiles Deployment
echo "--- Deploying Dotfiles with Stow ---"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$SCRIPT_DIR/dotfiles"

if [[ ! -d $DOTFILES_DIR ]]; then
  echo "Error: dotfiles directory not found at $DOTFILES_DIR" >&2
  exit 1
fi

cd "$DOTFILES_DIR"

# Components to stow
COMPONENTS=(hypr kitty walker waybar swaync nvim bashrc fastfetch starship swayosd xcompose)

echo "Running stow dry-run (-n -v)..."
for comp in "${COMPONENTS[@]}"; do
  if [[ -d $comp ]]; then
    if [[ $DRY_RUN == false ]]; then
      stow -n -v -t "$HOME" "$comp" || true
    else
      echo "DRY RUN: stow -n -v -t $HOME $comp"
    fi
  fi
done

echo "Deploying dotfiles and backing up conflicts with timestamp..."
TIMESTAMP=$(date +'%Y%m%d_%H%M%S')
for comp in "${COMPONENTS[@]}"; do
  if [[ -d $comp ]]; then
    echo "Stowing $comp..."
    if [[ $DRY_RUN == false ]]; then
      # Check for conflicts and back them up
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
    else
      echo "DRY RUN: stow -R -t $HOME $comp"
    fi
  fi
done

cd "$SCRIPT_DIR"

# 4. Copy Screenshot and helper scripts
echo "--- Setting up Binaries & Scripts ---"
mkdir -p "$HOME/.local/bin"
if [[ -f omarchy-capture-screenshot ]]; then
  cp omarchy-capture-screenshot "$HOME/.local/bin/standalone-capture-screenshot"
  chmod +x "$HOME/.local/bin/standalone-capture-screenshot"
fi
if [[ -f omarchy-capture-screenrecording ]]; then
  cp omarchy-capture-screenrecording "$HOME/.local/bin/standalone-capture-screenrecording"
  chmod +x "$HOME/.local/bin/standalone-capture-screenrecording"
fi

# 5. Initialize Theme
echo "--- Initializing Theme ---"
THEMES_DEST="$HOME/themes"
if [[ $DRY_RUN == false ]]; then
  mkdir -p "$THEMES_DEST"
  if [[ -d omarchy/themes ]]; then
    cp -r omarchy/themes/* "$THEMES_DEST/" 2>/dev/null || true
  fi
  if [[ -d "$THEMES_DEST/tokyo-night" ]]; then
    ln -sfn "$THEMES_DEST/tokyo-night" "$THEMES_DEST/current"
  elif [[ -d "$THEMES_DEST/nord" ]]; then
    ln -sfn "$THEMES_DEST/nord" "$THEMES_DEST/current"
  fi
else
  echo "DRY RUN: setup themes in $THEMES_DEST"
fi

echo "=== Installation Completed Successfully! ==="
echo "You can now start Hyprland. Enjoy your standalone setup!"
