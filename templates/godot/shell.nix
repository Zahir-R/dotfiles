# Godot (GDScript) dev shell. Newest Godot from nixpkgs-unstable. No .NET.
# Usage, pinning and updating: see templates/README.md in the repo
{
  # Only used by `nix-shell` / `use nix` (the non-flake route); flake.nix passes its own `pkgs`.
  # "nixos-unstable" is a branch name = always the newest. To PIN this project to one nixpkgs
  # revision, replace it with a commit hash and fill in `sha256` (see ../README.md, "Pinning").
  pin ? {
    rev = "nixos-unstable";
    sha256 = null;
  },
  pkgs ? import (builtins.fetchTarball (
    { url = "https://github.com/NixOS/nixpkgs/archive/${pin.rev}.tar.gz"; }
    // (if pin.sha256 == null then { } else { inherit (pin) sha256; })
  )) { config.allowUnfree = true; },
}:
let
  # Same launch flags as the system profile (profiles/gamedev/engines.nix): Wayland + NVIDIA offload.
  # Set to true on NVIDIA laptops running Wayland (hybrid graphics).
  nvidiaWayland = false;

  # A small launcher script, not an override: overriding the Godot package would rebuild it from source.
  godot =
    if nvidiaWayland then
      pkgs.writeShellScriptBin "godot4" ''
        unset DRI_PRIME
        export __GLX_VENDOR_LIBRARY_NAME=nvidia __NV_PRIME_RENDER_OFFLOAD=1
        export __VK_LAYER_NV_optimus=NVIDIA_only OGL_DRIVER_NAME=nvidia
        exec ${pkgs.godot}/bin/godot4 --display-driver wayland "$@"
      ''
    else
      pkgs.godot;
in
pkgs.mkShell {
  packages = [
    godot
    pkgs.gdtoolkit_4 # gdformat + gdlint
    pkgs.git-lfs
  ];
  GODOT_BIN = "godot4";

  # An inherited LD_LIBRARY_PATH pointing at newer system libraries makes Godot crash with
  # "GLIBC_x.y not found".
  shellHook = ''
    unset LD_LIBRARY_PATH
  '';
}
