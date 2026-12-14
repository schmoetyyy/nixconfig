# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:
let
#  sddm-astronaut = pkgs.sddm-astronaut.override {
#	embeddedTheme = "japanese_aesthetic";
#	themeConfig = {
#	  HeaderTextColor = "#d5c4a1";
#	  Background = "home/schmoetyyy/nixconfig/home/qhd-dots/wallpapers/umbrella.png";
#	};
#  };
in
{
  imports =
    [ # Include the results of the hardware scan.
      /etc/nixos/hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;   # the ESP fills up fast otherwise
  boot.loader.grub.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  
  boot.kernelPackages = pkgs.linuxPackages_cachyos-eac-bin;
  boot.kernelParams = [
    "lockdown=integrity"
    "lsm=landlock,lockdown,yama,integrity,bpf"
    "iommu.passthrough=0"
    "amd_iommu=on"
    "module.sig_enforce=1"
    "sysctl.kernel.kexec_load_disabled=1"
  ];

  swapDevices = [ { device = "/swapfile"; size = 16 * 1024; } ];
#  boot.resumeDevice = "/dev/disk/by-uuid/...";
#  boot.kernelParams = [ "resume_offset=..." ];  # nur bei Swap-Datei

  # IPv6 systemweit deaktivieren
  boot.kernel.sysctl = {
    "net.ipv6.conf.all.disable_ipv6" = 1;
    "net.ipv6.conf.default.disable_ipv6" = 1;
    "net.ipv6.conf.lo.disable_ipv6" = 1;
    "vm.vfs_cache_pressure" = 50;
    "vm.swappiness" = 10;
  #  "vm.max_map_count" = 2147483647;
  };

  chaotic.cachyos-eac.enable = true;

 # specialisation.eac.configuration = { pkgs, ... }: {
 #   nixpkgs.config.allowUnfreePackages = [ "epic-games-launcher" ];
 #   environment.systemPackages = [ pkgs.epic-games-launcher ];
 # };
  
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  networking.hostName = "snowline"; # Define your hostname.

  fileSystems."/home/schmoetyyy/HDD" = {
  device = "/dev/disk/by-uuid/110e5c9a-f0da-4e3a-93e9-c6b908822ba7";
  fsType = "ext4";  # oder ntfs, btrfs, etc. – je nach Dateisystem der HDD
  options = [ "nofail" "x-systemd.automount"];
};

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;
  networking.networkmanager.settings = {
    connectivity = {
        uri = "https://nmcheck.gnome.org/check_network_status.txt";
        interval = "300";
      };
  };
  
  nixpkgs.config.allowUnfree = true;

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
   i18n.defaultLocale = "en_US.UTF-8";
   console = {
     font = "Jetbrains Mono";
     keyMap = "de";
    # useXkbConfig = true; # use xkb.options in tty.
   };

    nix = {
    optimise.automatic = true;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 10d";
    };
  };


  services.xserver.xkb.layout = "de";
  services.xserver.enable = true;
  security.rtkit.enable = true;

  security.polkit.enable = true;


  

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

   services.pipewire = {
     enable = true;
     alsa.enable = true;
     alsa.support32Bit = true;
     pulse.enable = true;
   
     wireplumber.extraConfig."11-bluetooth-policy" = {
       "wireplumber.settings" = {
         "bluetooth.autoswitch-to-headset-profile" = true;
       };
     };
   };

   hardware.bluetooth = {
     enable = true;
     powerOnBoot = false;
   };
   services.blueman.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
   users.users.schmoetyyy = {
     isNormalUser = true;
     extraGroups = [ "wheel" "ydotool" "librepods" ]; # Enable ‘sudo’ for the user.
     packages = with pkgs; [
       tree
     ];
   };
   
  services.displayManager.sddm = {
    enable = true;
    #wayland.enable = true;

    package = pkgs.kdePackages.sddm;
  };

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

  services.printing.enable = true;
  services.printing.drivers = with pkgs; [
    gutenprint
    hplip
  ];
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  programs.firefox.enable = true;
  programs.localsend.enable = true;
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  programs.gpu-screen-recorder.enable = true;

  programs.ydotool.enable = true;

  programs.librepods.enable = true;

  programs.nix-ld = {
   enable = true;
   libraries = with pkgs; [
      pipewire
      libpulseaudio
      alsa-lib
     openssl
     stdenv.cc.cc.lib
   ];
  };

  nix.extraOptions = ''
    !include ~/.security/nixos/github-token.conf
  '';

  environment.systemPackages = with pkgs; [
    vim
    wget
    kitty
    fastfetch
    zed-editor
    obsidian
    librewolf
    hyprpaper
    polkit_gnome  #needed to start easy anti cheat
#    sddm-astronaut
    git
    zip
    unzip
    rofi
    qogir-icon-theme
    papirus-icon-theme
    pwvucontrol
    pulseaudio
    protonup-qt
    prismlauncher 
    osu-lazer
    file-roller #für zip
    #spotify
    spotify-player
    discord
    pinta
    seahorse  #passwörter gui
    yazi
    swaynotificationcenter
    cliphist
    wl-clipboard
    hyprpicker
    hyprsunset
    gimp
    vlc
    waybar
    resources
    wl-crosshair
    hyprshot
    easyeffects
    heroic
    networkmanagerapplet #für network gui
    gpu-screen-recorder-gtk
    libnotify
    ffmpeg #zum video cut beim clippen
    tor-browser
    #godot
    qogir-theme
    libreoffice
    stremio-linux-shell
    evince   #pdf reader
    #openshot-qt
    losslesscut
    socat  #für socket reading
    #opendrop  #airdrop für linux
    (writeShellScriptBin "soloist-fw" ''
      set -eu
      case "$1" in open|close) ;; *) exit 1 ;; esac
      case "$2" in ""|*[!0-9]*) exit 1 ;; esac
      [ "$2" -ge 1024 ] && [ "$2" -le 65535 ] || exit 1
      if [ "$1" = open ]; then
        ${iptables}/bin/iptables -I nixos-fw -p tcp -s 192.168.0.0/24 --dport "$2" -j nixos-fw-accept
      else
        ${iptables}/bin/iptables -D nixos-fw -p tcp -s 192.168.0.0/24 --dport "$2" -j nixos-fw-accept
      fi
    '')
  ] ++ [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
  fonts.packages = with pkgs; [
     nerd-fonts.jetbrains-mono
     jetbrains-mono
     nerd-fonts.iosevka
  ];
  
  security.sudo.extraRules = [{
    users = [ "schmoetyyy" ];
    commands = [{
      command = "/run/current-system/sw/bin/soloist-fw";
      options = [ "NOPASSWD" ];
   }];
  }];

  services.xserver.videoDrivers = [ "amdgpu" ];
  hardware.cpu.amd.updateMicrocode = true;
  systemd.tmpfiles.rules = [
    "w /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor - - - - performance"
  ];
  #hardware.opengl.enable = true;
  hardware.graphics.enable = true;
  hardware.graphics.extraPackages = [ pkgs.libva-vdpau-driver ];

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
   #environment.sessionVariables = {
   #Erlaubt Vulkan, mehr VRAM zu belegen (sehr wichtig für ARK)
   #RADV_FORCE_VULKAN_ICD = "radv";
   #Bessere Performance bei einigen UE5-Spielen
   #PROTON_ENABLE_NVAPI = "1";
   #Verhindert, dass Steam-Hardware-Beschleunigung streikt
   #STEAM_ENABLE_COMPAT_TOOL = "1";
   # };
  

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

  networking.firewall = {
    allowedUDPPorts = [ 53317 5353 ];
    allowedTCPPorts = [ 37139 ];
  };

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}


