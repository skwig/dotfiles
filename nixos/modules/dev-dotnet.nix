{
  pkgs,
  pkgs-unstable,
  username,
  dotfiles,
  ...
}:

let
  dotnetCombined =
    with pkgs-unstable.dotnetCorePackages;
    combinePackages [
      sdk_11_0
      sdk_10_0
      sdk_9_0_1xx
      sdk_8_0_1xx
      pkgs.dotnetCorePackages.sdk_7_0_3xx
    ];
in
{
  nixpkgs.config.permittedInsecurePackages = [ "dotnet-sdk-7.0.317" ];

  environment.systemPackages = with pkgs; [
    pkgs-unstable.rider
    roslyn-ls
    dotnetCombined
    powershell
  ];

  environment.sessionVariables = {
    DOTNET_ROOT = "${dotnetCombined}/share/dotnet";
  };

  home-manager.users.${username} =
    { config, ... }:
    {
      home.file.".ideavimrc".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/ideavim/.ideavimrc;

      home.file.".config/JetBrains/Rider2026.2/rider64.vmoptions".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/wayland/rider64.vmoptions;

      home.file.".local/bin/dots-rider-fzf".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-rider-fzf.sh;
      home.file.".local/bin/dots-rider-sln-fzf".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-rider-sln-fzf.sh;
      home.file.".local/bin/dots-rider-picker".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/dots-rider-picker.sh;
    };
}
