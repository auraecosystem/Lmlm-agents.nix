{ config, lib, pkgs, ... }:

let
  cfg = config.services.lmlm-agents;

  supportedAttributes = [
    "claude-code"
    "opencode"
    "gemini-cli"
    "qwen-code"
    "codex"
  ];

  availableAttributes = builtins.filter
    (name: builtins.hasAttr name pkgs)
    supportedAttributes;

  unknownAgents = builtins.filter
    (name: !(builtins.elem name supportedAttributes))
    cfg.agents;
in
{
  options.services.lmlm-agents = {
    enable = lib.mkEnableOption "the Lmlm AI coding-agent package set";

    agents = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = availableAttributes;
      example = [ "claude-code" "opencode" ];
      description = ''
        Nixpkgs package attribute names to install. Only package names
        supported by this module are accepted. Availability still depends
        on the selected nixpkgs revision and host platform.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = unknownAgents == [ ];
        message = "services.lmlm-agents.agents contains unsupported names: "
          + lib.concatStringsSep ", " unknownAgents;
      }
      {
        assertion = builtins.all
          (name: builtins.hasAttr name pkgs)
          cfg.agents;
        message = "One or more requested Lmlm agents are not available in this nixpkgs package set.";
      }
    ];

    environment.systemPackages = map
      (name: builtins.getAttr name pkgs)
      cfg.agents;
  };
}
