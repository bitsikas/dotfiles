{
  lib,
  config,
  pkgs,
  nixpkgs-unstable,
  inputs,
  ...
}: {
  imports = [./hardware/spectre.nix];

  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTRS{idVendor}=="0529", ATTRS{idProduct}=="0620", TAG+="uaccess"
  '';
  virtualisation.spiceUSBRedirection.enable = true;
  myFeatures.desktop = true;
  home-manager.users.kostas.myFeatures.desktop = true;
  nix = {
    settings.auto-optimise-store = true;
    package = pkgs.nixVersions.stable; # or versioned attributes like nixVersions.nix_2_8
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
  };
  # this takes a lot of time sometimes
  documentation.man.cache.enable = false;
  time.timeZone = "Europe/Bucharest";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.supportedLocales = ["all"];

  # Add ~/.local/bin to PATH
  environment.localBinInPath = true;
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.mutableUsers = true;

  #services.xserver.digimend.enable = true;
  environment.sessionVariables = {
    # QT_QPA_PLATFORM = "wayland-egl";
    KWIN_IM_SHOW_ALWAYS = "1";
    # Make GTK3 file-chooser settings discoverable
    # per https://github.com/NixOS/nixpkgs/issues/467783#issuecomment-3648708206
    #    GSETTINGS_SCHEMA_DIR = "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}/glib-2.0/schemas";

    # Force Firefox to use Wayland
    MOZ_ENABLE_WAYLAND = "1";

    # Force Qt apps to use Wayland and the IBus input module
    #QT_QPA_PLATFORM = "wayland;xcb";
    #QT_IM_MODULE = "ibus";
  };
  networking.networkmanager.enable = true;
  services.privoxy = {
    enable = true;
    # Bind on all interfaces: the tailnet address is dynamic (spectre is
    # 100.115.77.78 today, it used to be the headscale-era 100.64.0.5) and
    # net.ipv4.ip_nonlocal_bind is 0, so pinning an address breaks privoxy on
    # the next re-IP. 8118 is not in allowedTCPPorts, so only tailscale0
    # (trustedInterfaces) can reach it.
    settings.listen-address = "0.0.0.0:8118";
  };

  services.pcscd.enable = true;
  services.fwupd.enable = true;
  services.pulseaudio.enable = false;
  services.printing.enable = true;
  services.resolved.enable = true;
  services.printing.drivers = [
    pkgs.cnijfilter2
    pkgs.gutenprint
    pkgs.gutenprintBin
    pkgs.hplip
  ];

  nixpkgs.config.chromium.commandLineArgs = "--enable-features=UseOzonePlatform --ozone-platform=wayland";

  services.flatpak = {
    enable = true;
    #   # # Set the remotes to official flathub repo - Unecessary
    #   # remotes = [
    #   #   {
    #   #     name = "flathub";
    #   #     location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
    #   #   }
    #   # ];
    #   # # The packages to install
    #   # packages = [
    #   #   "com.github.tchx84.Flatseal"
    #   #   "com.usebottles.bottles"
    #   #   "org.freedesktop.Platform.VulkanLayer.vkBasalt/x86_64/25.08" # bottles # gets pinned
    #   #   "org.freedesktop.Platform.VulkanLayer.gamescope/x86_64/25.08" # bottles # gets pinned
    #   #   "org.freedesktop.Platform.VulkanLayer.MangoHud/x86_64/25.08" # bottles # gets pinned
    #   #   "com.obsproject.Studio.Plugin.OBSVkCapture" # bottles # gets pinned
    #   # ];
  };

  environment.systemPackages = with pkgs; [
    gnome-boxes
    pkgs.qemu
    # inputs.ghostty.packages.x86_64-linux.default
    _1password-cli
    bat
    blender
    chiaki-ng
    cifs-utils
    coreutils
    dconf
    fd
    ffmpeg
    kdePackages.plasma-keyboard
    mongodb-tools
    gimp
    gnome-tweaks
    gnomeExtensions.tailscale-qs
    gnomeExtensions.user-themes
    gst_all_1.gst-libav
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-ugly
    gst_all_1.gstreamer
    imv
    inetutils
    inkscape
    kdePackages.qtvirtualkeyboard
    krita

    # krita
    # (nixpkgs-unstable.krita.overrideAttrs (old: {
    #   version = "6.0.1";
    #   src = fetchurl {
    #     url = "https://download.kde.org/stable/krita/6.0.1/krita-6.0.1.1.tar.gz"; #"https://download.kde.org/stable/krita/6.0.0/krita-6.0.0.tar.gz";
    #     hash = "sha256-V8V+bwgAEqjLN8PafLfDA+ACTEcWgcgG2wqCr2x/hWw="; #"sha256-kytodhJvfGKeQn7j0BIwDIKGsFoYQnc1S0FK9kGg8e0=";
    #     # sha256 = "0v..."; # Replace with actual hash
    #   };
    # }))
    kubectl
    libinput-gestures
    libreoffice
    libwacom
    mangal
    minikube
    # mypaint
    nix-index
    ghostty
    pavucontrol
    qt5.qtwayland
    qt5.qtwayland
    qt6.qtwayland
    skaffold
    sof-firmware
    thunderbird
    transmission-remote-gtk
    vanilla-dmz
    vlc
    wireguard-tools
    wl-clipboard
  ];

  programs.nix-ld = {
    enable = true;
    libraries = [
      pkgs.gtk3
      pkgs.cairo
      pkgs.pango
      pkgs.harfbuzz
      pkgs.atk
      pkgs.gdk-pixbuf
      pkgs.glib
      pkgs.libepoxy
      pkgs.fontconfig

      pkgs.gst_all_1.gstreamer
      # Common plugins like "filesrc" to combine within e.g. gst-launch
      pkgs.gst_all_1.gst-plugins-base
      # Specialized plugins separated by quality
      pkgs.gst_all_1.gst-plugins-good
      pkgs.gst_all_1.gst-plugins-bad
      pkgs.gst_all_1.gst-plugins-ugly
      # Plugins to reuse ffmpeg to play almost every video format
      pkgs.gst_all_1.gst-libav
      # Support the Video Audio (Hardware) Acceleration API
    ];
  };
  programs.kdeconnect.enable = true;
  # programs.ssh.askPassword = lib.mkForce "${pkgs.plasma5Packages.ksshaskpass.out}/bin/kssaskpass";
  programs.kdeconnect.package = lib.mkDefault pkgs.gnomeExtensions.gsconnect;
  security.rtkit.enable = true;
  security.sudo.enable = true;
  services.openssh.enable = true;

  programs.firefox.package = pkgs.firefox.overrideAttrs (previousAttrs: {
    makeWrapperArgs =
      previousAttrs.makeWrapperArgs
      ++ [
        "--set"
        "GTK_IM_MODULE"
        "wayland"
        "--set"
        "MOZ_ENABLE_WAYLAND"
        "1"
      ];
  });
  programs.firefox.enable = true;
  programs.firefox.nativeMessagingHosts.packages = [pkgs.web-eid-app];
  programs.firefox.policies.SecurityDevices.p11-kit-proxy = "${pkgs.p11-kit}/lib/p11-kit-proxy.so";
  networking.nftables.enable = true;
  networking.firewall.allowedTCPPorts = [80 8080 8551 47984 47989 47990 48010];
  networking.firewall.allowedUDPPorts = [config.services.tailscale.port];
  networking.firewall.allowedUDPPortRanges = [
    {
      from = 47998;
      to = 48000;
    }
    {
      from = 8000;
      to = 8010;
    }
  ];
  networking.firewall.trustedInterfaces = ["tailscale0"];
  networking.hosts = {
    "127.0.0.1" = ["art.spectre.local" "fit.spectre.local" "miliacafe.spectre.local" "artframe.spectre.local" "liverecord.spectre.local"];
  };
  # networking.firewall.allowedUDPPorts = [];
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = false; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = false; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = false; # Open ports in the firewall for Steam Local Network Game Transfers
  };

  services.sunshine = {
    enable = true;
    # battery drain: start on demand via `systemctl --user start sunshine`
    autoStart = lib.mkForce false;
    capSysAdmin = true;
    openFirewall = true;
    settings.port = 47989;
    settings.file_apps = "/var/lib/sunshine-apps.json";
    # applications.apps = [];
  };

  services.mullvad-vpn.enable = true;
  services.blueman.enable = true;
  services.dbus = {
    enable = true;
    packages = with pkgs; [pkgs.dconf];
  };
  services.gnome.gnome-keyring.enable = true;
  services.gvfs.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  services.avahi = {
    publish = {
      enable = true;
      domain = true;
      addresses = true;
    };
    enable = true;
    nssmdns4 = true;
  };
  services.displayManager = {
    gdm.enable = true;
    gdm.debug = false;
  };
  environment.gnome.excludePackages = with pkgs; [
    # Core apps & utilities
    epiphany # Web browser
    geary # Email reader
    evince # Document viewer
    gedit # Text editor
    gnome-characters
    gnome-contacts
    gnome-maps
    gnome-music
    loupe
    gnome-tour
    totem # Video player
    yelp # Help viewer
  ];

  services.desktopManager = {
    gnome.enable = true;
    plasma6.enable = false;
    gnome.debug = false;
  };
  services.xserver.wacom.enable = true;
  #  services.displayManager.ly.enable = true;

  services.displayManager = {
    defaultSession = "gnome";
  };

  networking.firewall.enable = true;
  networking.firewall.allowPing = true;
  # networking.firewall.checkReversePath = false;

  services = {
    tailscale.enable = true;
    tailscale.useRoutingFeatures = "client";
    # gmktec advertises 10.0.0.0/8; without this the tailnet health check warns
    # "Some peers are advertising routes but --accept-routes is false".
    tailscale.extraSetFlags = ["--accept-routes"];
  };
  programs.command-not-found.enable = false;
  # for home-manager, use programs.bash.initExtra instead
  # programs.bash.interactiveShellInit = ''
  #   source ${pkgs.nix-index}/etc/profile.d/command-not-found.sh
  # '';

  programs.nix-index-database.comma.enable = true;
  programs.nix-index.enableFishIntegration = true;

  environment.pathsToLink = ["/libexec"];

  programs.fish.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  fonts.fontconfig.enable = true;
  fonts.enableDefaultPackages = true;
  fonts.fontconfig.defaultFonts = {
    serif = ["Noto Serif"];
    sansSerif = ["Noto Sans"];
    monospace = ["FiraCode"];
  };
  virtualisation.docker.enable = true;
  # virtualisation.virtualbox.host.enable = true;
  # users.extraGroups.vboxusers.members = ["kostas"];
  # virtualisation.virtualbox.host.enableExtensionPack = true;

  fonts.packages = with pkgs; [
    fira-code
    noto-fonts
    jetbrains-mono
    noto-fonts-color-emoji
    nerd-fonts.fira-code
    ubuntu-classic
    cantarell-fonts
    roboto
    roboto-serif
    google-fonts
  ];
  # high swappiness is correct for zram (in-memory swap)
  boot.kernel.sysctl."vm.swappiness" = 180;

  system.stateVersion = "22.05";
}
