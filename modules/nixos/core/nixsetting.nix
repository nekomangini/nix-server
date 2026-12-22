{ ... }:

{
  # Allow unfree packages
  nixpkgs.config = {
    allowUnfree = true;
  };

  nix.settings = {
    # Enable the Flakes feature and the accompanying new nix command-line tool
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Keep builds fom starving running services
    max-jobs = 2;
    cores = 4;

    # Auto-GC if free space drops below 10 GiB, stop at GiB
    min-free = 10 * 1024 * 1024 * 1024;
    max-free = 50 * 1024 * 1024 * 1024;
  };
}
