# Dotfiles

My configs for neovim, emacs, tmux, kitty, opencode, and Hyprland (hypr, waybar, rofi).

## Structure

```
dotfiles/
├── hyprland/
│   ├── hypr/       # Hyprland + Hyprpaper config, wallpapers
│   ├── waybar/     # Waybar config, styles, scripts
│   └── rofi/       # Rofi launcher themes and config
├── emacs/          # Doom Emacs private config
├── kitty/          # Kitty terminal config
├── nvim/           # Neovim (LazyVim) config
├── opencode/       # OpenCode config, agents, skills
├── tmux/           # Tmux config
└── setup.sh        # Automated setup script
```

## Setup

### Automatic

```bash
git clone https://github.com/sxeptical/dotfiles.git ~/dotfiles
~/dotfiles/setup.sh
```

The script is idempotent — safe to re-run. Existing configs are backed up before linking.

On Arch, the Hyprland option installs packages with `pacman`. On NixOS, it
installs nothing; instead it prints a `configuration.nix` snippet
(`programs.hyprland.enable = true;` plus `environment.systemPackages`) to add
before running `sudo nixos-rebuild switch`, then links the configs. If you use
home-manager, make sure it doesn't also manage `hypr`, `waybar` or `rofi`.
On other distros, install the packages yourself; the configs are still linked.

### Manual

```bash
git clone --recurse-submodules https://github.com/sxeptical/dotfiles.git ~/dotfiles
ln -s ~/dotfiles/hyprland/hypr ~/.config/hypr
ln -s ~/dotfiles/hyprland/waybar ~/.config/waybar
ln -s ~/dotfiles/hyprland/rofi ~/.config/rofi
ln -s ~/dotfiles/kitty ~/.config/kitty
ln -s ~/dotfiles/nvim ~/.config/nvim
ln -s ~/dotfiles/emacs ~/.config/doom
ln -s ~/dotfiles/opencode ~/.config/opencode
ln -s ~/dotfiles/tmux/.tmux.conf ~/.tmux.conf
```

Note: the Emacs folder contains Doom Emacs' private config. Doom expects this at
`~/.config/doom`, so `~/dotfiles/emacs` is symlinked there. After changing
`emacs/init.el` or `emacs/packages.el`, run:

```bash
~/.config/emacs/bin/doom sync
```

## Hyprland

`hyprland/hypr/` is a modular Lua config for Hyprland 0.57+:

```
hypr/
├── hyprland.lua        # entry point, loads conf/* then optional local.lua
├── conf/               # theme, look, animations, input, layouts, rules, binds...
├── scripts/            # screenshot, OSD volume/brightness, clipboard, keybind cheatsheet
├── hypridle.conf       # dim 4m, lock 5m, screen off 6m
├── hyprlock.conf       # Catppuccin lock screen
└── local.lua.example   # copy to local.lua (gitignored) for per-machine monitors etc.
```

Press `SUPER + /` for a searchable list of every keybind. Validate changes with
`Hyprland --verify-config -c ~/.config/hypr/hyprland.lua`.

## OpenCode swarm workflow

Extra agents in `opencode/agents/` implement the quiet main-session pattern:
`main` (primary) briefs `swarm-orchestrator` (subagent), which fans out to
`worker` and `reviewer` subagents. Only the orchestrator's final report wakes
`main`. `opencode/opencode.json` sets `experimental.subagent_depth: 2` so the
orchestrator can start its own children; the default is 1.

Select the `main` primary agent in a session to use it. The default remains
upstream's `build`. On a machine with an existing local OpenCode config (for
example the CachyOS box with an `opencode-go` API key), do not run
`setup_opencode`: it links the whole `opencode/` directory and would replace
that local config. Link only `opencode/agents/` there instead.
