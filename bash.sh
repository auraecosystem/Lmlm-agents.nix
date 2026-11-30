nix flake show github:auraecosystem/lmlm-agents.nix
nix eval \
  'github:auraecosystem/lmlm-agents.nix#packages.x86_64-linux.codexlmlm'
  nix flake lock
nix flake check
sudo nixos-rebuild build --flake .#web4
sudo nixos-rebuild switch --flake .#web4
