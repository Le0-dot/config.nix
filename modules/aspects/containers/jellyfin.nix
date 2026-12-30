{ self, ... }:
{
  den.aspects.jellyfin.quadlet =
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
      pods.jellyfin.podConfig = {
        publishPorts = [ "8096:8096" ];
        labels = {
          "tailscale.service.jellyfin.https" = "8096";
        };
        networks = [ "podman" ];
      };
      volumes = {
        jellyfin = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/jellyfin/active";
        };
        movies = btrfsVolume {
          disk = "data";
          subvol = "movies/active";
        };
        shows = btrfsVolume {
          disk = "data";
          subvol = "shows/active";
        };
        anime = btrfsVolume {
          disk = "data";
          subvol = "anime/active";
        };
      };
      containers.jellyfin-main.containerConfig = {
        image = "docker.io/jellyfin/jellyfin:12.0@sha256:baba630419915985442f315f08b0cf46d9f4c8a0cc4bd38e94a6d35751dd5ef5";
        pod = pods.jellyfin.ref;
        mounts = [
          (mountVolume {
            volume = volumes.jellyfin.ref;
            subpath = "/config";
            destination = "/config";
          })
          (mountVolume {
            volume = volumes.jellyfin.ref;
            subpath = "/cache";
            destination = "/cache";
          })
          (mountVolume {
            volume = volumes.movies.ref;
            destination = "/media/movies";
          })
          (mountVolume {
            volume = volumes.shows.ref;
            destination = "/media/shows";
          })
          (mountVolume {
            volume = volumes.anime.ref;
            destination = "/media/anime";
          })
          # TODO: use youtarr or similar to download youtube content
          # (mountVolume {
          #   volume = volumes.youtube.ref;
          #   destination = "/media/youtube";
          # })
        ];
        devices = [ "/dev/dri" ];
      };
    };
}
