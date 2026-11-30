{
  den,
  lib,
  repoRoot,
  ...
}:

{
  den = {
    classes = {
      hmLinux = { };
      hmDarwin = { };
    };

    # Select the class before module evaluation, preserving imports and options.
    policies.home-manager-platform = { home, ... }: [
      (den.lib.policy.route {
        fromClass =
          {
            linux = "hmLinux";
            darwin = "hmDarwin";
          }
          .${(lib.systems.elaborate home.system).parsed.kernel.name};
        intoClass = "homeManager";
      })
    ];

    aspects.home-manager = {
      includes = [ den.policies.home-manager-platform ];

      homeManager = { config, pkgs, ... }: {
        programs.home-manager.enable = true;

        lib.file.mkRepoSymlink =
          path:
          assert lib.assertMsg (lib.path.hasPrefix repoRoot path)
            "mkRepoSymlink: ${toString path} is outside the repo";
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/${lib.path.removePrefix repoRoot path}";

        home.activation.report-changes = config.lib.dag.entryAnywhere ''
          if [[ -n "''${oldGenPath:-}" ]]; then
            ${pkgs.nvd}/bin/nvd diff "$oldGenPath" "$newGenPath" || true
          fi
        '';
      };
    };
  };
}
