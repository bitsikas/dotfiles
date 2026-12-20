{
  config,
  pkgs,
  lib,
  ...
}: {
  home.file.".pi/agent/agents/council-auditor.md" = {
    source = ./council-auditor.md;
  };
  home.file.".pi/agent/agents/council-critique.md" = {
    source = ./council-critique.md;
  };
  home.file.".pi/agent/agents/council-strategist.md" = {
    source = ./council-strategist.md;
  };
}
