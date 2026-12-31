{ pkgs, ... }:

let
  wm = import ./window-manager.nix { inherit pkgs; };
  script = pkgs.writeShellScriptBin;

  kitty = "${pkgs.kitty}/bin/kitty";
  tmux = "${pkgs.tmux}/bin/tmux";
  hx = "${pkgs.helix}/bin/hx";

  kittySession = pkgs.writeText "kitty-session.conf" ''
    new_tab main
    launch ${tmux} new-session -A -s main

    new_tab monitor
    launch ${pkgs.htop}/bin/htop
  '';
in
{
  home.packages = [
    # Wayland
    (script "dev-workspace-wayland" ''
      exec ${wm.wm-focus}/bin/wm-focus dev-workspace-wayland \
        ${kitty} --class dev-workspace-wayland --session ${kittySession}
    '')

    # X11
    (script "dev-workspace" ''
      exec ${kitty} --session ${kittySession}
    '')

    (script "popup-terminal" ''
      exec ${kitty} "$@"
    '')

    # Editors in tmux
    (script "scratch-hx" ''
      exec ${tmux} new-session -A -s scratch ${hx}
    '')
    (script "helix-joplin" ''
      COMMAND_ARRAY=("${hx}" "$@")
      exec ${kitty} ${tmux} new-session -A -s joplin "''${COMMAND_ARRAY[@]}"
    '')
  ];
}
