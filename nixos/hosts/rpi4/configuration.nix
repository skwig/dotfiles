{
  pkgs,
  username,
  hostname,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system.nix
    ../../modules/openssh.nix
  ];

  # Use the extlinux boot loader. (NixOS wants to enable GRUB by default)
  boot.loader.grub.enable = false;
  # Enables the generation of /boot/extlinux/extlinux.conf
  boot.loader.generic-extlinux-compatible.enable = true;

  networking.hostName = hostname;
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  environment.systemPackages = with pkgs; [
    # From dev.nix
    nixd
    nixfmt
    git
    gh
    lazygit
    lazydocker
    just
    fzf
    ripgrep
    fd
    jq

    # Own
    wakeonlan
  ];

  # --- From dev.nix START ---
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    viAlias = true;
  };

  virtualisation.docker = {
    enable = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };
  # --- From dev.nix END ---

  home-manager.users.${username}.home.stateVersion = "26.05";
  system.stateVersion = "26.05";
}
