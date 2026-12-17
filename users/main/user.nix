{ pkgs, settings, ... }: {
  users.users.${settings.username} = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "video" "adbusers" "kvm" "docker" ];
  };
  hardware.graphics.enable = true;
}
