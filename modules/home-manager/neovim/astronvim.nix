{ pkgs, ... }:

{
  home.packages = [

    (pkgs.writeShellApplication {
      name = "av5";
      runtimeInputs = [ pkgs.neovim ];
      text = ''
        export NVIM_APPNAME="astronvim_v5"
        exec ${pkgs.neovim}/bin/nvim "$@"
      '';
    })

    (pkgs.writeShellApplication {
      name = "ad5";
      runtimeInputs = [ pkgs.neovide ];
      text = ''
        export NVIM_APPNAME="astronvim_v5"
        exec ${pkgs.neovide}/bin/neovide "$@"
      '';
    })

    (pkgs.writeShellApplication {
      name = "av7";
      runtimeInputs = [ pkgs.neovim ];
      text = ''
        export NVIM_APPNAME="astronvim_v7"
        exec ${pkgs.neovim}/bin/nvim "$@"
      '';
    })

    (pkgs.writeShellApplication {
      name = "ad7";
      runtimeInputs = [ pkgs.neovide ];
      text = ''
        export NVIM_APPNAME="astronvim_v7"
        exec ${pkgs.neovide}/bin/neovide "$@"
      '';
    })
  ];
}
