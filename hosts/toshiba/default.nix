{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
  ];

  # CPU performance scaling
  services.auto-cpufreq.enable = true;
  services.auto-cpufreq.settings = {
    battery = {
      governor = "powersave";
      turbo = "never";
    };
    charger = {
      governor = "performance";
      turbo = "auto";
    };
  };

  # Intel graphics
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-vaapi-driver
      libvdpau-va-gl
    ];
  };

  # gpu issues
  environment.variables = {
    LIBVA_DRIVER_NAME = "i965";
  };

  # Boot
  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
    timeoutStyle = "hidden";
  };
  boot.loader.timeout = 0;

  networking.hostName = "toshiba";
  system.stateVersion = "25.05";
}
