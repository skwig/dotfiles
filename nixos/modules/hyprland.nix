{
  lib,
  pkgs,
  pkgs-unstable,
  pkgs-skwig,
  username,
  dotfiles,
  ...
}:

{
  imports = [ ./remote-desktop-login ];

  home-manager.users.${username} =
    { config, ... }:
    {
      home.file.".config/hypr".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/hypr;

      home.file.".local/bin/dots-browser".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-browser.sh;
      home.file.".local/bin/dots-cliphist".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-cliphist.sh;
      home.file.".local/bin/dots-focus-layout".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-focus-layout.sh;
      home.file.".local/bin/dots-launcher".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-launcher.sh;
      home.file.".local/bin/dots-open-webui".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-open-webui.sh;
      home.file.".local/bin/dots-script-picker".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-script-picker.sh;
      home.file.".local/bin/dots-start".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-start.sh;
      home.file.".local/bin/dots-terminal".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-terminal.sh;
    };

  environment.systemPackages = with pkgs-unstable; [
    hyprls
    hyprshot
    hyprcursor
    adwaita-icon-theme
    papirus-icon-theme
    tuigreet
    wl-clipboard
    cliphist
    brightnessctl
    playerctl
    socat

    libnotify
    wtype
    pkgs-unstable.hyprpolkitagent

    pkgs-skwig.quickshell-skwig-dms
  ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1"; # chromium, electron
    MOZ_ENABLE_WAYLAND = "1"; # firefox

    XDG_SESSION_TYPE = "wayland";
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_DESKTOP = "Hyprland";
  };

  xdg.icons.fallbackCursorThemes = [ "Adwaita" ];

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
    package = pkgs-unstable.hyprland;
  };

  systemd.user.services.skwig-dms = {
    description = "Skwig DankMaterialShell";
    path = lib.mkForce [ ]; # inherit session PATH

    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];

    restartIfChanged = true;

    serviceConfig = {
      ExecStart = "${pkgs-skwig.quickshell-skwig-dms}/bin/skwig-dms";
      Environment = "QS_DISABLE_CRASH_HANDLER=1";
      Restart = "always";
    };
  };

  services.hypridle = {
    enable = true;
    package = pkgs-unstable.hypridle;
  };

  systemd.user.services.hypridle.path = lib.mkForce [ ]; # force inherit session PATH, so skwig-dms is accessible

  programs.uwsm = {
    enable = true;
    package = pkgs-unstable.uwsm;
  };

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs-unstable.tuigreet}/bin/tuigreet --remember --time --asterisks --cmd 'uwsm start -- hyprland-uwsm.desktop'";
      };
    };
    useTextGreeter = true;
  };

  services.logind = {
    settings = {
      Login = {
        HandlePowerKey = "suspend";
      };
    };
  };

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  # security.pam.services.hyprlock.enableGnomeKeyring = true;
  security.pam.services.login.enableGnomeKeyring = true;
  security.pam.services.polkit-1.enableGnomeKeyring = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;

    alsa.enable = true;
    alsa.support32Bit = true;

    pulse.enable = true;
  };
}
