{
  lib,
  pkgs,
  ...
}:
{
  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot = {
      enable = true;
      memtest86.enable = true;
    };
  };

  networking = {
    hostName = "misty";
    networkmanager = {
      enable = true;
    };
  };

  # See [readme](README.md#ipv6-troubleshooting)
  boot.kernelParams = [ "ipv6.disable=1" ];
  networking.enableIPv6 = false;

  # Allow REISUB (minus the E/I process-kill signal, which can bypass a
  # locked screen's lock process) to recover from a frozen system without
  # a hard power-off, which has caused btrfs corruption in the past.
  boot.kernel.sysctl."kernel.sysrq" = 180;
  boot.kernel.sysctl."kernel.panic" = 10;
  boot.kernel.sysctl."kernel.panic_on_oops" = 1;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-compute-runtime
    ];
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  services = {
    ollama = {
      enable = true;
      package = pkgs.ollama-vulkan;
      loadModels = [
        "qwen2.5-coder:7b"
        "deepseek-coder-v2:16b"
        "qwen2.5-coder:32b"
        "deepseek-r1:32b"
        "llama3.3:70b"
        "qwen2.5:72b"
      ];
    };

    automatic-timezoned.enable = true;

    geoclue2 = {
      enable = true;
      appConfig."automatic-timezoned" = {
        isAllowed = true;
        isSystem = true;
      };
    };

    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    kanata = {
      enable = true;
      keyboards.default = {
        config = ''
          (defsrc caps)
          (deflayer default esc)
        '';
      };
    };

    greetd = {
      enable = true;
      settings = {
        default_session = {
          command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd sway";
          user = "greeter";
        };
      };
    };

    logind = {
      settings.Login = {
        HandleLidSwitch = "suspend-then-hibernate";
        HandleLidSwitchDocked = "suspend-then-hibernate";
      };
    };

    upower = {
      enable = true;
      percentageLow = 20;
      percentageCritical = 10;
      percentageAction = 5;
      criticalPowerAction = "Hibernate";
    };

  };

  systemd.sleep.settings.Sleep.HibernateDelaySec = 300;

  security.polkit.enable = true;

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-termfilechooser
    ];
    config.common = {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
    };
    # programs.sway (nixos/modules/programs/wayland/sway.nix) sets its own
    # xdg.portal.config.sway with default = ["gtk"]. Since our session's
    # XDG_CURRENT_DESKTOP=sway, the portal daemon loads sway-portals.conf
    # instead of the generic portals.conf, so the FileChooser override above
    # is ignored unless it's also set here.
    config.sway."org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
  };

  environment.sessionVariables = {
    GTK_USE_PORTAL = "1";
  };

  programs = {
    sway = {
      enable = true;
      wrapperFeatures.gtk = true;
    };

    zsh.enable = true;

    gnupg.agent.enable = true;
  };

  users.users.jrutledge = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  environment.systemPackages =
    with pkgs;
    map lib.lowPrio [
      curl
      gitMinimal
    ];

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "claude-code"
      "obsidian"
    ];

  fonts = {
    packages = with pkgs; [
      dejavu_fonts
      nerd-fonts.dejavu-sans-mono
      nerd-fonts.symbols-only
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts = {
      monospace = [
        "DejaVuSansM Nerd Font"
        "Symbols Nerd Font"
        "Noto Color Emoji"
      ];
      sansSerif = [ "DejaVu Sans" ];
      serif = [ "DejaVu Serif" ];
    };
  };

  system.stateVersion = "25.11";
}
