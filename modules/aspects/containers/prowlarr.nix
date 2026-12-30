{ self, ... }:
{
  den.aspects.prowlarr.quadlet =
    {
      osConfig,
      pods,
      volumes,
      ...
    }:
    let
      btrfsVolume = self.lib.btrfsVolume osConfig.disko;
      mountVolume = self.lib.mountVolume;
    in
    {
      pods.prowlarr.podConfig = {
        publishPorts = [
          "9696:9696"
        ];
        networks = [ "podman" ];
        labels = {
          "tailscale.service.prowlarr.https" = "9696";
        };
      };
      volumes = {
        prowlarr = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/prowlarr/active";
        };
      };
      containers.prowlarr-main.containerConfig = {
        image = "lscr.io/linuxserver/prowlarr:2.3.0@sha256:e50f3b188a7d1771b61f395c4203e35476bd3047683508740305e830e15bacf7";
        pod = pods.prowlarr.ref;
        mounts = [
          (mountVolume {
            volume = volumes.prowlarr.ref;
            subpath = "/config";
            destination = "/config";
          })
        ];
        environments = {
          PUID = "0";
          PGID = "0";
        };
      };
    };
}
