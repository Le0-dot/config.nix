{ self, ... }:
{
  den.aspects.radarr.quadlet =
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
      pods.radarr.podConfig = {
        publishPorts = [
          "7878:7878"
        ];
        networks = [ "podman" ];
        labels = {
          "tailscale.service.radarr.https" = "7878";
        };
      };
      volumes = {
        radarr = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/radarr/active";
        };
      };
      containers.radarr-main.containerConfig = {
        image = "ghcr.io/linuxserver/radarr:6.4.4@sha256:7a20f20de63706eee2ff6e4ac1f989a70c961f456aa47ccb6c78f2bb7657d9ae";
        pod = pods.radarr.ref;
        mounts = [
          (mountVolume {
            volume = volumes.radarr.ref;
            subpath = "/config";
            destination = "/config";
          })
          (mountVolume {
            volume = volumes.downloads.ref;
            destination = "/downloads";
          })
          (mountVolume {
            volume = volumes.movies.ref;
            destination = "/data";
          })
        ];
        environments = {
          PUID = "0";
          PGID = "0";
        };
      };
    };
}
