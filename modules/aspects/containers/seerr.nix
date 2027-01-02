{ self, ... }:
{
  den.aspects.seerr.quadlet =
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
      pods.seerr.podConfig = {
        publishPorts = [ "5055:5055" ];
        networks = [ "podman" ];
        labels = {
          "tailscale.service.seerr.https" = "5055";
        };
      };
      volumes = {
        seerr = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/seerr/active";
        };
      };
      containers.seerr-main.containerConfig = {
        image = "docker.io/seerr/seerr:v3.5.2@sha256:aadee014b40e28cf9aa4928bc9d1183a6eb08f8c44d543cddc9efdcb16549be2";
        pod = pods.seerr.ref;
        mounts = [
          (mountVolume {
            volume = volumes.seerr.ref;
            subpath = "/config";
            destination = "/app/config";
          })
        ];
      };
    };
}
