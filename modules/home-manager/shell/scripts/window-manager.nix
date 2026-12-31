{ pkgs, ... }:

let
  jq = "${pkgs.jq}/bin/jq";
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
in
{
  # Focus by app id, else run the command
  wm-focus = pkgs.writeShellScriptBin "wm-focus" ''
    # usage: wm-focus <app_id> <command...>
    app="$1"; shift

    if [ -n "''${NIRI_SOCKET:-}" ]; then
      id=$(niri msg --json windows \
        | ${jq} -r --arg a "$app" '[.[] | select(.app_id == $a)][0].id // empty')
      [ -n "$id" ] && exec niri msg action focus-window --id "$id"
    elif [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
      addr=$(${hyprctl} clients -j \
        | ${jq} -r --arg a "$app" '[.[] | select((.class | ascii_downcase) == ($a | ascii_downcase))][0].address // empty')
      [ -n "$addr" ] && exec ${hyprctl} dispatch "hl.dsp.focus({ window = \"address:$addr\" })"
    elif [ -n "''${MANGO_INSTANCE_SIGNATURE:-}" ]; then
      id=$(mmsg get all-clients 2>/dev/null \
        | ${jq} -r --arg a "$app" '
            [.. | objects
             | select(((.appid // .app_id // .class // "") | ascii_downcase) == ($a | ascii_downcase))][0]
            | (.id // empty)')
      [ -n "$id" ] && exec mmsg dispatch focusid "client,$id"
    fi
    exec "$@"
  '';

  # Focus by exact window title; exit 1 if not found
  wm-focus-title = pkgs.writeShellScriptBin "wm-focus-title" ''
    title="$1"

    if [ -n "''${NIRI_SOCKET:-}" ]; then
      id=$(niri msg --json windows \
        | ${jq} -r --arg t "$title" '[.[] | select(.title == $t)][0].id // empty')
      [ -n "$id" ] && niri msg action focus-window --id "$id" && exit 0
    elif [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
      addr=$(${hyprctl} clients -j \
        | ${jq} -r --arg t "$title" '[.[] | select(.title == $t)][0].address // empty')
      [ -n "$addr" ] && ${hyprctl} dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null && exit 0
    elif [ -n "''${MANGO_INSTANCE_SIGNATURE:-}" ]; then
      id=$(mmsg get all-clients 2>/dev/null \
        | ${jq} -r --arg t "$title" '
            [.. | objects | select(((.title // .name // "") | tostring) == $t)][0]
            | (.id // empty)')
      [ -n "$id" ] && mmsg dispatch focusid "client,$id" >/dev/null && exit 0
    fi
    exit 1
  '';
}
