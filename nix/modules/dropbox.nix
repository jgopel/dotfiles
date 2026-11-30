{
  den.aspects.dropbox = {
    provides.to-hosts.darwin.homebrew.casks = [ "dropbox" ];

    hmLinux = { pkgs, ... }: {
      home.packages = [ pkgs.dropbox ];

      # Home Manager's services.dropbox runs dropbox-cli from ~/.dropbox-hm, which
      # would ignore the existing ~/.dropbox account and ~/Dropbox folder.
      systemd.user.services.dropbox = {
        Unit = {
          Description = "Dropbox";
          # The daemon shows a tray icon, so it needs the Wayland session.
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${pkgs.dropbox}/bin/dropbox";
          ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
          KillMode = "control-group";
          Restart = "on-failure";
          Nice = 10;
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    };

    hmDarwin.launchd.agents.dropbox = {
      enable = true;
      config = {
        ProgramArguments = [
          "/usr/bin/open"
          "-g"
          "-a"
          "Dropbox"
        ];
        RunAtLoad = true;
      };
    };
  };
}
