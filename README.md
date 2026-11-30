# Lmlm-agents.nix

A Nix flake for exposing AI coding-agent command-line tools from Nixpkgs and
integrating them into NixOS.

## Current scope

This initial implementation exposes these Nixpkgs package attributes when
they exist in the selected nixpkgs revision:

- `claude-code`
- `opencode`
- `gemini-cli`
- `qwen-code`
- `codex`

Package availability depends on the pinned nixpkgs revision and target system.
This flake does not fabricate derivations for projects whose upstream source,
release process, integrity hashes, and licensing have not been verified.

These originally requested names are not mapped to installable derivations yet:

- `codexlmlm`
- `roda-ai`
- `neuromindai`
- `brainai`
- `gemma4`
- `pro-pilot-ai`

To package them, provide verified upstream source repositories, pinned
versions, integrity hashes, build instructions, and license information.

## Add as a flake input

```nix
{
  inputs.lmlm-agents.url = "github:auraecosystem/Lmlm-agents.nix";

  outputs = { self, nixpkgs, lmlm-agents, ... }: {
    nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        lmlm-agents.nixosModules.default
        ./configuration.nix
      ];
    };
  };
}
```

Enable the module in `configuration.nix`:

```nix
{
  services.lmlm-agents = {
    enable = true;
    # Optional; defaults to supported package attributes available in pkgs.
    agents = [ "claude-code" "opencode" "gemini-cli" "qwen-code" "codex" ];
  };
}
```

If a requested package is missing from the selected nixpkgs revision or
platform, NixOS evaluation fails with an assertion instead of silently
omitting it.

## Inspect exported packages

```sh
nix flake show github:auraecosystem/Lmlm-agents.nix
```

The exported package attributes are determined by the nixpkgs revision
selected in `flake.lock` (or by the consumer's flake lock).

## Development checks

With Nix installed and flakes enabled:

```sh
nix flake check
nix fmt
nix flake show
```

GitHub Actions runs formatting and flake evaluation on pushes and pull
requests.

## Security and reproducibility

- Pin this flake to a revision and commit a `flake.lock` in consuming system
  configurations.
- Review upstream package sources and license terms before installation.
- CLI tools may execute code, access local files, and communicate with
  external services. Review permissions and credentials separately.
- Never put API keys or access tokens in Nix expressions or Git history.

## Contributing

New agent packages must include verified upstream metadata, supported
platforms, licensing, reproducible build inputs, and evaluation or build
checks where practical.
