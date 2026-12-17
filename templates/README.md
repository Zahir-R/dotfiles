# Project dev-shell templates

Reusable `nix develop` / direnv shells for new projects. Every template ships the **newest** versions
available in `nixos-unstable`; you then **pin** a project to a specific nixpkgs revision when you want
reproducibility (see [Pinning](#pinning-a-project-to-a-specific-revision)).

Versions as of 2026-12-17 (nixpkgs-unstable): Node 26 · pnpm 12 · Python 3.15 · uv · ruff · .NET SDK 11
(with 10 LTS, and 8 for Godot) · Godot 4.7.2 · Unity Hub 3.22.

## The templates

| Template     | For                          | What it provides                                                                     |
| ------------ | ---------------------------- | ------------------------------------------------------------------------------------ |
| `frontend`   | Vue, Nuxt, Blazor            | pick with `parts`; Node + pnpm and/or .NET 11+10                                     |
| `backend`    | .NET, Python, Node           | pick with `parts`; .NET 11+10 + `dotnet-ef`, Python 3.15 + uv + ruff, Node 26 + pnpm |
| `fullstack`  | any combination of the above | same `parts` list, any mix of frontend and backend                                   |
| `godot-mono` | Godot with C#                | Godot Mono + .NET 11/10/8 in one root, optional Wayland/NVIDIA launcher                       |
| `godot`      | Godot with GDScript          | Godot + `gdformat`/`gdlint`, optional Wayland/NVIDIA launcher, no .NET                        |
| `unity`      | Unity                        | Unity Hub + .NET 11/10 for editor tooling (Roslyn), git-lfs                          |
| `dotnet`     | legacy shared .NET shell     | .NET 11/10/8; referenced from `.envrc` files, see the end                            |

Each folder has the same three files:

| File        | Role                                                                                   |
| ----------- | -------------------------------------------------------------------------------------- |
| `shell.nix` | all the logic: packages, versions, environment variables. Works with or without flakes |
| `flake.nix` | thin wrapper: pins nixpkgs through `flake.lock` and calls `shell.nix`                  |
| `.envrc`    | `use flake` (direnv loads the shell when you `cd` in)                                  |

## Quick start

```bash
mkdir my-app && cd my-app && git init
nix flake init -t <repo>#fullstack              # or frontend, backend, godot-mono, godot, unity
$EDITOR shell.nix                               # fullstack/frontend/backend: set `parts` (below)
git add flake.nix shell.nix .envrc              # flakes only see git-tracked files
direnv allow                                    # loads the shell now and on every cd
```

`nix flake init` refuses to overwrite existing files. In an existing project, copy the three files by hand
from `templates/<name>/` (`<repo>` is this repository: `github:OWNER/REPO` or a local path such as `~/nixos-config`). Add `.direnv/` to the project's `.gitignore`.

No flakes? Delete `flake.nix`, put `use nix` in `.envrc`, and the shell is `shell.nix` alone.

## Choosing what a web project uses (`frontend`, `backend`, `fullstack`)

Open `shell.nix` and edit the `parts` list at the top:

```nix
parts = [ "nuxt" "dotnet" ];
```

| Part                   | Adds                                                                             |
| ---------------------- | -------------------------------------------------------------------------------- |
| `"vue"`, `"nuxt"`      | Node + pnpm                                                                      |
| `"node"`               | Node + pnpm                                                                      |
| `"blazor"`, `"dotnet"` | .NET SDK 11 + 10, `dotnet-ef`, `DOTNET_ROOT`                                     |
| `"python"`             | Python 3.15 + uv + ruff; uv is told to use the Nix Python and never download one |

`frontend` accepts `vue nuxt blazor`, `backend` accepts `dotnet python node`, `fullstack` accepts all six.
A wrong name stops with a clear message, for example
`templates: unknown part(s) [ bogus ]; allowed here: [ vue nuxt blazor ]`.

The shells contain tooling only. Your framework (Nuxt, Vue, ASP.NET) comes from the project's own
dependencies (`package.json`, `.csproj`, `pyproject.toml`).

## "Newest" and stepping down

The template picks the newest of everything. If a dependency of one project is not ready for it, change
one line in that project's `shell.nix`:

| Newest (template default) | Step down to                                            |
| ------------------------- | ------------------------------------------------------- |
| `pkgs.nodejs_latest` (26) | `pkgs.nodejs` (LTS, 24)                                 |
| `pkgs.python315`          | `pkgs.python314`                                        |
| `sdk_11_0` + `sdk_10_0`   | drop `sdk_11_0` from the list to default to .NET 10 LTS |

Which SDK a project builds with is decided by its `global.json` or its `<TargetFramework>`; with several
SDKs in one root, the newest is the default.

## Pinning a project to a specific revision

Out of the box nothing is pinned. A project is **reproducible once it is pinned**: it keeps the same
Node, Python, .NET, Godot versions until you move the pin. Pick **one** of the two routes per project (the
flake route ignores the `pin` block in `shell.nix`).

### Route A: flakes (`flake.nix`), the pin lives in `flake.lock`

```bash
nix flake lock                     # creates flake.lock: pinned to the nixos-unstable of today
git add flake.lock                 # commit it: this IS the pin
nix flake update                   # later: move to the newest again
nix flake metadata                 # shows the pinned revision and its hash (narHash)

# pin to a specific revision, for example the one a teammate uses:
nix flake lock --override-input nixpkgs github:NixOS/nixpkgs/<commit-hash>
```

### Route B: `shell.nix` without flakes, the pin lives in `shell.nix`

At the top of `shell.nix`, the `pin` block:

```nix
pin ? {
  rev = "nixos-unstable";   # a branch name = always the newest, NOT pinned
  sha256 = null;
},
```

To pin it, you need a commit hash and its sha256:

```bash
# 1. newest commit of nixos-unstable (or take any commit hash you want / your team uses)
git ls-remote https://github.com/NixOS/nixpkgs nixos-unstable | cut -f1

# 2. the hash of that revision (prints one line: the sha256; may take a minute)
nix-prefetch-url --unpack https://github.com/NixOS/nixpkgs/archive/<commit-hash>.tar.gz
```

Then fill both in:

```nix
pin ? {
  rev = "<commit-hash>";
  sha256 = "<the line printed by nix-prefetch-url>";
},
```

### Rules of thumb

- **Pin per project, update on purpose.** Commit `flake.lock` (or the `pin` block) to the project.
- **Never mix revisions inside one shell.** Packages from two nixpkgs revisions don't combine: for example an
  older Godot crashes when it loads a newer system .NET runtime. Everything in a template comes from one
  revision, so keep it that way.
- Each distinct revision stores its own copy of nixpkgs (a few hundred MB) plus its packages. Projects on
  the **same** revision share everything. Pinning every project to a different revision costs disk space.

## Template notes

### `godot-mono` (Godot with C#)

- One combined .NET root with SDK **11, 10 and 8**, and `DOTNET_ROOT` pointing at it. Godot runs your
  game code on the newest runtime it finds, so the project's `<TargetFramework>` can be `net8.0` (Godot 4.7
  default), `net10.0` or `net11.0`.
- **Tested here**: both `net8.0` and `net11.0` build, and Godot loads
  the compiled assembly. Without `DOTNET_ROOT` pointing at a newer runtime the nixpkgs Godot cannot load
  `net10.0`/`net11.0` code (it embeds .NET 8). Not tested: playing a full game, or exporting.
- Godot 4.8 is expected to require the .NET 10 SDK, so `net10.0` is the safer target when you upgrade.
- By default `godot4-mono` is the plain nixpkgs binary. Set `nvidiaWayland = true;` at the top of `shell.nix`
  on an NVIDIA laptop running Wayland: it then becomes a small launcher with Wayland and NVIDIA offload
  flags (the same ones as `profiles/gamedev/engines.nix`) that shadows any system-wide Godot.
- `unset LD_LIBRARY_PATH` is intentional: an inherited path to newer system libraries makes Godot crash
  with "GLIBC_x.y not found".
- Team projects: pin the revision (Route A or B), so everybody has the same Godot version.

### `godot` (GDScript)

Godot plus `gdformat`/`gdlint`. The language server is the Godot editor itself: keep the editor open on
the project (Neovim connects to port 6008, see `AGENTS.md` in the repo). No .NET at all.

### `unity`

- Unity Hub comes from Nix; **Unity editors are installed by the Hub**, outside Nix. The shell adds a .NET
  SDK for editor tooling (Roslyn, analyzers, shared `netstandard2.1` libraries) and git-lfs.
- Unity compiles your game with its own Mono, so Unity itself does **not** use .NET 11. Modern .NET
  (CoreCLR, .NET 10) is planned for Unity 7: a preview was announced for December 2026 and the full
  release targets early 2027 (dates have moved before; check Unity's roadmap).
- **Not tested:** I could not run the Unity editor here. The shell evaluates cleanly (about 270 MiB to
  download). For Neovim you need the editor to generate `.sln`/`.csproj` files (Unity's external script
  editor preferences); verify that part on your first Unity project.

### Web templates

- **Blazor:** standard Blazor works. The `wasm-tools` workload (AOT compilation) cannot be installed into
  a Nix-provided SDK; use the default (non-AOT) WebAssembly build.
- **`dotnet-ef`** in the shell is built for .NET 10. For EF Core 11 projects install the matching tool
  into the project: `dotnet new tool-manifest && dotnet tool install dotnet-ef`.
- **Python:** `uv sync` works with the Nix Python. If a wheel fails with `libstdc++.so.6: cannot open
shared object file`, the usual fix is to enable `programs.nix-ld.enable = true;` in the NixOS config.
- **Node 26** is the newest line. If a Vue/Nuxt dependency fails to install or build, step down to the LTS
  (`pkgs.nodejs`, see the table above).

## Neovim

Start Neovim **inside** the shell (direnv does this when you `cd` into the project). The C# language server
needs a `dotnet` on `PATH`, and the templates provide it. **Tested:** a `net11.0` console project inside the
`backend` shell: Roslyn attaches, hover works, and compile errors are reported on the right line.

## Gotchas

- `error: path '...' is not tracked by Git`, or a template file seems ignored: run `git add` on the new files.
- The first `direnv allow` in a project is slow (it fetches nixpkgs and builds the environment). Later
  entries are instant.
- `direnv` keeps the shell alive through a `.direnv/` folder, which also prevents garbage collection of it.
  Delete the folder in projects you no longer use, then run `nix-collect-garbage`.
- Unfree packages (Unity Hub) are allowed by these templates; flakes don't read the system-wide setting.

## The legacy `dotnet` template

`templates/dotnet` is a shared shell with SDKs 11, 10 and 8. Projects reference it from their `.envrc`:

```bash
echo 'use flake path:<path-to-this-repo>/templates/dotnet' > <project>/.envrc && direnv allow <project>
```

It follows the NixOS system's nixpkgs revision, so it adds no extra download and no per-project pin. For
new projects prefer the full templates above.

## What was verified

Checked on one x86_64 NixOS laptop (NVIDIA hybrid graphics) on 2026-12-17: every template evaluates and enters its shell; `frontend`, `backend`
and `fullstack` with several `parts` combinations (including Python and Blazor); the unknown-part error;
the non-flake route (`nix-shell`); `nix flake init -t` into an empty folder; `godot-mono` building and
loading `net8.0` and `net11.0`; `godot` running; Roslyn on `net11.0` inside the `backend` shell.
Not verified: the Unity editor, running or exporting a Godot game, Blazor AOT.
