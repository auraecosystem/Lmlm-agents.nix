{ config, pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  agentPackages = inputs.lmlm-agents.packages.${system};
in
{
  environment.systemPackages =
    (with pkgs; [
      git
      curl
    ])
    ++ (with agentPackages; [
      claude-code
      opencode
      gemini-cli
      qwen-code
    ]);
}
