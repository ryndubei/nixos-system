# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  lib,
  ...
}:

let
  libvirtEnabled = config.virtualisation.libvirtd.enable;
in
{
  # Symlink this directory into /run/current-system
  system.systemBuilderCommands = ''
    ln -s ${./.} $out/nixos-config
  '';

  # Nix features
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Assumption: root LUKS device is on an SSD

  # Allow discards (TRIM) for root LUKS device
  boot.initrd.luks.devices.cryptroot.allowDiscards = true;

  # Bypass dm-crypt's workqueues on root: improves SSD performance
  boot.initrd.luks.devices.cryptroot.bypassWorkqueues = true;

  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Use mac address randomisation for wifi
  networking.networkmanager.wifi.macAddress = "random";

  # university vpn plugins
  networking.networkmanager.plugins = with pkgs; [
    networkmanager-l2tp
    networkmanager-openvpn
  ];

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Remove certain Gnome packages
  environment.gnome.excludePackages = (
    with pkgs;
    [
      gnome-remote-desktop # remote desktop server
      gnome-connections # remote desktop GUI
      epiphany
    ]
  );

  services.xserver.wacom.enable = true;

  # https://github.com/NixOS/nixpkgs/issues/195936#issuecomment-1278954466
  environment.sessionVariables.GST_PLUGIN_SYSTEM_PATH_1_0 =
    lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0"
      [
        pkgs.gst_all_1.gst-plugins-good
        pkgs.gst_all_1.gst-plugins-bad
        pkgs.gst_all_1.gst-plugins-ugly
      ];

  # Daemon for updating firmware (needed for Device Security section in Gnome Settings)
  services.fwupd.enable = true;

  # A micro-compositor for games and video players, installed system-wide to
  # improve performance via CAP_SYS_NICE
  programs.gamescope.enable = true;
  programs.gamescope.capSysNice = true;

  # Configure keymap in X11
  services.xserver = {
    xkb.layout = "gb";
    xkb.variant = "";
  };

  # Configure console keymap
  console.keyMap = "uk";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  services.bootvine.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.vasilysterekhov = {
    isNormalUser = true;
    description = "Vasily Sterekhov";
    extraGroups = [
      "networkmanager"
      "wheel"
    ]
    ++ (lib.optional libvirtEnabled "libvirtd");
    packages = [ ];
  };

  security.pam.enableFscrypt = true;

  services.mullvad-vpn.enable = true;
  services.mullvad-vpn.gui.enable = true;
  # mullvad-exclude is unused and therefore disabled
  services.mullvad-vpn.enableExcludeWrapper = false;
  # mullvad requires resolved to be enabled to work
  services.resolved.enable = true;

  services.tailscale = {
    enable = true;
    disableTaildrop = true;
    disableUpstreamLogging =  true;
  };

  # Add fish shell
  programs.fish.enable = true;

  # Firejail, a sandboxing tool
  programs.firejail.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Install Git
  programs.git.enable = true;

  # Allow running executables not built for NixOS
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    (runCommandLocal "steam-run-lib" { } ''
      mkdir $out
      ln -s ${steam-run-free.fhsenv}/usr/lib64 $out/lib
      ln -s ${steam-run-free.fhsenv}/usr/include $out/include
    '')
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  services.locate = {
    enable = true;
    prunePaths = [
      "/tmp"
      "/var/tmp"
      "/var/cache"
      "/var/lock"
      "/var/run"
      "/var/spool"
      "/nix/store"
      "/nix/var/log/nix"
      "/snapshots"
      "/mnt/cryptroot"
    ];
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.05"; # Did you read the comment?

  # Enable sync (s), reboot (b) and remount (u) read-only (see https://bugs.launchpad.net/ubuntu/+source/linux/+bug/194676)
  boot.kernel.sysctl."kernel.sysrq" = 176; # NixOS default: 16 (only the sync command)
  # Documentation: https://www.kernel.org/doc/html/latest/admin-guide/sysrq.html

  # Chromium instance that ignores custom DNS settings for logging into captive portals
  programs.captive-browser = {
    enable = true;
    # must specify particular interface if true
    bindInterface = false;
  };

  # Incrementally optimise the store when a new path is added
  nix.settings.auto-optimise-store = true;

  # haskell.nix and https://github.com/input-output-hk/devx
  nix.settings.trusted-public-keys = [
    "hydra.iohk.io:f/Ea+s+dFdN+3Y/G+FDgSq+a5NEWhJGzdjvKNGv0/EQ="
    "loony-tools:pr9m4BkM/5/eSTZlkQyRt57Jz7OMBxNSUiMC4FkcNfk="
    "ghc-nix.cachix.org-1:wI8l3tirheIpjRnr2OZh6YXXNdK2fVQeOI4SVz/X8nA="
    "haskell-language-server.cachix.org-1:juFfHrwkOxqIOZShtC4YC1uT1bBcq2RSvC7OMKx0Nz8="
    "ros.cachix.org-1:dSyZxI8geDCJrwgvCOHDoAfOm5sV1wCPjBkKL+38Rvo="
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="

    # SSH substituter cache key
    "nixos-desktop-1:uw4gx1dFkH4eaoqQjCFhBdw4dOCUD7pDOhxMgnsv8jc="

    "nixos-laptop-1:gAV7/Xv0mLFFegg7g4XtSag3JNbRe6KUWm6fnlEfhn4="
  ];
  nix.settings.trusted-substituters = [
    "https://ros.cachix.org"
    "https://cache.iog.io"
    "https://cache.zw3rk.com"
    "https://ghc-nix.cachix.org"
    "https://haskell-language-server.cachix.org"
    "https://nix-community.cachix.org"

    # SSH substituter
    "ssh://nix-ssh@nixos-desktop?ssh-key=/home/vasilysterekhov/.ssh/local_cache_client"
  ];

  # Sign all derivations using the local cache key
  nix.settings.extra-secret-key-files = [ "/etc/nix/key.private" ];

  systemd.services.nix-generate-cache-key = {
    description = "Generate local Nix cache key, if not present";
    wantedBy = [ "multi-user.target" ];
    unitConfig.ConditionPathExists = "!/etc/nix/key.private";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.nix}/bin/nix-store --generate-binary-cache-key ${config.networking.hostName}-1 /etc/nix/key.private /etc/nix/key.public";
    };
  };

  # Keep build dependencies
  nix.settings.keep-outputs = true;

  zramSwap.enable = true;
  # https://wiki.archlinux.org/title/Zram#Optimizing_swap_on_zram
  boot.kernel.sysctl."vm.swappiness" = 180;
  boot.kernel.sysctl."vm.watermark_boost_factor" = 0;
  boot.kernel.sysctl."vm.watermark_scale_factor" = 125;
  boot.kernel.sysctl."vm.page-cluster" = 0;

  hardware.keyboard.qmk.enable = true;
  hardware.keyboard.qmk.keychronSupport = true;

  services.rsyncd = {
    enable = true;
    socketActivated = true;
    settings = {
      globalSection = {
        "use chroot" = true;
        "transfer logging" = true;
      };
      sections.music = {
        gid = "users";
        "comment" = "Василий's music share";
        "path" = "/home/vasilysterekhov/Music";
      };
      sections.public = {
        gid = "users";
        "comment" = "Василий's public folder";
        "path" = "/home/vasilysterekhov/Public";
      };
      sections.games = {
        gid = "users";
        "comment" = "Василий's Games folder";
        "path" = "/home/vasilysterekhov/Games";
      };
    };
  };
  networking.firewall.interfaces.${config.services.tailscale.interfaceName}.allowedTCPPorts = [
    config.services.rsyncd.port
  ];
}
