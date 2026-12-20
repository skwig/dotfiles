{
  pkgs,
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

    yazi
    oh-my-posh
    ncdu
  ];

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

  programs.zsh = {
    enable = true;
    ohMyZsh = {
      enable = true;
      plugins = [
        "sudo"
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

  home-manager.users.${username} =
    { config, ... }:
    {
      home.file.".zshrc".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/zsh/.zshrc;

      home.file.".local/bin/wake-blackbox".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/wake-blackbox.sh;
    };

  home-manager.backupFileExtension = "backup";
}
