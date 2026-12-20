{
  lib,
  pkgs-cuttingedge,
  username,
  dotfiles,
  ...
}:

{
  environment.systemPackages = [
    pkgs-cuttingedge.opencode
    # codex
    # claude-code
  ];

  systemd.services.opencode = {
    description = "OpenCode shared service";
    wantedBy = [ "multi-user.target" ];
    path = [
      "/etc/profiles/per-user/${username}"
      "/run/current-system/sw"
    ];
    serviceConfig = {
      User = username;
      WorkingDirectory = "~";
      ExecStart = "${lib.getExe pkgs-cuttingedge.opencode} serve --service";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  home-manager.users.${username} =
    { config, ... }:
    {
      home.file.".config/opencode/opencode.json".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/opencode/opencode.json;
      home.file.".config/opencode/cli.json".source =
        config.lib.file.mkOutOfStoreSymlink "/${dotfiles}/opencode/cli.json";
      home.file.".config/opencode/command/superpowers-brainstorming.md".source =
        config.lib.file.mkOutOfStoreSymlink "/${dotfiles}/opencode/command/superpowers-brainstorming.md";
      home.file.".config/opencode/command/superpowers-executing-plans.md".source =
        config.lib.file.mkOutOfStoreSymlink "/${dotfiles}/opencode/command/superpowers-executing-plans.md";
      home.file.".config/opencode/command/superpowers-writing-plans.md".source =
        config.lib.file.mkOutOfStoreSymlink "/${dotfiles}/opencode/command/superpowers-writing-plans.md";

      home.file.".local/bin/occ".source = config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/occ.sh;
      home.file.".local/bin/opencode-latest".source =
        config.lib.file.mkOutOfStoreSymlink /${dotfiles}/bin/opencode-latest.sh;
    };
}
