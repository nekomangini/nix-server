{ pkgs, ... }:

let
  x11Screenshot = pkgs.writeScriptBin "x-screenshot" ''
    #!${pkgs.rakudo}/bin/raku
    use v6.d;

    # Define geometry map for monitors (X,Y,W,H)
    constant %GEOMETRY = (
        DP   => "0,0,1360,768",
        DVI  => "1360,0,1920,1080",
        HDMI => "3280,0,1080,1920",
        BOTH => "0,0,4360,1920",
    );

    sub MAIN(Str $monitor = "DVI") {
        # 1. Timestamp
        my $dt = DateTime.now;
        my $timestamp = sprintf("%d-%02d-%02d-%02d%02d%02d",
                                $dt.year, $dt.month, $dt.day,
                                $dt.hour, $dt.minute, $dt.second);

        # 2. Screenshot directory setup
        my $dir = "/home/nekomangini/Pictures/x11-screenshots";
        mkdir $dir unless $dir.IO.d;

        # 3. File name and Geometry lookup
        my $geom = %GEOMETRY{$monitor.uc} // die "Unknown monitor: $monitor.";
        my $file = "$dir/$monitor-{$timestamp}.png";

        say "📸 Capturing $monitor ($geom)...";

        # 4. Take screenshot (scrot)
        # The -a flag limits the capture area to the specified geometry ($geom)
        my $proc = run '${pkgs.scrot}/bin/scrot', '-a', $geom, $file, :err;

        # 5. Send dunst notification
        # Ensure the file exists before notifying
        if $proc.exitcode != 0 {
            note "❌ Scrot failed: " ~ $proc.err.slurp(:close);
            exit 1;
        }

        if $file.IO.e {
            say "✅ Saved to $file";
            run '${pkgs.dunst}/bin/dunstify', '-i', $file, "Screenshot Taken", "Saved as { $file.IO.basename }";
        }
    }
  '';
  x11SingleScreenScreenshot = pkgs.writeScriptBin "x-single-screenshot" ''
    #!${pkgs.rakudo}/bin/raku
    use v6.d;

    sub MAIN(Str $output = "HDMI-0") {
        # 1. Get geometry from xrandr (e.g. 1920x1080+0+0)
        my $xrandr = run('${pkgs.xrandr}/bin/xrandr', '--query', :out).out.slurp(:close);
        my $line = $xrandr.lines.first(*.starts-with("$output connected"))
            // die "Output $output not found or not connected.";
        $line ~~ / (\d+) 'x' (\d+) '+' (\d+) '+' (\d+) /
            or die "Could not parse geometry from: $line";
        my ($w, $h, $x, $y) = $/.map(*.Int);
        my $geom = "$x,$y,$w,$h";

        # 2. Timestamp + paths
        my $dt = DateTime.now;
        my $timestamp = sprintf("%d-%02d-%02d-%02d%02d%02d",
            $dt.year, $dt.month, $dt.day, $dt.hour, $dt.minute, $dt.second);
        my $dir = "/home/nekomangini/Pictures/x11-screenshots";
        mkdir $dir unless $dir.IO.d;
        my $label = $output.split('-').head;   # HDMI-0 -> HDMI
        my $file = "$dir/$label-$timestamp.png";

        say "📸 Capturing $output ($geom)...";

        # 3. Capture
        my $proc = run '${pkgs.scrot}/bin/scrot', '-a', $geom, $file, :err;
        if $proc.exitcode != 0 {
            note "❌ Scrot failed: " ~ $proc.err.slurp(:close);
            exit 1;
        }

        # 4. Notify
        say "✅ Saved to $file";
        run '${pkgs.dunst}/bin/dunstify', '-i', $file, "Screenshot Taken", "Saved as {$file.IO.basename}";
    }
  '';
in

{

  home.packages = [
    x11Screenshot
    x11SingleScreenScreenshot
  ];
}
