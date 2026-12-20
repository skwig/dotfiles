{
  pkgs,
  pkgs-unstable,
  pkgs-pr,
  username,
  dotfiles,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    discord
    pkgs-unstable.webcord
    spotify
    mpv
    vlc
    yt-dlp
    synology-drive-client
    pkgs-unstable.bolt-launcher
    foundry
    lutris
    mangohud
    wine-wayland
    qbittorrent
    gimp
    gamescope
    syncplay
    obsidian
    gnome-disk-utility
    pkgs-unstable.bitwarden-desktop
    remmina
    prismlauncher
    yubioath-flutter
    pkgs-pr.librepods
    poppler-utils
    trayscale
  ];

  programs.steam.enable = true;
  programs.steam.extraCompatPackages = with pkgs; [ proton-ge-bin ];
  # programs.steam.gamescopeSession = true;

  home-manager.users.${username} =
    { config, ... }:
    {
      home.file.".local/bin/gaming".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/gaming.sh;
    };

  programs.localsend = {
    enable = true;
    openFirewall = true;
  };

  services.tailscale = {
    enable = true;
  };

  environment.sessionVariables = {
    SSH_AUTH_SOCK = "/home/${username}/.bitwarden-ssh-agent.sock";
  };

  services.pcscd.enable = true;

  hardware.keyboard.zsa.enable = true;
}
