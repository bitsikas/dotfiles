{
  config,
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./bat/bat.nix
    ./fish/fish.nix
    ./git/git.nix
    ./nvim/nvim.nix
    ./ranger/ranger.nix
    ./starship/starship.nix
    ./tmux/tmux.nix
    # ./nushell/nushell.nix
    ./options.nix
    ./pi/models.nix
    ./pi/council-agents.nix
    ./pi/subagent-config.nix
  ];
  config = {
    home.file."${config.xdg.configHome}/sqlite3/sqliterc" = {
      source = ./sqliterc;
    };
    home.file.".pi/agent/extensions" = {
      source = ./pi/extensions;
      recursive = true;
    };
    programs.home-manager.enable = true;
    programs.fzf = lib.mkIf config.myFeatures.desktop {
      enable = true;
    };
    programs.zoxide = lib.mkIf config.myFeatures.desktop {
      enable = true;
    };
    programs.gh = lib.mkIf config.myFeatures.desktop {
      enable = true;
      settings = {
        git_protocol = "ssh";
        prompt = "enabled";
      };
    };

    programs.ssh = {
      enable = true;
      includes = ["config.d/*"];
      enableDefaultConfig = false;
      settings."*" = {
        ServerAliveInterval = 0;
        ServerAliveCountMax = 3;
        AddKeysToAgent = "no";
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
        ControlMaster = "auto";
        ControlPersist = "60m";
        ControlPath = "~/c-%r@%n";
        ForwardAgent = true;
        Compression = true;
      };
    };

    programs.direnv = lib.mkIf config.myFeatures.desktop {
      enable = true;
      nix-direnv.enable = true;
    };
    #  programs.direnv.package = pkgs.nix-direnv-flakes;
    home.packages = with pkgs;
      [
        _7zz
        dnsutils
        inetutils
        gnupg
        htop
        eza
        pass
        ripgrep
        rq
        tmux
        wget
        btop
        ctop
        mtr
      ]
      ++ lib.optionals config.myFeatures.desktop [
        alejandra
        d2
        docker
        glow
        jupyter
        nixfmt
        presenterm
        # pyright
        ranger
        ruff
        todo-txt-cli
        uv
        visidata
        zoxide
        ffmpeg
        llm-agents.pi
        openssh
      ];
  };
}
