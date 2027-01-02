{ self, ... }:
{
  den.aspects.prowlarr.quadlet =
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
      pods.prowlarr.podConfig = {
        publishPorts = [
          "9696:9696"
        ];
        networks = [ "podman" ];
        labels = {
          "tailscale.service.prowlarr.https" = "9696";
        };
      };
      volumes = {
        prowlarr = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/prowlarr/active";
        };
      };
      containers.prowlarr-main.containerConfig = {
        image = "ghcr.io/linuxserver/prowlarr:3.2.1@sha256:1e7ebf860496bf38d1fd2886a8589ec13b833f56f41e5a02f2ced826292673ae";
        pod = pods.prowlarr.ref;
        mounts = [
          (mountVolume {
            volume = volumes.prowlarr.ref;
            subpath = "/config";
            destination = "/config";
          })
        ];
        environments = {
          PUID = "0";
          PGID = "0";
        };
      };
    };
}
