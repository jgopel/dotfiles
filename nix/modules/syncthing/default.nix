{
  den.aspects.syncthing.__functor =
    _:
    {
      category,
      path,
      stignore,
      tunnels ? [ ],
    }:
    {
      # Each call must have its own identity so den retains multiple categories.
      name = "syncthing-${category}";
      provides.to-hosts.nixos.imports = [ ./battery-guard.nix ];
      homeManager = {
        imports = [ ./service.nix ];
        services.syncthing-user = {
          enable = true;
          clusters = [ category ];
          folders = [ { inherit path stignore; } ];
          inherit tunnels;
        };
      };
      hmLinux.imports = [ ./systemd.nix ];
      hmDarwin.imports = [ ./launchd.nix ];
    };
}
