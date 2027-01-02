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
        image = "ghcr.io/linuxserver/radarr:7.1.2@sha256:19c62708aa10459ab1a71261e0b3d4827f619a08a6b0d9b10deea854b587f25a";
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
