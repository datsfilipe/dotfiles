{
  config,
  pkgs,
  lib,
  ...
}:
with lib; let
  cfg = config.modules.services.ollama;
in {
  options.modules.services.ollama = {
    enable = mkEnableOption "Local large language model runtime";

    modelsDir = mkOption {
      type = types.str;
      default = "/var/lib/ollama/models";
      description = ''
        Directory holding model weights. Point this at another disk to move
        them; nothing else needs to change.
      '';
    };

    models = mkOption {
      type = types.listOf types.str;
      default = [];
      example = ["qwen3.8-flash-next:125b-a6b-q4_K_M"];
      description = ''
        Models pulled once the service is up. Names come from
        <https://ollama.com/library>.
      '';
    };

    contextLength = mkOption {
      type = types.int;
      default = 131072;
      description = "Default context window, in tokens.";
    };

    keepAlive = mkOption {
      type = types.str;
      default = "0";
      description = "How long an idle model stays resident before being unloaded.";
    };
  };

  config = mkIf cfg.enable {
    services.ollama = {
      enable = true;
      package = pkgs.ollama-vulkan;
      modelsDir = cfg.modelsDir;
      loadModels = cfg.models;
      syncModels = true;

      environmentVariables = {
        OLLAMA_IGPU_ENABLE = "1";
        OLLAMA_CONTEXT_LENGTH = toString cfg.contextLength;
        OLLAMA_KEEP_ALIVE = cfg.keepAlive;
      };
    };
  };
}
