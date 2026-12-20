{
  pkgs,
  pkgs-unstable,
  username,
  hostname,
  dotfiles,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system.nix
    ../../modules/desktop.nix
    ../../modules/bluetooth.nix
    ../../modules/amd.nix
    # ../../modules/nvidia.nix
    ../../modules/hyprland.nix
    # ../../modules/kde.nix
    ../../modules/personal.nix
    ../../modules/libvirt.nix
    ../../modules/vmware.nix
    ../../modules/openssh.nix
    ../../modules/wayvnc.nix
    ../../modules/dev.nix
    ../../modules/dev-ai.nix
    ../../modules/dev-az.nix
    ../../modules/dev-dotnet.nix
    ../../modules/dev-embedded.nix
    ../../modules/dev-go.nix
    ../../modules/dev-k8s.nix
    # ../../modules/dev-localai.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.supportedFilesystems = [ "ntfs" ];

  networking.hostName = hostname;
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  networking.interfaces."enp8s0".wakeOnLan = {
    enable = true;
    policy = [ "magic" ];
  };

  services.printing = {
    enable = true;
    browsedConf = ''
      BrowseRemoteProtocols dnssd
      CreateIPPPrinterQueues Driverless
      # Use the address returned by Avahi directly, bypassing .local lookup.
      DNSSDBasedDeviceURIs No
      IPBasedDeviceURIs IPv4
    '';
  };

  services.avahi = {
    enable = true;
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="0951", ATTR{idProduct}=="170f", GROUP="users", MODE="0660"
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="09da", ATTR{idProduct}=="72b2", TAG+="uaccess"
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="145f", ATTR{idProduct}=="02e7", GROUP="users", MODE="0660"

    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="3142", ATTR{idProduct}=="17a8", TAG+="uaccess"
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="046d", ATTR{idProduct}=="c077", TAG+="uaccess"
  '';

  services.sunshine = {
    enable = true;
    autoStart = true;
    openFirewall = true;
  };

  programs.gpu-screen-recorder = {
    enable = true;
    ui = {
      enable = true;
    };
    gtk = {
      enable = true;
    };
  };

  environment.systemPackages = with pkgs; [
    efibootmgr
    handbrake
  ];

  home-manager.users.${username} =
    { config, ... }:
    {
      home.file.".config/wallpaper.jpg".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/assets/053.png;

      home.file.".config/wallpaper.matugen.json".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/assets/053.matugen.json;

      home.file.".config/hypr-custom/hyprland.monitors.lua".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/hypr/hyprland.monitors.${hostname}.lua;

      home.file.".config/sunshine/sunshine.conf".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/sunshine/sunshine.conf;

      home.stateVersion = "24.11";
    };

  system.stateVersion = "24.11";
}
