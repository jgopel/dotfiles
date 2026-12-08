{ den, ... }:

{
  den.aspects.ssh = {
    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.openssh_gssapi ];

      services.ssh-agent.enable = true;
    };

    server.provides.to-hosts.nixos.services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    server.provides.to-hosts.darwin.services.openssh = {
      enable = true;
      extraConfig = ''
        PasswordAuthentication no
        KbdInteractiveAuthentication no
        PermitRootLogin no
        AuthenticationMethods publickey
      '';
    };

    nascent = {
      includes = [ den.aspects.ssh ];

      homeManager.programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        settings = {
          sov-cpu-srv = {
            User = "jonathan";
          };
        };
      };
    };

    personal = {
      includes = [ den.aspects.ssh ];

      homeManager.programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        settings = {
          mnemosyne = {
            User = "root";
          };
        };
      };
    };
  };
}
