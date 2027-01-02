{ self, ... }:
let
  envFile = "/run/containers/environment/tailscale-ip";
in
{
  den.aspects.adguardhome = {
    nixos =
      { pkgs, ... }:
      {
        systemd.services.tailscale-env = {
          description = "Export Tailscale IP to environment file";
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          after = [ "tailscaled.service" ];
          requires = [ "tailscaled.service" ];
          path = [ pkgs.tailscale ];
          preStart = "until tailscale status; do sleep 10; done";
          script = ''
            mkdir -p $(dirname ${envFile})
            echo "TAILSCALE_IP=$(tailscale ip -4)" > ${envFile}
          '';
        };
      };

    quadlet =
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
        pods.adguardhome = {
          unitConfig = {
            After = [ "tailscale-env.service" ];
            Requires = [ "tailscale-env.service" ];
          };
          serviceConfig = {
            EnvironmentFile = envFile;
          };
          podConfig = {
            publishPorts = [
              "3000:3000"
              "\${TAILSCALE_IP}:53:53/udp"
              "\${TAILSCALE_IP}:53:53/tcp"
            ];
            labels = {
              "tailscale.service.adguardhome.https" = "3000";
            };
          };
        };
        volumes.adguardhome = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/adguardhome/active";
        };
        containers.adguardhome-main.containerConfig = {
          image = "docker.io/adguard/adguardhome:v1.0.3@sha256:3b4649c9b1488ba0f4aca57c9a054bf70af1d712d34accd061c7d6fb7e450eb5";
          pod = pods.adguardhome.ref;
          mounts = [
            (mountVolume {
              volume = volumes.adguardhome.ref;
              subpath = "/config";
              destination = "/opt/adguardhome/conf";
            })
            (mountVolume {
              volume = volumes.adguardhome.ref;
              subpath = "/data";
              destination = "/opt/adguardhome/work";
            })
          ];
        };
      };
  };
}
