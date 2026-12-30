{
  den.aspects.nginx = {
    oci-container = {
      nginx = {
        image = "docker.io/library/nginx:latest@sha256:d7651a0bea498cc758e97b83fd83bfd43971169f4a5ef8009ccda1cec48813e7";
        ports = [ "8080:80" ];
        labels = {
          "tailscale.service.nginx.https" = "8080";
        };
      };
    };
    quadlet =
      { pods, ... }:
      {
        pods.nginx.podConfig = {
          publishPorts = [ "8080:80" ];
          labels = {
            "tailscale.service.nginx.https" = "8080";
          };
        };
        containers.nginx-main.containerConfig = {
          image = "docker.io/library/nginx:latest@sha256:d7651a0bea498cc758e97b83fd83bfd43971169f4a5ef8009ccda1cec48813e7";
          pod = pods.nginx.ref;
        };
      };
  };
}
