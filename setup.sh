#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$HOME/dotfiles"
CONFIG_DIR="$HOME/.config"
REPO_URL="https://github.com/sxeptical/dotfiles.git"

# Hyprland packages to install
HYPRLAND_PKGS=(
    hyprland
    hyprlock
    hypridle
    hyprpaper
    hyprcursor
    hyprgraphics
    hyprlang
    hyprutils
    hyprtoolkit
    hyprwayland-scanner
    hyprwire
    xdg-desktop-portal-hyprland
    waybar
    rofi-wayland
    swww
    grim
    slurp
    wl-clipboard
    brightnessctl
    playerctl
    dunst
    thunar
)

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

link_config() {
    local name="$1"
    local src="$DOTFILES_DIR/$name"
    local dest="$CONFIG_DIR/$name"

    _link "$src" "$dest" "$name"
}

link_config_as() {
    local src_name="$1"
    local dest_name="$2"
    local src="$DOTFILES_DIR/$src_name"
    local dest="$CONFIG_DIR/$dest_name"

    _link "$src" "$dest" "$src_name -> $dest_name"
}

link_home() {
    local relpath="$1"
    local file
    file="$(basename "$relpath")"
    local src="$DOTFILES_DIR/$relpath"
    local dest="$HOME/$file"

    _link "$src" "$dest" "$relpath"
}

_link() {
    local src="$1"
    local dest="$2"
    local label="$3"

    if [ -L "$dest" ]; then
        local current_target
        current_target=$(readlink "$dest")
        if [ "$current_target" = "$src" ]; then
            info "$label already linked"
            return
        fi
        warn "$label symlink exists but points to $current_target, replacing"
        rm "$dest"
    elif [ -e "$dest" ]; then
        local backup="$dest.bak.$(date +%s)"
        warn "$label exists, backing up to $backup"
        mv "$dest" "$backup"
    fi

    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
    info "linked $label"
}

setup_hyprland() {
    info "Installing Hyprland packages..."
    sudo pacman -S --needed --noconfirm "${HYPRLAND_PKGS[@]}" 2>&1 | tail -3
    link_config_as "hyprland/hypr" "hypr"
    link_config_as "hyprland/waybar" "waybar"
    link_config_as "hyprland/rofi" "rofi"
}

setup_kitty() {
    link_config "kitty"
}

setup_emacs() {
    # Doom Emacs stores the user's private config in ~/.config/doom.
    # Keep the repo folder named "emacs" for clarity.
    link_config_as "emacs" "doom"
}

setup_opencode() {
    # Link only the agents directory: ~/.config/opencode also holds local
    # credentials and runtime files that must not live in the repo.
    _link "$DOTFILES_DIR/opencode/agents" "$CONFIG_DIR/opencode/agents" "opencode agents"
    if [ ! -f "$CONFIG_DIR/opencode/opencode.json" ]; then
        cp "$DOTFILES_DIR/opencode/opencode.json" "$CONFIG_DIR/opencode/opencode.json"
        warn "OpenCode config copied - set OPENCODE_GO_API_KEY in your environment"
    fi
}

setup_all() {
    setup_hyprland
    setup_kitty
    link_config "nvim"
    setup_emacs
    setup_opencode
    link_home "tmux/.tmux.conf"
    link_home "tmux/.tmux.conf.local"
}

# Clone dotfiles if not already present
if [ ! -d "$DOTFILES_DIR" ]; then
    info "cloning dotfiles..."
    git clone "$REPO_URL" "$DOTFILES_DIR"
else
    info "dotfiles already cloned, pulling latest..."
    git -C "$DOTFILES_DIR" pull
fi

# Selection menu
echo
info "What would you like to set up?"

PS3="Enter a number: "
select opt in "hyprland + waybar" "kitty" "nvim" "emacs" "opencode" "tmux" "all of the above" "quit"; do
    case $REPLY in
        1) setup_hyprland; break ;;
        2) setup_kitty; break ;;
        3) link_config "nvim"; break ;;
        4) setup_emacs; break ;;
        5) setup_opencode; break ;;
        6)
            link_home "tmux/.tmux.conf"
            link_home "tmux/.tmux.conf.local"
            break
            ;;
        7) setup_all; break ;;
        8) info "exiting"; exit 0 ;;
        *) warn "invalid option: $REPLY" ;;
    esac
done

info "setup complete"
