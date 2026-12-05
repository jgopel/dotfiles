{ den, ... }:

{
  den.aspects.jonathan.desktop = {
    includes = [
      den.aspects."1pass".desktop
      den.aspects.agents.desktop
      den.aspects.dropbox
      den.aspects.firefox
      den.aspects.ghostty
      den.aspects.signal
    ];

    linux.__functor = _: desktopOptions: {
      includes = [
        den.aspects.jonathan.desktop
        (den.aspects.desktop desktopOptions)
      ];
    };

    macos.__functor = _: { omniwmSettingsFile }: {
      includes = [
        den.aspects.jonathan.desktop
        (den.aspects.macos { inherit omniwmSettingsFile; })
      ];
    };

    provides.to-hosts.darwin.homebrew.casks = [
      "discord"
      "google-chrome"
      "keepassxc"
      "slack"
    ];

    homeManager = { pkgs, ... }: { home.packages = [ pkgs.nerd-fonts.hack ]; };

    hmLinux = { pkgs, ... }: {
      home.packages = with pkgs; [
        discord
        google-chrome
        keepassxc
        slack
      ];
    };
  };
}
