{
  config,
  pkgs,
  lib,
  ...
}: lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  home.file.".pi/agent/extensions/subagent/config.json" = {
    source = ./subagent/config.json;
  };
}
