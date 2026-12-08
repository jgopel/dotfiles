{
  den.aspects.discord.provides.to-hosts.darwin.homebrew.casks = [ "discord" ];

  den.aspects.discord.hmLinux = { pkgs, ... }: {
    home.packages = [
      (pkgs.discord.override {
        unwrappedDiscord = pkgs.discord.unwrappedDiscord.overrideAttrs (old: {
          # Discord 1.0.171 dropped the legacy module updater, so it fails with
          # "Cannot find module 'discord_desktop_core'" unless build_info.json
          # points it at the bundled modules. Remove once nixos-unstable has
          # https://github.com/NixOS/nixpkgs/pull/596428.
          nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.jq ];
          postInstall = ''
            for app in $out/opt/*/; do
              jq --arg root "''${app}modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
                "$app/resources/build_info.json" > build_info.json
              install -m444 build_info.json "$app/resources/build_info.json"
            done
          ''
          + (old.postInstall or "");
        });
      })
    ];
  };
}
