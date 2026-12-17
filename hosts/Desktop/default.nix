#   sudo nixos-generate-config --show-hardware-config > /etc/nixos/hosts/Desktop/hardware-configuration.nix
#   git add hosts/Desktop/hardware-configuration.nix        # flakes only see tracked files
# Then add the machine-specific settings (GPU rules, swap, power) below.
{ ... }: {
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "Desktop";
  networking.networkmanager.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "26.05";
}
