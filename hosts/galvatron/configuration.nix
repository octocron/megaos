{
  pkgs,
  username,
  ...
}:
{
  #----------------------NixOS-MODULES-----------------#
  imports = [
    ./hardware-configuration.nix
    ./nebula.nix
    ../../apps
    ../../boot/grub.nix
    ../../core
    ../../drivers
    ../../users/megacron.nix
  ];

  #-----------------------DRIVERS----------------------#
  drivers = {
    amd.enable = false;
    intel.enable = true;
    nvidia.enable = true;
    nvidiaHL.enable = false;
    nvidiaPrime.enable = false;
  };

  #-----------------------ENVIRONMENT------------------#
  environment = {
    systemPackages = with pkgs; [
      arrpc
      brightnessctl
      ffmpegthumbnailer
      glib # needed for gsettings
      networkmanagerapplet
      pipewire.jack
    ];
  };

  #-----------------------HARDWARE---------------------#
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };

    enableRedistributableFirmware = true;

    sane = {
      enable = true;
      extraBackends = [ pkgs.sane-airscan ];
      disabledDefaultBackends = [ "escl" ];
    };
  };

  #-----------------------PROGRAMS-----------------------#
  programs = {
    gamemode.enable = true;
    gamescope = {
      enable = true;
      capSysNice = true;
      args = [
        "--rt"
        "--expose-wayland"
      ];
    };

    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    hyprland = {
      enable = true;
      withUWSM = true;
    };

    mtr.enable = true;

    nh = {
      enable = true;
      flake = "/home/${username}/projects/megaos";
      clean = {
        enable = true;
        extraArgs = "--keep-since 40d --keep 10";
      };
    };

    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      gamescopeSession.enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    tack.enable = true;
    zsh = {
      enable = true;
    };
  };

  #-----------------------SERVICES-----------------------#
  services = {
    # List services that should be enabled:
    fstrim.enable = true; # ssd optimizer
    gvfs.enable = true; # allow gtk based file managers to browse samba shares
    libinput.enable = true; # input handler
    mullvad-vpn.package = pkgs.mullvad-vpn;
    nfs.enable = true;
    printing.enable = false;
    #pulseaudio.enable = false;
    tumbler.enable = true; # image/video previewer
    udisks2.enable = true; # USB auto mounting

    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
      settings = {
        publish = {
          "disable-publishing" = false;
          disable-user-service-publishing = false;
          publish-addresses = true;
        };
      };
    };

    minecraft.enable = false;

    openssh = {
      enable = false;
      ports = [ 22 ];
      settings = {
        PermitRootLogin = "no"; # prevent root from SSH login
        PasswordAuthentication = true; # users can SSH using username and password
        KbdInteractiveAuthentication = true; # allow keyboard based auth
      };
    };

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    podman.enable = true;
    steam-servers = {
      satisfactory = {
        enable = true;
        autoStart = false;
        experimental = false;
        installDir = "/var/lib/satisfactory";
        openFirewall = false; # false when using nebula
      };
    };

    syncthing = {
      enable = false;
      user = "${username}";
      dataDir = "/home/${username}";
      configDir = "/home/${username}/.config/syncthing";
    };

    unbound.enable = false;

    xserver = {
      enable = true;
      videoDrivers = [ "nvidia" ];
      xkb = {
        layout = "us";
        variant = "";
      };
    };
  };

  #-----------------------SYSTEM-----------------------#
  system = {
    stateVersion = "23.11";
  };
}
