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
        image = "ghcr.io/advplyr/audiobookshelf:2.31.0@sha256:e23adb24848d99d19cd1e251aee4e1e12ed4f5effc8ccb21754b062b6a06cf66";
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
