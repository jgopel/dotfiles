{ lib, ... }:

{
  den.aspects.laptop.built-in-keyboard-lock.__functor =
    _:
    {
      builtInIds,
      lockChord ? [
        "f1"
        "f12"
      ],
      holdMs ? 1000,
    }:
    let
      chord = lib.concatStringsSep "+" lockChord;
      toggle =
        tap:
        if holdMs == null then "toggle(locked)" else "timeout(${tap}, ${toString holdMs}, toggle(locked))";
    in
    {
      name = "built-in-keyboard-lock";
      nixos = { config, pkgs, ... }: {
        environment.etc."keyd/built-in-keyboard-locked" = {
          # keyd rejects includes whose symlinks resolve outside /etc/keyd.
          mode = "0444";
          source = pkgs.runCommand "keyd-built-in-keyboard-locked" { } ''
            {
              echo '[locked]'
              ${config.services.keyd.package}/bin/keyd list-keys | grep '^[a-z0-9]' | sed 's/$/ = noop/'
            } > $out
          '';
        };
        systemd.services.keyd.restartTriggers = [
          config.environment.etc."keyd/built-in-keyboard-locked".source
        ];
        services.keyd = {
          enable = true;
          keyboards.builtIn = {
            ids = builtInIds;
            settings.main.${chord} = toggle "macro(${lib.concatStringsSep " " lockChord})";
            extraConfig = ''
              include built-in-keyboard-locked

              [locked]
              ${chord} = ${toggle "noop"}
            '';
          };
        };
      };
    };
}
