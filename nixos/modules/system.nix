{
  lib,
  pkgs,
  pkgs-unstable,
  pkgs-24,
  username,
  dotfiles,
  allowUnfreePredicate,
  ...
}:
{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # nixpkgs.config.allowUnfree = true;
  nixpkgs.config.allowUnfreePredicate = allowUnfreePredicate;

  environment.localBinInPath = true;

  environment.systemPackages = with pkgs; [
    coreutils
    file
    fastfetch
    wget
    btop
    zip
    unzip

    nvtopPackages.amd

    yazi
    oh-my-posh
    imagemagick
    ncdu

    # TODO: Some sort of "desktop" section? These dont work in TTY or headless mode
    efibootmgr
    file-roller

    brave
    google-chrome
    wezterm
    xterm
    nautilus
    vscodium
  ];

  fonts = {
    fontconfig = {
      enable = true;
      defaultFonts.emoji = [
        "Twitter Color Emoji"
      ];
    };

    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      twemoji-color-font
      twitter-color-emoji
      inter
      material-symbols
    ];
  };

  time.hardwareClockInLocalTime = true;
  time.timeZone = "Europe/Bratislava";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "sk_SK.UTF-8";
    LC_IDENTIFICATION = "sk_SK.UTF-8";
    LC_MEASUREMENT = "sk_SK.UTF-8";
    LC_MONETARY = "sk_SK.UTF-8";
    LC_NAME = "sk_SK.UTF-8";
    LC_NUMERIC = "sk_SK.UTF-8";
    LC_PAPER = "sk_SK.UTF-8";
    LC_TELEPHONE = "sk_SK.UTF-8";
    LC_TIME = "sk_SK.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  programs.zsh = {
    enable = true;
    ohMyZsh = {
      enable = true;
      plugins = [
        "sudo"
        "kubectl"
        "web-search"
        "fzf"
      ];
    };
    syntaxHighlighting = {
      enable = true;
    };
  };

  programs.nh = {
    enable = true;
    flake = "/${dotfiles}/nixos/";
  };

  users.users.${username} = {
    isNormalUser = true;
    description = "${username}";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "dialout"
    ];
  };

  # for USBs
  services.udisks2.enable = true;

  xdg.directories.enable = true;

  environment.sessionVariables = {
    TERMINAL = "wezterm";
    BROWSER = "brave";

    XDG_SCREENSHOTS_DIR = "$HOME/Pictures/screenshots";
  };

  xdg.mime.defaultApplications = {
    "application/pdf" = "brave-browser.desktop";
    "text/plain" = "codium.desktop";
  };

  home-manager.users.${username} =
    { config, ... }:
    {
      home.file.".zshrc".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/zsh/.zshrc;
      home.file.".Xresources".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/Xresources/.Xresources;

      home.file.".config/gtk-3.0".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/gtk-3.0;
      home.file.".config/gtk-4.0".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/gtk-4.0;
      home.file.".config/wezterm".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/wezterm;

      home.file.".local/bin/wake-blackbox".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/wake-blackbox.sh;

      dconf.settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
      };

      home.stateVersion = "24.11";
    };

  home-manager.backupFileExtension = "backup";

  system.stateVersion = "24.11";
}
