{ self, ... }:
{
  den.aspects.ntfy.quadlet =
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
      pods.ntfy.podConfig = {
        publishPorts = [ "8090:80" ];
        networks = [ "podman" ];
        labels = {
          "tailscale.service.ntfy.https" = "8090";
        };
      };
      volumes.ntfy = btrfsVolume {
        disk = "main";
        partition = "root";
        subvol = "containers/ntfy/active";
      };
      containers.ntfy-main.containerConfig = {
        image = "docker.io/binwiederhier/ntfy:v2.41.0@sha256:08ef0c00ff7d0d6b2bbd706944fdd3e0da30f317905426ffbc76c3d73d33cb90";
        exec = [ "serve" ];
        pod = pods.ntfy.ref;
        environments = {
          "NTFY_BASE_URL" = "https://ntfy.spitz-more.ts.net";
          "NTFY_CACHE_FILE" = "/var/lib/ntfy/cache.db";
          "NTFY_AUTH_FILE" = "/var/lib/ntfy/auth.db";
          "NTFY_ATTACHMENT_CACHE_DIR" = "/var/lib/ntfy/attachments";
          "NTFY_AUTH_DEFAULT_ACCESS" = "write-only";
          "NTFY_AUTH_USERS" = "le0:$$2a$$10$$64Ml8HSQjNNG80IIAmZSVenz75miMpGvx65V9ENETcbBS6vIDa8iu:admin";
          "NTFY_ENABLE_LOGIN" = "true";
        };
        mounts = [
          (mountVolume {
            volume = volumes.ntfy.ref;
            subpath = "/data";
            destination = "/var/lib/ntfy";
          })
        ];
      };
    };
}
