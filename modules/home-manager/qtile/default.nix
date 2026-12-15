{ config, ... }:

let
  dotfiles = "${config.home.homeDirectory}/nix-server";
  symlink = config.lib.file.mkOutOfStoreSymlink;
in

{
  xdg.configFile."qtile" = {
    source = symlink "${dotfiles}/modules/home-manager/qtile/config";
  };

  imports = [
    ../rofi.nix
    ../picom.nix
    ./qtile-autostart.nix
    ../x11-emacs.nix
  ];

  # NOTE: commented out and used x11-emacs.nix
  # myModules.emacs.sessions.i3 = pkgs.emacs-gtk;
}
