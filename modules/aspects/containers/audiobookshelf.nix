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
        image = "ghcr.io/advplyr/audiobookshelf:3.0.1@sha256:75bb72d40f0bc36791f24c3a1aef95cd4ddab3e1e39ad5eab9ea4fca91a9ef69";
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
