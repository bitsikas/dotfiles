{
  config,
  pkgs,
  lib,
  ...
}: lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  home.file.".pi/agent/models.json" = {
    source = ./models.json;
  };
}
