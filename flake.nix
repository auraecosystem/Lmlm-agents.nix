{
  description = "A Nix flake exposing available AI coding-agent packages and a NixOS module.";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;

      agentAttributeNames = [
        "claude-code"
        "opencode"
        "gemini-cli"
        "qwen-code"
        "codex"
      ];

      mkAgentPackages = pkgs:
        let
          availableNames = builtins.filter
            (name: builtins.hasAttr name pkgs)
            agentAttributeNames;
        in
          builtins.listToAttrs (map
            (name: {
              inherit name;
              value = builtins.getAttr name pkgs;
            })
            availableNames);
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          agents = mkAgentPackages pkgs;
        in
        agents // {
          default = pkgs.buildEnv {
            name = "lmlm-agents";
            paths = builtins.attrValues agents;
          };
        });

      nixosModules.default = import ./modules/nixos.nix;

      overlays.default = final: prev: {
        lmlm-agents = mkAgentPackages final;
      };

      formatter = forAllSystems (system:
        (import nixpkgs { inherit system; }).nixfmt-rfc-style);
    };
}
