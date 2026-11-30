{ den, ... }:

{
  den = {
    hosts.x86_64-linux.mnemosyne-guest.users.jonathan = { };
    homes.x86_64-linux."jonathan@mnemosyne-guest".nixInstallation = "nixos";

    aspects = {
      mnemosyne-guest = {
        includes = [ den.aspects.unraid-guest ];
        nixos = {
          imports = [ ./hardware-configuration.nix ];

          fileSystems = {
            "/srv" = {
              device = "srv";
              fsType = "virtiofs";
              options = [ "nofail" ];
            };
            "/mnt/downloads" = {
              device = "downloads";
              fsType = "virtiofs";
              options = [ "nofail" ];
            };
            "/mnt/media" = {
              device = "media";
              fsType = "virtiofs";
              options = [ "nofail" ];
            };
          };
          systemd.services.docker.unitConfig.RequiresMountsFor = [
            "/srv"
            "/mnt/downloads"
            "/mnt/media"
          ];

          # The host's Arrow Lake iGPU is passed through for Plex hardware
          # transcoding. i915 needs its GuC/HuC firmware.
          hardware.enableRedistributableFirmware = true;
          # The VM has no emulated display: with the iGPU attached, QXL and
          # virtio-gpu both stop completing framebuffer commands, which hangs
          # the console and then systemd. Use the serial console instead
          # (`virsh console NixOS` on mnemosyne). Plex only needs the iGPU's
          # render and media engines, so skip its display init too.
          boot.kernelParams = [
            "console=ttyS0,115200"
            "i915.disable_display=1"
          ];

          networking = {
            hostName = "mnemosyne-guest";
            # Home Assistant and Plex run with host networking.
            firewall.allowedTCPPorts = [
              8123 # Home Assistant web UI
              1400 # Sonos event callbacks to Home Assistant
              32400 # Plex
            ];
            # Plex GDM discovery for local clients.
            firewall.allowedUDPPorts = [
              32410
              32412
              32413
              32414
            ];
          };
          system.stateVersion = "26.05";
        };
      };
      "jonathan@mnemosyne-guest" = {
        includes = [
          den.aspects.amp
          den.aspects.docker
          den.aspects.server
          den.aspects.jonathan.personal
          den.aspects.jonathan.personal-sync
        ];
        # TODO: Remove once the key is in ~/.ssh/authorized_keys. This key
        # already logs in, so copy it with `ssh-copy-id -f mnemosyne-guest`.
        user.openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGCX9KjSY8niuP8TJymQjreCMEHSH8dCfzdcNjWgv57l jonathan@nixos"
        ];
        homeManager.home.stateVersion = "26.05";
      };
    };
  };
}
