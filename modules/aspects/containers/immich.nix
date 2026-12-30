{ self, ... }:
{
  den.aspects.immich.quadlet =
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
      pods.immich.podConfig = {
        publishPorts = [
          "2283:2283"
        ];
        labels = {
          "tailscale.service.immich.https" = "2283";
        };
      };
      volumes = {
        immich = btrfsVolume {
          disk = "main";
          partition = "root";
          subvol = "containers/immich/active";
        };
        photos = btrfsVolume {
          disk = "data";
          subvol = "photos/active";
        };
      };
      containers = {
        immich-main.containerConfig = {
          image = "ghcr.io/immich-app/immich-server:release@sha256:f77527b0defb6cb2a031913d654664096258383d80888cae77c15661b9593907";
          pod = pods.immich.ref;
          mounts = [
            (mountVolume {
              volume = volumes.immich.ref;
              subpath = "/data";
              destination = "/data";
            })
            (mountVolume {
              volume = volumes.photos.ref;
              destination = "/data/library/admin";
            })
          ];
          environments = {
            DB_HOSTNAME = "localhost";
            REDIS_HOSTNAME = "localhost";
            IMMICH_MACHINE_LEARNING_URL = "http://localhost:3003";
          };
          devices = [ "/dev/dri" ];
        };
        immich-machine-learning.containerConfig = {
          image = "ghcr.io/immich-app/immich-machine-learning:release@sha256:0d8d2f2fcb6da353f4b1ed033300f96748b4a22153bea0d7c47f95053637ccc5";
          pod = pods.immich.ref;
          mounts = [
            (mountVolume {
              volume = volumes.immich.ref;
              subpath = "/model-cache";
              destination = "/cache";
            })
          ];
        };
        immich-redis.containerConfig = {
          image = "docker.io/valkey/valkey:9.2.2@sha256:4f4df4329a2987d49cc51196136f523cbba2f8bd331cca23a7d85ca058e2d28d";
          pod = pods.immich.ref;
        };
        immich-database.containerConfig = {
          image = "ghcr.io/immich-app/postgres:14-vectorchord0.4.3-pgvectors0.2.0@sha256:bcf63357191b76a916ae5eb93464d65c07511da41e3bf7a8416db519b40b1c23";
          pod = pods.immich.ref;
          mounts = [
            (mountVolume {
              volume = volumes.immich.ref;
              subpath = "/db";
              destination = "/var/lib/postgresql/data";
            })
          ];
          environments = {
            POSTGRES_DB = "immich";
            POSTGRES_USER = "postgres";
            POSTGRES_PASSWORD = "postgres";
            POSTGRES_INITDB_ARGS = "--data-checksums";
          };
          shmSize = "128mb";
        };
      };
    };
}
