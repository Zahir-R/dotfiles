# AGENTS.md — NixOS Flake Infrastructure

## Overview

Flake-based NixOS config (`nixos-unstable`) managing 4 machines, single user (name in `settings.nix`), with home-manager integration.

## Hosts

| Flake host (= hostname) | Directory | Machine | Profiles |
|------|----------|------|----------|
| `Victus` | `hosts/HP_Victus_15` | **HP Victus 15-fa1xxx laptop** (the machine this repo is edited on), hybrid Intel + RTX 3050 | desktop, nvidia, gamedev, games, webstack |
| `Desktop` | `hosts/Desktop` | Separate desktop PC. **No hardware file yet**: generate it on that machine (see `hosts/Desktop/default.nix`) | desktop, nvidia, gamedev, games, webstack |
| `Toshiba` | `hosts/Toshiba_Satellite` | Older laptop (grub/BIOS) | desktop, webdev, databases |
| `Exo` | `hosts/Exo_Netbook` | Netbook, minimal | (none) |

The `hostname` must equal the flake host name: the `zreload` alias rebuilds `#$(hostname)`. Each host directory needs its own `hardware-configuration.nix` generated on that machine (`nixos-generate-config --show-hardware-config`); never copy one between machines (disk UUIDs differ and the machine will not boot).

## Deploy

All hosts are `x86_64-linux`.

```bash
# rebuild any host
sudo nixos-rebuild switch --flake /etc/nixos#<hostname>

# home-manager runs as part of nixos-rebuild (integrated via sharedModules)
# standalone home-manager switch is NOT used
```

The user's zsh config defines `zreload [hostname]` (defaults to current hostname) as an alias for the above rebuild command + `systemctl restart systemd-hostnamed`.

## Flake structure

```
/etc/nixos/
├── flake.nix              # entrypoint — defines all 4 nixosConfigurations
├── flake.lock
├── config/hypr/           # Hyprland dotfile (hyprland.lua)
├── config/nvim/           # Neovim config (LazyVim)
├── templates/             # per-project dev shells: nix flake init -t /etc/nixos#<name>; docs in templates/README.md
├── hosts/
│   └── <host>/default.nix # per-host: hostname, boot loader, swap, hw-specific
├── modules/
│   └── core/base.nix      # shared: timezone, locale, flakes, zsh, fonts, base pkgs
├── profiles/              # composable role profiles (pick & mix)
│   ├── desktop/           # Hyprland, SDDM (Catppuccin), PipeWire, desktop apps
│   ├── nvidia/            # NVIDIA: modesetting, stable driver, no power mgmt
│   ├── databases/         # PostgreSQL 16, MariaDB, Redis
│   ├── gamedev/           # Unity Hub, Godot 4 Mono (Wayland+NVIDIA flags)
│   ├── appdev/            # Android Studio, SDK tools
│   └── webdev/            # Chromium, inotify tweaks
├── users/main/
│   ├── user.nix            # user decl (from settings.nix: zsh, wheel+groups)
│   ├── home.nix            # home-manager: Alacritty, zoxide, starship, zsh config, direnv, cursor theme, Neovim/Hyprland dotfiles
│   └── starship.toml       # starship prompt config
```

## Key details

