# NixOS flake configuration

A multi-machine [NixOS](https://nixos.org) configuration built on flakes and
[home-manager](https://github.com/nix-community/home-manager), following `nixos-unstable`. It is a working
personal setup published as a starting point: read it, copy the parts you like, or fork it and adapt it.

It contains:

- **System configuration** for several machines, assembled from small reusable *profiles*.
- **A Neovim setup** ([LazyVim](https://www.lazyvim.org)) where every language server, debugger and formatter
  comes from Nix, so the editor is reproducible.
- **Per-project dev-shell templates** for web (Vue, Nuxt, Blazor, .NET, Python, Node) and game development
  (Godot, Godot with C#, Unity).
- **A local web stack** (Apache, PHP, MariaDB, phpMyAdmin) as a replacement for XAMPP.

> **Read before copying.** Never reuse a `hardware-configuration.nix` from another machine (disk UUIDs differ and
> the system will not boot). Review what a profile does before enabling it, in particular `webstack`, which runs
> a database with an empty root password for local development.

## Repository layout

```
flake.nix               entry point: hosts, shared modules, project templates
flake.lock              pinned input revisions
hosts/<machine>/        per-machine settings: hostname, bootloader, swap, hardware
modules/core/           settings shared by every host (locale, flakes, shell, fonts, base packages)
profiles/<role>/        optional building blocks a host can enable (see below)
settings.nix           the values to change when forking (username, git identity)
users/main/             the user account and the home-manager configuration (shell, git, editor, tools)
config/nvim/            Neovim configuration (LazyVim); see config/nvim/KEYMAPS.md
config/hypr/            Hyprland configuration
config/opencode/        opencode configuration
templates/              dev-shell templates for new projects; see templates/README.md
```

### Profiles

| Profile | What it does |
|---|---|
| `desktop` | Hyprland, display manager, audio, common desktop applications |
| `nvidia` | NVIDIA driver setup (modesetting, stable driver) |
| `gamedev` | Game engines (Godot with C#, Unity Hub) |
| `games` | Gaming tools and launchers |
| `webstack` | Apache + PHP + MariaDB + phpMyAdmin on `localhost`, served from `~/htdocs` |
| `webdev` | Browser and file-watcher tweaks for web development |
| `databases` | PostgreSQL, MariaDB, Redis |
| `appdev` | Android Studio and SDK tools |

A host picks the profiles it wants in the `modules` list of `flake.nix`.

## Using it

### Rebuild a machine

```bash
sudo nixos-rebuild switch --flake .#<hostname>
```

The flake attribute name must equal the machine's `networking.hostName`. Home-manager is part of the system
build; there is no separate `home-manager switch`.

> Flakes only see files that git tracks. After creating a new file, run `git add` on it before rebuilding.

### Adapt it to your machine

1. Fork or clone the repository.
2. **User and git identity**: edit `settings.nix` (username, git name, git email). Nothing else needs your name.
4. **Hosts**: keep one `hosts/<machine>/` per computer and delete the others, together with their entries in
   `flake.nix`. For your machine, generate the hardware file and track it:
   ```bash
   sudo nixos-generate-config --show-hardware-config > hosts/<machine>/hardware-configuration.nix
   git add hosts/<machine>/hardware-configuration.nix
   ```
5. **Profiles**: edit the `modules` list of your host in `flake.nix`.
6. **Hardware specifics** live in each host's `default.nix` (bootloader, swap size, power and hibernation
   settings). Check them against your hardware, especially the swap size and the NVIDIA settings.
7. Build with `nixos-rebuild switch` (or `nixos-rebuild test` to try it without making it the boot default).

Settings that cannot live in a repository (logins, tokens, application state) are listed in
[`AGENTS.md`](AGENTS.md) under "Dotfiles: declarative vs. manual".

### The Neovim configuration

`config/nvim` is a LazyVim setup with language support for TypeScript/JavaScript, Vue, .NET (Roslyn), Python,
PHP, Lua, Nix, GDScript and more, plus debugging, git, database and markdown tooling. The language servers
and debuggers are installed by Nix (see `users/main/home.nix`); Mason is disabled. Plugins are fetched on
first start and pinned by `lazy-lock.json`. A cheat sheet of the custom keys is in
[`config/nvim/KEYMAPS.md`](config/nvim/KEYMAPS.md).

The lockfile path in `config/nvim/lua/config/lazy.lua` assumes the repository is at `/etc/nixos`; change it if
yours lives elsewhere.

### Project templates

Create a ready-to-use development environment for a new project:

```bash
mkdir my-app && cd my-app && git init
nix flake init -t github:<owner>/<repo>#fullstack      # or a local path to this repository
git add flake.nix shell.nix .envrc
direnv allow
```

Available: `frontend`, `backend`, `fullstack`, `godot-mono`, `godot`, `unity`. They use the newest versions
from `nixos-unstable` and can be pinned per project. See [`templates/README.md`](templates/README.md) for
choosing components, pinning and caveats.

### Local web stack

With the `webstack` profile enabled, `http://localhost/` serves `~/htdocs` (PHP, `.htaccess` supported) and
`http://localhost/phpmyadmin` opens phpMyAdmin (user `root`, empty password). Everything listens on
`127.0.0.1` only. It is meant for local development and learning, not for production.

## Notes

- `system.stateVersion` is set per host; leave it at the value your machine was first installed with.
- Garbage collection runs weekly; see `modules/core/base.nix` for the retention settings.
- Contributions and forks are welcome. Open an issue if something does not build on your hardware.
