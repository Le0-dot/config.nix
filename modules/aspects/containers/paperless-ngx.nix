{ self, ... }:
{
  den.aspects.paperless-ngx.quadlet =
    {
      osConfig,
      pods,
      volumes,
      ...
    }:
    let
      tailnet = "spitz-mora.ts.net";
      btrfsVolume = self.lib.btrfsVolume osConfig.disko;
      mountVolume = self.lib.mountVolume;
    in
    {
      pods.paperless-ngx.podConfig = {
        publishPorts = [ "8010:8000" ];
        labels = {
          "tailscale.service.paperless-ngx.https" = "8010";
        };
      };
      volumes.paperless-ngx = btrfsVolume {
        disk = "main";
        partition = "root";
        subvol = "containers/paperless-ngx/active";
      };
      containers = {
        paperless-ngx-main.containerConfig = {
          image = "ghcr.io/paperless-ngx/paperless-ngx:2.20.15@sha256:6c86cad803970ea782683a8e80e7403444c5bf3cf70de63b4d3c8e87500db92f";
          pod = pods.paperless-ngx.ref;
          mounts = [
            (mountVolume {
              volume = volumes.paperless-ngx.ref;
              subpath = "/data";
              destination = "/usr/src/paperless/data";
            })
            (mountVolume {
              volume = volumes.paperless-ngx.ref;
              subpath = "/media";
              destination = "/usr/src/paperless/media";
            })
          ];
          environments = {
            PAPERLESS_REDIS = "redis://localhost:6379";
            PAPERLESS_URL = "https://paperless-ngx.${tailnet}";
          };
        };
        paperless-ngx-redis.containerConfig = {
          image = "docker.io/redis:8.4.0@sha256:c22af04bb576503bf16b3e34a1fd2fd82de0f765afd866d2e380145e0af30d78";
          pod = pods.paperless-ngx.ref;
          mounts = [
            (mountVolume {
              volume = volumes.paperless-ngx.ref;
              subpath = "/redis";
              destination = "/data";
            })
          ];
        };
      };
    };
}
