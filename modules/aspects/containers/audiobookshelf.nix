{ self, ... }:
{
  den.aspects.audiobookshelf.quadlet =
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
      pods.audiobookshelf.podConfig = {
        publishPorts = [ "13378:80" ];
        labels = {
          "tailscale.service.audiobookshelf.https" = "13378";
        };
      };
      volumes = {
        audiobookshelf = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/audiobookshelf/active";
        };
        audiobooks = btrfsVolume {
          disk = "data";
          subvol = "audiobooks/active";
        };
      };
      containers.audiobookshelf-main.containerConfig = {
        image = "ghcr.io/advplyr/audiobookshelf:2.39.0@sha256:2a75a62a6f03133ec03a9464f925269fb97c9ccc2d044a469641d79297cf10ed";
        pod = pods.audiobookshelf.ref;
        mounts = [
          (mountVolume {
            volume = volumes.audiobookshelf.ref;
            subpath = "/config";
            destination = "/config";
          })
          (mountVolume {
            volume = volumes.audiobookshelf.ref;
            subpath = "/metadata";
            destination = "/metadata";
          })
          (mountVolume {
            volume = volumes.audiobooks.ref;
            destination = "/audiobooks";
          })
        ];
      };
    };
}
