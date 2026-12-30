{ self, ... }:
{
  den.aspects.jellyseerr.quadlet =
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
      pods.jellyseerr.podConfig = {
        publishPorts = [ "5055:5055" ];
        networks = [ "podman" ];
        labels = {
          "tailscale.service.jellyseerr.https" = "5055";
        };
      };
      volumes = {
        jellyseerr = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/jellyseerr/active";
        };
      };
      containers.jellyseerr-main.containerConfig = {
        image = "ghcr.io/fallenbagel/jellyseerr:2.7.3@sha256:9cc9e9ee6cd5cf5a23feb45c37742ba34cfd6314d81d259cddb373a97ac92cdd";
        pod = pods.jellyseerr.ref;
        mounts = [
          (mountVolume {
            volume = volumes.jellyseerr.ref;
            subpath = "/config";
            destination = "/app/config";
          })
        ];
      };
    };
}
