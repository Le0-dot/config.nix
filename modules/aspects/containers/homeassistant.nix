{ self, ... }:
{
  den.aspects.homeassistant.quadlet =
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
      pods.homeassistant.podConfig = {
        publishPorts = [
          "8123:8123"
        ];
        labels = {
          "tailscale.service.homeassistant.https" = "8123";
        };
      };
      volumes = {
        homeassistant = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/homeassistant/active";
        };
      };
      containers.homeassistant-main.containerConfig = {
        image = "ghcr.io/home-assistant/home-assistant:stable@sha256:c3df3045f5b54ba0d889fe0f584284fb0c0feb249e2cfd93c1908e831d6cbfea";
        pod = pods.homeassistant.ref;
        mounts = [
          (mountVolume {
            volume = volumes.homeassistant.ref;
            subpath = "/config";
            destination = "/config";
          })
        ];
      };
    };
}
