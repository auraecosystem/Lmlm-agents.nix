{
  description = "Web4 AI development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    llm-agents.url =
      "github:auraecosystem/lmlm-agents.nix";
  };

  outputs = { self, nixpkgs, ... }@inputs: {
    nixosConfigurations.web4 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      specialArgs = { inherit inputs; };

      modules = [
        ./configuration.nix
      ];
    };
  };
}