- **Home-manager** is wired into `sharedModules` in `flake.nix` — runs during `nixos-rebuild`, not standalone.
- **`sharedModules`** list in `flake.nix:19-28` applies to ALL hosts: `base.nix`, `user.nix`, home-manager.
- **Profiles** in `profiles/` are composable, optional role modules. A host picks which profiles to enable.
- **No `shell.nix` or `devShell`** — all packages are installed system-wide via `environment.systemPackages`. Per-project runtimes (Node, Java, .NET) should be handled via per-project `nix-shell`/`devShell`, NOT added to profiles.
- **.NET SDK for Neovim/Roslyn** — nvim's C# LSP fails with "No .NET SDKs were found" unless an SDK is in the environment where nvim starts. `templates/dotnet/` is a shared devShell; a project opts in with a one-line `.envrc` (`use flake path:/etc/nixos/templates/dotnet`). New files under `/etc/nixos` must be `git add`ed or flakes won't see them.
- **Project dev-shell templates** — `templates/` (frontend, backend, fullstack, godot-mono, godot, unity, plus the legacy shared `dotnet`): newest versions from nixos-unstable, one `shell.nix` + thin `flake.nix` + `.envrc` each. Use with `nix flake init -t /etc/nixos#<name>`. Per-project pinning (flake.lock or the `pin` block with `rev`/`sha256`), part selection and per-engine notes are in `templates/README.md`. Do not commit a `flake.lock` inside the new templates (it would pin every future copy); only the legacy `dotnet` one has a lock, on purpose.
- **Web stack (XAMPP replacement)** — `profiles/webstack/`: Apache (mod_php, `prefork`) + MariaDB + phpMyAdmin 5.2.3 (pinned tarball; not in nixpkgs), localhost-only, enabled on `Desktop` and `Victus`. `http://localhost/` serves `~/htdocs` (Apache runs as the configured user, `.htaccess`/mod_rewrite on), `http://localhost/phpmyadmin` (user `root`, empty password, like XAMPP), `~/sql-imports` is phpMyAdmin's server-side upload dir for big dumps. PHP limits are sized for imports (1 GB). The empty root password is set by the `mysql-dev-root` oneshot unit. Dev-laptop setup, not for production.
- Profiles contain heavyweight apps or persistent services only (game engines, databases, desktop environments, IDEs).
- **Android** toolchain is in `profiles/appdev/` (only on `webwork`). Uses `android-nixpkgs` overlay, expects SDK at `/home/<user>/Android/Sdk`.
- **Godot** on gamedev has explicit NVIDIA/Wayland wrapper flags in `profiles/gamedev/engines.nix`.
- **Docs**: `README.md` (overview and how to adapt), `templates/README.md` (project templates); this file is the agent/maintainer reference.

## Style / conventions

- Configs use `{ ... }: { ... }` pattern (no explicit `lib` or `pkgs` unless needed).
- Hardware configs are host-specific and live under `hosts/<name>/hardware-configuration.nix` (auto-generated by `nixos-generate-config`).
- `system.stateVersion = "26.05"` everywhere.
- `nixpkgs.config.allowUnfree = true` in `base.nix`.
- `boot.loader` varies by host: gamedev+webwork use systemd-boot (EFI), weblight+microserver use grub (BIOS).
- **Flakes only see git-tracked files**: `git add` any new file before `zreload`, or it is silently left out.

## Dotfiles: declarative vs. manual

Declarative (in this repo): Neovim (`config/nvim`, plugin versions pinned by `config/nvim/lazy-lock.json`), Hyprland, Alacritty, zsh, starship, direnv, git identity, `gh` preferences, opencode (`config/opencode`), all LSP/DAP/formatter binaries (`home.nix`). Neovim plugins and treesitter parsers are fetched/compiled on first launch (needs internet, `gcc`, `tree-sitter`).

Manual on a new machine (cannot or should not live in the repo):
- `gh auth login` (token lives in `~/.config/gh/hosts.yml`; never commit it) and `export FIGMA_API_KEY=...` for opencode's Figma MCP.
- Godot editor settings (Godot rewrites its own `~/.config/godot/editor_settings-4.x.tres`): Network > Language Server port `6008` (nvim's `gdscript` LSP expects it; env `GDScript_Port` overrides), Network > Debug Adapter on, and Text Editor > External: use external editor, exec path `nvim`, flags from `config/nvim/lua/config/autocmds.lua`.
- App state/logins (Chrome, Firefox, Discord, Steam, Unity Hub, Heroic, OBS) is intentionally not tracked.
- .NET SDK for nvim/Roslyn is per-project: `.envrc` with `use flake path:/etc/nixos/templates/dotnet` (see `templates/dotnet/README.md`).




