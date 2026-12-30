{ self, ... }:
{
  den.aspects.komga.quadlet =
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
      pods.komga.podConfig = {
        publishPorts = [
          "25600:25600"
        ];
        labels = {
          "tailscale.service.komga.https" = "25600";
        };
      };
      volumes = {
        komga = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/komga/active";
        };
        comics = btrfsVolume {
          disk = "data";
          subvol = "comics/active";
        };
      };
      containers.komga-main.containerConfig = {
        image = "docker.io/gotson/komga:1.30.3@sha256:3585021bc37f2a6dd4247c7501c918cf5d760f4e20aaded6cbdc02730369e115";
        pod = pods.komga.ref;
        mounts = [
          (mountVolume {
            volume = volumes.komga.ref;
            subpath = "/config";
            destination = "/config";
          })
          (mountVolume {
            volume = volumes.comics.ref;
            destination = "/data";
          })
        ];
      };
    };
}
