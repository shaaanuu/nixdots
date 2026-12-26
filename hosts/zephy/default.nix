{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/ollama.nix
  ];

  # Nvidia
  services.xserver.videoDrivers = [
    "amdgpu"
    "nvidia"
  ];
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;

    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;

      amdgpuBusId = "PCI:4@0:0:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };
  };

  # Asus
  services.asusd = {
    enable = true;
  };

  # Boot
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    efiInstallAsRemovable = false;
    useOSProber = false;
    timeout = 0;
    timeoutStyle = "hidden";
  };

  boot.loader.efi = {
    canTouchEfiVariables = true;
    efiSysMountPoint = "/boot";
  };

  boot.loader.timeout = 0;

  networking.hostName = "zephy";
  system.stateVersion = "26.11";
}
