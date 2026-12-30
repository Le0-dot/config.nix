{
  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.treefmt.withConfig {
        runtimeInputs = [
          pkgs.nixfmt
          pkgs.biome
          pkgs.deadnix
          pkgs.kdePackages.qtdeclarative
        ];
        settings = {
          on-unmatched = "info";
          tree-root-file = "flake.nix";
          formatter = {
            nixfmt = {
              command = "nixfmt";
              includes = [ "*.nix" ];
            };
            deadnix = {
              command = "deadnix";
              options = [
                "--edit"
                "--no-lambda-arg"
                "--no-lambda-pattern-names"
              ];
              includes = [ "*.nix" ];
            };
            biome = {
              command = "biome";
              options = [
                "format"
                "--write"
                "--indent-style=space"
                "--indent-width=2"
              ];
              includes = [ "*.json" ];
            };
            qmlformat = {
              command = "qmlformat";
              options = [ "--inplace" ];
              includes = [ "*.qml" ];
            };
          };
        };
      };
    };
}
