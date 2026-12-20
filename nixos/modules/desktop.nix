{
  lib,
  pkgs,
  username,
  dotfiles,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    nvtopPackages.amd
    imagemagick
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

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  programs.zsh.ohMyZsh.plugins = lib.mkAfter [
    "kubectl"
    "web-search"
  ];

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
      home.file.".Xresources".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/Xresources/.Xresources;

      home.file.".config/gtk-3.0".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/gtk-3.0;
      home.file.".config/gtk-4.0".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/gtk-4.0;
      home.file.".config/wezterm".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/wezterm;

      dconf.settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
      };
    };
}
