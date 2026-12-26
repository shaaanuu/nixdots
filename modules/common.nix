{ inputs, pkgs, ... }:

let
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in

{
  imports = [
    ../modules/swaycut.nix
    ../modules/wireguard.nix
    ../modules/opencode.nix
    ../modules/android.nix
    ../modules/artcraft.nix
    ../modules/sddm.nix
    ../modules/gimp.nix
  ];

  nixpkgs.config.allowUnfree = true;
  programs.nix-ld.enable = true;
  home-manager.backupFileExtension = "backup";

  # sway stuffs...
  hardware.bluetooth.enable = true;
  programs.sway.enable = true;
  security.polkit.enable = true;
  hardware.graphics.enable = true;
  services = {
    dbus.enable = true;
    udev.enable = true;
  };
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config.common.default = "*";
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-wlr
    ];
  };

  # electron issues
  programs.dconf.enable = true;
  environment.sessionVariables = {
    XCURSOR_THEME = "Bibata-Modern-Classic";
    XCURSOR_SIZE = "20";
    NIXOS_OZONE_WL = "1";
  };

  # gpu issues
  environment.variables = {
    WLR_DIRECT_SCANOUT = "0";
    MESA_VK_WSI_PRESENT_MODE = "fifo";
  };

  # greeter
  systemd.tmpfiles.rules = let
    user = "shaaanuu";
    iconPath = ../assets/avatar;
  in [
    "f+ /var/lib/AccountsService/users/${user}  0600 root root -  [User]\\nIcon=/var/lib/AccountsService/icons/${user}\\n"
    "L+ /var/lib/AccountsService/icons/${user}  -    -    -    -  ${iconPath}"
  ];

  # gnome-keyring
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

  # zsh
  users.defaultUserShell = pkgs.zsh;
  environment.shells = with pkgs; [ zsh ];
  programs.zsh.enable = true;

  # Boot
  boot.consoleLogLevel = 0;
  boot.kernelParams = [ "quiet" "udev.log_priority=3" "usbcore.autosuspend=-1" ];

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # network
  networking.networkmanager.enable = true;
  systemd.services.NetworkManager-wait-online.enable = false;
  networking.networkmanager.dns = "none";
  networking.nameservers = [ "9.9.9.9" "149.112.112.112" "1.1.1.1" ];
  nix.settings = {
    substituters = [
      "https://mirror.sjtu.edu.cn/nix-channels/store"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://cache.nixos.org"
    ];
    http-connections = 128;
    max-substitution-jobs = 128;
    max-jobs = "auto";
  };

  # firewall stuffs
  networking.firewall.allowedTCPPorts = [ 53317 ];
  networking.firewall.allowedUDPPorts = [ 53317 ];

  # Time zone.
  time.timeZone = "Asia/Kolkata";

  # ios stuffs
  services.usbmuxd.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # Audio
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # User
  users.users.shaaanuu = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
    packages = with pkgs; [
      tree
    ];
  };

  # app image issues
  i18n.defaultLocale = "en_US.UTF-8";
  programs.appimage.enable = true;
  programs.appimage.package = pkgs.appimage-run.override {
    extraPkgs = pkgs: [
      pkgs.openssl
      pkgs.cacert
      pkgs.openal-soft
      pkgs.xcb-util-cursor
    ];
  };

  # packages in system profile.
  environment.systemPackages = with pkgs; [
    xdg-user-dirs
    vim
    wget
    foot
    git
    libimobiledevice
    ifuse
    libglvnd
    nodejs
    yt-dlp
    libreoffice-fresh
    atomicparsley
    cmake
    aria2
    btop
    proton-authenticator
    kdePackages.kdenlive

    # python
    (python3.withPackages (python-pkgs: with python-pkgs; [
      pip
      ffmpeg
    ]))
  ] ++ [
    # unstable.pkg_name
  ];

  # Thunar
  programs.thunar.enable = true;
  services.tumbler.enable = true;
  programs.thunar.plugins = with pkgs; [
    thunar-archive-plugin
    thunar-volman
  ];

  # Fonts
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    corefonts
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
