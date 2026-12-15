{ lib, ... }:

{
  services.picom = {
    # NOTE: Picom is an X11 compositor and is completely unnecessary under Wayland.
    # Enabling this would generate a background systemd service that will fail/crash
    # under Wayland compositors like Niri or Hyprland because no X server is present.
    enable = true;

    # Backend and VSync
    backend = "glx";
    vSync = true;

    # Shadows
    shadow = true;
    shadowOffsets = [
      (-7)
      (-7)
    ];
    shadowOpacity = 0.75; # Default from openSUSE config
    shadowExclude = [
      "name = 'Notification'"
      "_GTK_FRAME_EXTENTS@:c"
    ];

    # Fading
    fade = true;
    fadeSteps = [
      0.03
      0.03
    ];
    fadeDelta = 10;

    # Opacity
    inactiveOpacity = 0.9;
    activeOpacity = 1.0;

    # Additional picom settings
    settings = {
      # Shadows
      shadow-radius = 7;

      # Opacity and transparency
      frame-opacity = 0.7;
      inactive-opacity-override = false;

      # Focus exclusions - prevent these from becoming transparent when inactive
      focus-exclude = [
        "class_g = 'Vivaldi-stable'"
        "class_g = 'Brave-browser'"
        "class_g = 'brave-browser'"
        "class_g = 'Godot'"
        "class_g = 'io.github.alainm23.planify'"
      ];

      # Opacity rules for specific applications
      opacity-rule = [
        "100:class_g = 'Godot'"
        "100:class_g = 'jetbrains-studio'"
        "100:class_g = 'dev.zed.Zed'"
        "100:class_g = 'brave-browser'"
        "100:class_g = 'Godot'"
        "100:class_g = 'io.github.alainm23.planify'"
        "90:class_g  = 'kitty'"
      ];

      # Rounded corners (disabled in openSUSE config)
      corner-radius = 0;
      rounded-corners-exclude = [
        "window_type = 'dock'"
        "window_type = 'desktop'"
        "class_g = 'Qtile'"
        "QTILE_INTERNAL = 1"
      ];

      # Background blur
      blur = {
        method = "gaussian";
        size = 8;
        deviation = 12.0;
      };
      blur-kern = "3x3box";
      blur-background-exclude = [
        "_GTK_FRAME_EXTENTS@:c"
        "window_type = 'dock'"
        "window_type = 'desktop'"
        "class_g = 'Vivaldi-stable'"
        "class_g = 'okular'"
        "class_g = 'Qtile'"
        "class_g = 'Brave-browser'"
        "class_g = 'Godot'"
        "class_g = 'io.github.alainm23.planify'"
        "QTILE_INTERNAL = 1"
      ];

      # Window detection
      mark-wmwin-focused = true;
      mark-ovredir-focused = true;
      detect-rounded-corners = true;
      detect-client-opacity = true;
      detect-transient = true;
      use-damage = true;

      # Logging
      log-level = "warn";

      # Animations (appear on open/show)
      animations = ({
        triggers = [
          "open"
          "show"
        ];
        preset = "appear";
        direction = "up";
        scale = 0.9;
        duration = 0.2;
      });

      # Window type specific settings
      wintypes = {
        tooltip = {
          fade = true;
          shadow = true;
          opacity = 0.75;
          focus = true;
          full-shadow = false;
        };
        dock = {
          shadow = false;
          clip-shadow-above = true;
        };
        dnd = {
          shadow = false;
        };
        popup_menu = {
          opacity = 0.8;
        };
        dropdown_menu = {
          opacity = 0.8;
        };
      };
    };
  };

  # Defined, but not started by graphical-session.target (so Wayland never triggers it)
  systemd.user.services.picom.Install.WantedBy = lib.mkForce [ ];
}
