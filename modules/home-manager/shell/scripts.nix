{ pkgs, config, ... }:

let
  helix = pkgs.helix;
  kitty = pkgs.kitty;
  tmux = pkgs.tmux;
  foot = pkgs.foot;
  htop = pkgs.htop;
  emacs = config.programs.emacs.package;
  ec = "${emacs}/bin/emacsclient";

  # ===== Emacs Terminal =====
  nkt = pkgs.writeShellScriptBin "nkt" ''
    exec ${ec} -nw -a "" "$@"
  '';

  # ===== Focus by app id (used for kitty) =====
  wm-focus = pkgs.writeShellScriptBin "wm-focus" ''
    # usage: wm-focus <app_id> <command...>  — focus the window if it exists, else run the command
    app="$1"; shift
    jq=${pkgs.jq}/bin/jq

    if [ -n "''${NIRI_SOCKET:-}" ]; then
      id=$(niri msg --json windows \
        | $jq -r --arg a "$app" '[.[] | select(.app_id == $a)][0].id // empty')
      [ -n "$id" ] && exec niri msg action focus-window --id "$id"
    elif [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
      addr=$(${pkgs.hyprland}/bin/hyprctl clients -j \
        | $jq -r --arg a "$app" '[.[] | select((.class | ascii_downcase) == ($a | ascii_downcase))][0].address // empty')
      [ -n "$addr" ] && exec ${pkgs.hyprland}/bin/hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })"
    elif [ -n "''${MANGO_INSTANCE_SIGNATURE:-}" ]; then
      id=$(mmsg get all-clients 2>/dev/null \
        | $jq -r --arg a "$app" '
            [.. | objects
             | select(((.appid // .app_id // .class // "") | ascii_downcase) == ($a | ascii_downcase))][0]
            | (.id // empty)')
      [ -n "$id" ] && exec mmsg dispatch focusid "client,$id"
    fi
    exec "$@"
  '';

  # ===== Focus by exact window title; exit 0 if focused, 1 if not found =====
  wm-focus-title = pkgs.writeShellScriptBin "wm-focus-title" ''
    title="$1"
    jq=${pkgs.jq}/bin/jq

    if [ -n "''${NIRI_SOCKET:-}" ]; then
      id=$(niri msg --json windows \
        | $jq -r --arg t "$title" '[.[] | select(.title == $t)][0].id // empty')
      [ -n "$id" ] && niri msg action focus-window --id "$id" && exit 0
    elif [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
      addr=$(${pkgs.hyprland}/bin/hyprctl clients -j \
        | $jq -r --arg t "$title" '[.[] | select(.title == $t)][0].address // empty')
      [ -n "$addr" ] && ${pkgs.hyprland}/bin/hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null && exit 0
    elif [ -n "''${MANGO_INSTANCE_SIGNATURE:-}" ]; then
      id=$(mmsg get all-clients 2>/dev/null \
        | $jq -r --arg t "$title" '
            [.. | objects | select(((.title // .name // "") | tostring) == $t)][0]
            | (.id // empty)')
      [ -n "$id" ] && mmsg dispatch focusid "client,$id" >/dev/null && exit 0
    fi
    exit 1
  '';

  # Compositor focus first; if that fails, ask Emacs itself. Never creates a frame.
  emacs-focus = pkgs.writeShellScriptBin "emacs-focus" ''
    ${wm-focus-title}/bin/wm-focus-title "$1" && exit 0
    exec ${ec} -n -a "" -e "(let ((f (my/frame-named \"$1\"))) (when f (select-frame-set-input-focus f)))"
  '';

  # Singleton frame: focus it if a frame called TITLE exists, otherwise run CREATE.
  emacsFrame =
    name: title: create:
    pkgs.writeShellScriptBin name ''
      if [ "$(${ec} -a "" -e '(if (my/frame-named "${title}") "yes" "no")')" = '"yes"' ]; then
        exec ${emacs-focus}/bin/emacs-focus "${title}"
      fi
      ${create}
    '';

  # ===== Wayland Emacs =====
  emacs-gui-wayland = emacsFrame "emacs-gui-wayland" "emacs-main" ''
    exec ${ec} -n -c -a "" -F '((name . "emacs-main"))'
  '';

  # Run elisp in the MAIN frame (focusing/creating it first).
  emacsDo =
    name: form:
    pkgs.writeShellScriptBin name ''
      ${emacs-gui-wayland}/bin/emacs-gui-wayland
      exec ${ec} -n -a "" -e '(with-selected-frame (my/main-frame) ${form})'
    '';

  # Popup frame with a fixed name (= window title); mango's named scratchpad shows and hides it.
  emacsPopup =
    name: title: form:
    pkgs.writeShellScriptBin name ''
      exec ${ec} -n -c -a "" -F '((name . "${title}"))' -e '${form}'
    '';

  emacs-dired-wayland = pkgs.writeShellScriptBin "emacs-dired-wayland" ''
    ${emacs-gui-wayland}/bin/emacs-gui-wayland
    exec ${ec} -n -a "" -e "(my/open-dir \"''${1:-$PWD}\")"
  '';

  # ===== X11 Emacs (i3 and qtile) =====
  # Emacs focuses its own GUI frame (it sends _NET_ACTIVE_WINDOW), so no WM-specific
  # window lookup is needed. If there is no GUI frame (or no daemon), create one.
  emacs-gui-x11 = pkgs.writeShellScriptBin "emacs-gui-x11" ''
    found=$(${ec} -e '(let ((f (seq-find
                              (lambda (fr)
                                (and (display-graphic-p fr)
                                     (not (equal (frame-parameter fr (quote name))
                                                 "emacs-run-launcher"))))
                              (frame-list))))
                      (when f
                        (select-frame-set-input-focus f)
                        "yes"))' 2>/dev/null)

    if [ "$found" != '"yes"' ]; then
      exec ${ec} -c -n -a ""
    fi
  '';

  emacs-dired = pkgs.writeShellScriptBin "emacs-dired" ''
    ${emacs-gui-x11}/bin/emacs-gui-x11
    exec ${ec} -n "''${1:-$PWD}"
  '';

  # ===== KITTY =====
  kittySession = pkgs.writeText "kitty-session.conf" ''
    new_tab docs
    launch ${tmux}/bin/tmux new-session -A -s main

    new_tab monitor
    launch ${htop}/bin/htop
  '';
in

# TODO
# Simplify/Move to scripts/default.nix if possible
{
  home.packages = with pkgs; [
    # ===== Emacs =====
    nkt
    emacs-gui-wayland
    emacs-gui-x11
    emacs-dired
    emacs-dired-wayland

    (writeShellScriptBin "emacs-dropdown" ''
      exec ${ec} -n -c -a "" -F '((name . "emacs-dropdown"))' \
        -e '(doom/switch-to-scratch-buffer)'
    '')

    # ===== Emacs hub (mango binds) =====
    abduco # keeps the sys vterm session alive if Emacs dies

    # run in the main frame
    (emacsDo "emacs-sys" "(my/vterm-sys)")
    (emacsDo "emacs-logs" "(my/vterm-logs)")

    # singleton frames: focus if present, create otherwise
    (emacsFrame "emacs-term" "emacs-term" ''
      exec ${ec} -n -c -a "" -F '((name . "emacs-term"))' -e '(my/vterm-in-frame)'
    '')
    (emacsFrame "emacs-capture" "doom-capture" ''
      exec ${ec} -n -a "" -e '(+org-capture/open-frame)'
    '')

    # popup frames, driven by mango named scratchpads
    (emacsPopup "emacs-agenda" "emacs-agenda" "(my/popup-agenda)")
    (emacsPopup "emacs-media" "emacs-media" "(my/popup-file \"~/notes/media.org\" \"media\")")

    # ===== Wayland Terminal =====
    (writeShellScriptBin "dev-workspace-wayland" ''
      exec ${wm-focus}/bin/wm-focus dev-workspace-wayland \
        ${kitty}/bin/kitty --class dev-workspace-wayland --session ${kittySession}
    '')

    # ===== X11 Terminal =====
    (writeShellScriptBin "dev-workspace" ''
      exec ${kitty}/bin/kitty --session ${kittySession}
    '')

    (writeShellScriptBin "popup-terminal" ''
      exec ${kitty}/bin/kitty "$@"
    '')

    # ===== Scripts=====
    # Joplin
    (writeShellScriptBin "helix-joplin" ''
      COMMAND_ARRAY=("${helix}/bin/hx" "$@")
      exec ${kitty}/bin/kitty ${tmux}/bin/tmux new-session -A -s joplin "''${COMMAND_ARRAY[@]}"
    '')

    # ===== AUTOMATION =====
  ];
}
