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
        image = "docker.io/gotson/komga:1.23.6@sha256:09129eae6eff50337f039bd6e99d995126cb03226950c80e9864cbc05f10a661";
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
