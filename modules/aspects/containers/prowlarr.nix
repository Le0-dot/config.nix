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
        image = "ghcr.io/linuxserver/prowlarr:2.7.0@sha256:6660787a99b2e58203539583663c973b48979fc00ff2cb78dc0ea17429e1f6ef";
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
