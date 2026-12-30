{
  den,
  lib,
  inputs,
  self,
  ...
}:
{
  den.classes.quadlet.description = "Quadlet resources of a container forwarding to the host's virtualisation.quadlet";

  den.policies.quadlet-to-host =
    { container, host, ... }:
    lib.optional (host.quadlet.enable && container.class == "quadlet") (
      den.lib.policy.route {
        fromClass = "quadlet";
        intoClass = host.class;
        receiver = host;
        path = [
          "virtualisation"
          "quadlet"
        ];
        adaptArgs =
          args:
          args
          // {
            osConfig = args.config;
          }
          // lib.genAttrs [
            "builds"
            "containers"
            "images"
            "kubes"
            "networks"
            "pods"
            "volumes"
          ] (name: args.config.virtualisation.quadlet.${name});
      }
    );

  den.schema.container.includes = [ den.policies.quadlet-to-host ];

  den.policies.quadlet-module =
    { host, ... }:
    lib.throwIf (host.quadlet.enable && host.class != "nixos")
      "${host.name}: quadlet is only supported on nixos hosts, but its class is ${host.class}"
      (
        lib.optional host.quadlet.enable (
          den.lib.policy.provide {
            class = host.class;
            module = {
              key = "den:quadlet-host-module";
              imports = [ host.quadlet.module ];
            };
          }
        )
      );

  den.policies.assert-quadlet-image-digests =
    { host, ... }:
    lib.optional host.quadlet.enable (
      den.lib.policy.include {
        checks =
          { pkgs, ... }:
          let
            containers = self.nixosConfigurations.${host.name}.config.virtualisation.quadlet.containers;
            isPinned = image: builtins.match ".+:[^@/]+@sha256:[a-f0-9]{64}" image != null;
            unpinned = lib.filterAttrs (_: container: !isPinned container.containerConfig.image) containers;
          in
          {
            "assert-${host.name}-quadlet-image-digests" =
              lib.throwIf (unpinned != { })
                "${host.name}: quadlet container images must be pinned as name:tag@sha256:<digest>, unpinned: ${
                  lib.concatStringsSep ", " (
                    lib.mapAttrsToList (name: container: "${name} (${container.containerConfig.image})") unpinned
                  )
                }"
                (pkgs.runCommand "assert-${host.name}-quadlet-image-digests" { } "touch $out");
          };
      }
    );

  den.schema.host = { host, ... }: {
    options.quadlet = {
      enable = lib.mkOption {
        description = "Whether to enable quadlet on this host. Only NixOS hosts are supported.";
        type = lib.types.bool;
        defaultText = lib.literalExpression ''any container of the host has class "quadlet"'';
        default = lib.any (container: container.class == "quadlet") (lib.attrValues host.containers);
      };
      module = lib.mkOption {
        description = "quadlet-nix module to import on this host.";
        type = lib.types.deferredModule;
        defaultText = lib.literalExpression "inputs.quadlet-nix.nixosModules.quadlet";
        default = inputs.quadlet-nix.nixosModules.quadlet;
      };
    };
    config.includes = [
      den.policies.quadlet-module
      den.policies.assert-quadlet-image-digests
    ];
  };
}
