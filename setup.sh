#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$HOME/dotfiles"
CONFIG_DIR="$HOME/.config"
REPO_URL="https://github.com/sxeptical/dotfiles.git"
# Overridable for testing distro detection
OS_RELEASE="${OS_RELEASE:-/etc/os-release}"
NIXOS_MARKER="${NIXOS_MARKER:-/etc/NIXOS}"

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
    rofi
    grim
    slurp
    wl-clipboard
    brightnessctl
    playerctl
    dunst
    thunar
    cliphist
    swappy
    hyprpicker
    jq
    polkit-gnome
    pavucontrol
)

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

detect_os() {
    case "$(uname -s)" in
        Darwin)
            echo "macos"
            ;;
        Linux)
            if [ -e "$NIXOS_MARKER" ]; then
                echo "nix"
                return
            fi
            if [ -r "$OS_RELEASE" ]; then
                local id id_like
                id=$(awk -F= '$1=="ID"{gsub(/"/,"",$2); print tolower($2)}' "$OS_RELEASE")
                id_like=$(awk -F= '$1=="ID_LIKE"{gsub(/"/,"",$2); print tolower($2)}' "$OS_RELEASE")
                case " $id $id_like " in
                    *" nixos "*) echo "nix"; return ;;
                    *" arch "*)  echo "arch"; return ;;
                esac
            fi
            if command -v pacman >/dev/null 2>&1; then
                echo "arch"
                return
            fi
            echo "linux"
            ;;
        *)
            echo "unknown"
            ;;
    esac
}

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

    if [ ! -e "$src" ]; then
        error "$label source not found: $src"
        return 1
    fi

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

print_nixos_hyprland_snippet() {
    # nixpkgs names checked against nixpkgs master (2026-12). Notes:
    # - rofi-wayland was merged into rofi (2025-09).
    # - thunar is top-level on recent nixpkgs; use xfce.thunar on older channels.
    # hyprland, xdg-desktop-portal-hyprland and the hypr* libs come with
    # programs.hyprland.enable.
    cat <<'EOF'
  programs.hyprland.enable = true;
  environment.systemPackages = with pkgs; [
    hyprlock hypridle hyprpaper waybar rofi
    grim slurp wl-clipboard brightnessctl playerctl dunst thunar
    cliphist swappy hyprpicker jq polkit_gnome pavucontrol
  ];
EOF
}

setup_hyprland() {
    case "$OS" in
        macos)
            warn "Hyprland is not supported on macOS, skipping"
            return
            ;;
        nix)
            info "NixOS detected: skipping package install. Add this to configuration.nix, then run 'sudo nixos-rebuild switch':"
            print_nixos_hyprland_snippet
            if command -v home-manager >/dev/null 2>&1 || [ -d "$CONFIG_DIR/home-manager" ]; then
                warn "home-manager detected: configs it manages (hypr/waybar/rofi) may conflict with these symlinks"
            fi
            ;;
        arch)
            if command -v pacman >/dev/null 2>&1; then
                info "Installing Hyprland packages..."
                if ! sudo pacman -S --needed --noconfirm "${HYPRLAND_PKGS[@]}"; then
                    warn "Some Hyprland packages failed to install; continuing with config symlinks"
                fi
            else
                warn "pacman not found; skipping Hyprland package installation"
            fi
            ;;
        *)
            warn "unsupported OS ($OS): install these packages manually: ${HYPRLAND_PKGS[*]}"
            ;;
    esac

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
    git -C "$DOTFILES_DIR" submodule update --init opencode/skills
    link_config "opencode"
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

main() {
    OS="$(detect_os)"
    info "detected OS: $OS"

    # Clone dotfiles if not already present
    if [ ! -d "$DOTFILES_DIR" ]; then
        info "cloning dotfiles..."
        git clone "$REPO_URL" "$DOTFILES_DIR"
    else
        if ! git -C "$DOTFILES_DIR" diff --quiet || ! git -C "$DOTFILES_DIR" diff --cached --quiet; then
            warn "dotfiles has uncommitted changes, skipping git pull"
        else
            info "dotfiles already cloned, pulling latest..."
            if ! git -C "$DOTFILES_DIR" pull --ff-only; then
                warn "git pull failed (offline, no upstream, or diverged); continuing with local copy"
            fi
        fi
    fi

    # Selection menu
    echo
    info "What would you like to set up?"

    local selected=false
    PS3="Enter a number: "
    select opt in "hyprland + waybar" "kitty" "nvim" "emacs" "tmux" "opencode" "all of the above" "quit"; do
        case $REPLY in
            1) setup_hyprland; selected=true; break ;;
            2) setup_kitty; selected=true; break ;;
            3) link_config "nvim"; selected=true; break ;;
            4) setup_emacs; selected=true; break ;;
            5)
                link_home "tmux/.tmux.conf"
                link_home "tmux/.tmux.conf.local"
                selected=true
                break
                ;;
            6) setup_opencode; selected=true; break ;;
            7) setup_all; selected=true; break ;;
            8) info "exiting"; exit 0 ;;
            *) warn "invalid option: $REPLY" ;;
        esac
    done

    if [ "$selected" = false ]; then
        info "exiting"
        exit 0
    fi

    info "setup complete"
}

main "$@"
