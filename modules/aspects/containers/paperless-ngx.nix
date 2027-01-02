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
          image = "ghcr.io/paperless-ngx/paperless-ngx:3.6.3@sha256:51992fd0d2b070a52c55b389025ee13d80991f05828f3c07b360e15d6a58b517";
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
          image = "docker.io/redis:8.12.2@sha256:1a83f8503a70bf0197c8a1dbf96a12ade5954714e9170955cc6e9159431b7a71";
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
