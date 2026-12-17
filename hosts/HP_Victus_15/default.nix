# HP Victus 15-fa1xxx laptop (i5-13420H, Intel UHD + RTX 3050 Laptop, 15 GiB RAM, 477 GB NVMe).
# hardware-configuration.nix is generated for THIS machine: `nixos-generate-config --show-hardware-config`.
{ ... }: {
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "Victus";
  networking.networkmanager.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot/efi";
  boot.loader.timeout = 3;
  boot.loader.grub.enable = false;
  system.stateVersion = "26.05";

  zramSwap = {
    enable = true;
    priority = 100;
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 20 * 1024;
      priority = 10;
    }
  ];

  # This firmware reports ACPI S0/S4/S5 only (no S3), so there is no deep
  # suspend to request. Hibernate relies on systemd auto-detecting the resume
  # device from swap, so no hardcoded resume_offset here: the swapfile's offset
  # shifts if it is ever recreated, which would silently break resume.
  boot.kernelParams = [
    "mt7921e.disable_aspm=Y"
  ];
  powerManagement.enable = true;

  # Stable DRM device names for the compositor. AQ_DRM_DEVICES is a
  # colon-separated list, so the by-path symlinks (which contain colons)
  # cannot be used here. The iGPU is listed first so it is the primary
  # renderer; the dGPU must still be listed or its HDMI output stays dark.
  # Matched on DEVPATH rather than ATTR{address}, which this kernel does
  # not expose for PCI devices.
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card[0-9]", DEVPATH=="*0000:00:02.0/drm/card*", SYMLINK+="dri/igpu"
    SUBSYSTEM=="drm", KERNEL=="card[0-9]", DEVPATH=="*0000:01:00.0/drm/card*", SYMLINK+="dri/nvidia"
  '';

  environment.sessionVariables.AQ_DRM_DEVICES = "/dev/dri/igpu:/dev/dri/nvidia";

  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # logind's real key names start with "Handle": the previous "LidSwitch"/"PowerKey" were silently
  # ignored ("Unknown key 'LidSwitch' in section [Login]"), so these never took effect.
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandlePowerKey = "hibernate";
    HandlePowerKeyLongPress = "poweroff";
  };

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30m";
    SuspendState = "s2idle";
    # "platform" = firmware ACPI S4. Tested on this laptop (2026-12-17): it powers off and resumes
    # cleanly, while "shutdown" (kernel power-off after the image) hung forever at a blinking cursor.
    # If it ever reboots or wakes by itself on AC again, see the notes in this file's history.
    HibernateMode = "platform shutdown";
  };
}
