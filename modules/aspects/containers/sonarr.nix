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
        image = "ghcr.io/linuxserver/sonarr:4.0.20@sha256:d6bac2bcea29983e4588289bfcea8264639a7f2fce5d2a71af2c4283c15e9293";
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
