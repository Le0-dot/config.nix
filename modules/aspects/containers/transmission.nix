{ self, ... }:
{
  den.aspects.transmission.quadlet =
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
      pods.transmission.podConfig = {
        publishPorts = [
          "9091:9091"
          "51413:51413/tcp"
          "51413:51413/udp"
        ];
        networks = [ "podman" ];
        labels = {
          "tailscale.service.transmission.https" = "9091";
        };
      };
      volumes = {
        transmission = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/transmission/active";
        };
        downloads = btrfsVolume {
          disk = "data";
          subvol = "downloads/active";
        };
      };
      containers.transmission-main.containerConfig = {
        image = "ghcr.io/linuxserver/transmission:4.1.5@sha256:53e08c2847a9208e8b94c554d92c115b1b4f0c72a74918b980ed8e6b1471ed62";
        pod = pods.transmission.ref;
        mounts = [
          (mountVolume {
            volume = volumes.transmission.ref;
            subpath = "/config";
            destination = "/config";
          })
          (mountVolume {
            volume = volumes.downloads.ref;
            destination = "/downloads";
          })
        ];
        environments = {
          PUID = "0";
          PGID = "0";
        };
      };
    };
}
