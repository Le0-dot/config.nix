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
        image = "ghcr.io/linuxserver/radarr:6.0.4@sha256:c8a55bd83672d3b63dc20edf325277ce7dc3b69d4400568cc5bbc9e6a227ebf4";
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
