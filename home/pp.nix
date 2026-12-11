{ config, pkgs, ... }:

{
  home.username = "pp";
  home.homeDirectory = "/home/pp";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    weston
    mesa-demos
    vulkan-tools
    wayland-utils
    google-chrome
    papirus-icon-theme

    intellij-idea
  ];

  home.shellAliases = {
    ff = "fastfetch";

      redo = "sudo nixos-rebuild switch";
      redoboot = "sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations old && sudo nixos-rebuild boot";

      vconfig = "sudo vim /etc/nixos/configuration.nix";
      vflake = "sudo vim /etc/nixos/flake.nix";
      
      vpp = "sudo vim /etc/nixos/home/pp.nix";
      vniri = "sudo vim /etc/nixos/home/niri/config.kdl";

      pxy="https_proxy=http://10.158.101.1:8080";
  };

  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  programs.zsh = {
    enable = true;
    syntaxHighlighting.enable = true;
    autosuggestion.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "afowler";
      plugins = [ "git" "sudo" ];
    };
  };

  programs.foot = {
    enable = true;

    settings = {
      main = {
        pad = "8x3";
        font = "JetBrainsMono Nerd Font:size=14";
      };
    };
  };

  programs.fuzzel = {
    enable = true;

    settings = {
      main = {
        icon-theme="Papirus";
        terminal = "foot";
        layer = "overlay";
        width = 60;
        lines = 20;
        prompt = "❯ ";
        font = "JetBrainsMono Nerd Font:size=14";
      };

      colors = {
        background = "1e1e2eee";
        text = "cdd6f4ff";
        match = "89b4faff";
        selection = "45475aff";
        selection-text = "cdd6f4ff";
        border = "89b4faff";
      };

      border = {
        width = 2;
        radius = 12;
      };
    };
  };

  programs.waybar = {
    enable = true;

    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 32;
        margin-top = 3;
        margin-left = 8;
        margin-right = 8;

        spacing = 5;

        modules-left = [
          "niri/workspaces"
          "niri/window"
        ];

        modules-center = [
          "clock"
        ];

        modules-right = [
          "tray"
          "cpu"
          "memory"
          "network"
          "pulseaudio"
          "battery"
        ];

        "niri/workspaces" = {
          format = "{icon}";
          format-icons = {
            "1" = "󰎤";
            "2" = "󰎧";
            "3" = "󰎪";
            "4" = "󰎭";
            "5" = "󰎱";
          };
        };

        "niri/window" = {
          format = "{}";
          max-length = 30;
        };

        clock = {
          format = "{:%Y-%m-%d  %H:%M}";
          tooltip = false;
        };

        cpu = {
          format = "󰻠 {usage}%";
          interval = 2;
        };

        memory = {
          format = "󰍛 {percentage}%";
          interval = 5;
        };

        network = {
          format-wifi = "󰖩 {essid}";
          format-ethernet = "󰈀 Y";
          format-disconnected = "󰖪 X";
          tooltip-format = "{ifname}:{ipaddr}";
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "󰖁 Muted";
          format-icons = {
            default = [ "󰕿" "󰖀" "󰕾" ];
          };
        };

        tray = {
          #icon-size = 16;
          spacing = 5;
        };

        battery = {
          format = "󰁹 {capacity}%";
          format-charging = "󰂄 {capacity}%";
        };
      };
    };

    style = builtins.readFile ./waybar/waybar.css;
  };

  home.pointerCursor = {
    enable = true;
    package = pkgs.capitaine-cursors;
    name = "capitaine-cursors";
    size = 42;
  };
}
