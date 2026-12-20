{
  pkgs,
  username,
  dotfiles,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    neovim
    tree-sitter

    qt6.qtdeclarative

    nixd
    nixfmt

    prettierd
    fixjson
    tofu-ls
    bash-language-server

    lua51Packages.lua
    lua51Packages.luarocks
    lua-language-server
    stylua

    git
    gh
    lazygit

    lazydocker

    gcc
    gnumake
    cmake

    just

    go

    fzf
    ripgrep
    fd

    cargo

    nodejs_24

    jq
    yq
  ];

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    viAlias = true;
  };

  home-manager.users.${username} =
    { config, ... }:
    {
      home.file.".config/nvim".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/nvim;

      home.file.".local/bin/setup-git".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/setup-git.sh;
    };

  virtualisation.docker = {
    enable = true;
  };

  # for neovim LSPs etc
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [ ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };
}
