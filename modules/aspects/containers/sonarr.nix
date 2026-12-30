{ self, ... }:
{
  den.aspects.sonarr.quadlet =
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
      pods.sonarr.podConfig = {
        publishPorts = [
          "8989:8989"
        ];
        networks = [ "podman" ];
        labels = {
          "tailscale.service.sonarr.https" = "8989";
        };
      };
      volumes = {
        sonarr = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/sonarr/active";
        };
      };
      containers.sonarr-main.containerConfig = {
        image = "ghcr.io/linuxserver/sonarr:4.0.16@sha256:21c1c3d52248589bb064f5adafec18cad45812d7a01d317472955eef051e619b";
        pod = pods.sonarr.ref;
        mounts = [
          (mountVolume {
            volume = volumes.sonarr.ref;
            subpath = "/config";
            destination = "/config";
          })
          (mountVolume {
            volume = volumes.downloads.ref;
            destination = "/downloads";
          })
          (mountVolume {
            volume = volumes.shows.ref;
            destination = "/data/shows";
          })
          (mountVolume {
            volume = volumes.anime.ref;
            destination = "/data/anime";
          })
        ];
        environments = {
          PUID = "0";
          PGID = "0";
        };
      };
    };
}
