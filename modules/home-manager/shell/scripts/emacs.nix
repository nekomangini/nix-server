{ pkgs, config, ... }:

let
  ec = "${config.programs.emacs.package}/bin/emacsclient";
  wm = import ./window-manager.nix { inherit pkgs; };
  script = pkgs.writeShellScriptBin;

  # ----- Helpers -----

  # Compositor focus first, then ask Emacs. Never creates a frame.
  emacs-focus = script "emacs-focus" ''
    ${wm.wm-focus-title}/bin/wm-focus-title "$1" && exit 0
    exec ${ec} -n -a "" -e "(let ((f (my/frame-named \"$1\"))) (when f (select-frame-set-input-focus f)))"
  '';

  # Singleton frame: focus TITLE if it exists, otherwise run CREATE
  emacsFrame =
    name: title: create:
    script name ''
      if [ "$(${ec} -a "" -e '(if (my/frame-named "${title}") "yes" "no")')" = '"yes"' ]; then
        exec ${emacs-focus}/bin/emacs-focus "${title}"
      fi
      ${create}
    '';

  # Popup frame with a fixed name (= window title)
  emacsPopup =
    name: title: form:
    script name ''
      exec ${ec} -n -c -a "" -F '((name . "${title}"))' -e '${form}'
    '';

  emacs-gui-wayland = emacsFrame "emacs-gui-wayland" "emacs-main" ''
    exec ${ec} -n -c -a "" -F '((name . "emacs-main"))'
  '';

  # Run elisp in the main frame
  emacsDo =
    name: form:
    script name ''
      ${emacs-gui-wayland}/bin/emacs-gui-wayland
      exec ${ec} -n -a "" -e '(with-selected-frame (my/main-frame) ${form})'
    '';

  # ----- X11 (i3 and qtile) -----
  emacs-gui-x11 = script "emacs-gui-x11" ''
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
in
{
  home.packages = [
    pkgs.abduco # keeps the sys vterm session alive if Emacs dies

    # ----- Main frame -----
    emacs-gui-wayland
    (script "emacs-dired-wayland" ''
      ${emacs-gui-wayland}/bin/emacs-gui-wayland
      exec ${ec} -n -a "" -e "(my/open-dir \"''${1:-$PWD}\")"
    '')
    (emacsDo "emacs-sys" "(my/vterm-sys)")
    (emacsDo "emacs-logs" "(my/vterm-logs)")

    # ----- Terminal and X11 -----
    (script "nkt" ''
      exec ${ec} -nw -a "" "$@"
    '')
    emacs-gui-x11
    (script "emacs-dired" ''
      ${emacs-gui-x11}/bin/emacs-gui-x11
      exec ${ec} -n "''${1:-$PWD}"
    '')

    # ----- Singleton frames -----
    (emacsFrame "emacs-term" "emacs-term" ''
      exec ${ec} -n -c -a "" -F '((name . "emacs-term"))' -e '(my/vterm-in-frame)'
    '')
    (emacsFrame "emacs-capture" "doom-capture" ''
      exec ${ec} -n -a "" -e '(+org-capture/open-frame)'
    '')
    (emacsFrame "emacs-org-agenda" "org-agenda" ''
      exec ${ec} -n -c -a "" -F '((name . "org-agenda"))' \
        -e '(progn (+workspace-switch "agenda" t) (org-agenda nil "a") (delete-other-windows))'
    '')
    (emacsFrame "emacs-org-index" "org-index" ''
      exec ${ec} -n -c -a "" -F '((name . "org-index"))' \
        -e '(progn (+workspace-switch "index" t) (find-file "~/notes/index.org"))'
    '')

    # ----- Popups -----
    (emacsPopup "emacs-agenda" "emacs-agenda" "(my/popup-agenda)")
    (emacsPopup "emacs-media" "emacs-media" "(my/popup-file \"~/notes/media.org\" \"media\")")
    (script "emacs-dropdown" ''
      exec ${ec} -n -c -a "" -F '((name . "emacs-dropdown"))' \
        -e '(doom/switch-to-scratch-buffer)'
    '')
  ];
}
