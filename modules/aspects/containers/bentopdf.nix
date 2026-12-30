{ ... }:
{
  den.aspects.bentopdf.quadlet =
    { pods, ... }:
    {
      pods.bentopdf.podConfig = {
        publishPorts = [ "8181:8080" ];
        labels = {
          "tailscale.service.bentopdf.https" = "8181";
        };
      };
      containers.bentopdf-main.containerConfig = {
        image = "docker.io/bentopdf/bentopdf-simple:latest@sha256:ed728002dede243e99da3b5f66a88ef4aa842962d5fc1313a75ab841cc9af237";
        pod = pods.bentopdf.ref;
      };
    };
}
