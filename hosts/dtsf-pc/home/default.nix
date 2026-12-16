{
  lib,
  mylib,
  myvars,
  pkgs,
  ...
}: let
  gpuCrashMonitor = pkgs.writeShellApplication {
    name = "gpu-crash-monitor";
    runtimeInputs = with pkgs; [coreutils gnugrep lm_sensors pciutils systemd];
    text = builtins.readFile ./gpu-crash-monitor.sh;
  };
in {
  imports = (mylib.file.scanPaths ../../../modules "user.nix") ++ [./packages.nix];

  modules.hardware.machine.hostname = "dtsf-pc";

  modules.core.shell.fish.user.enable = true;
  modules.core.user.home.enable = true;

  modules.desktop.wm.niri.user.enable = true;

  modules.hardware.monitors = {
    enable = true;
    enableNvidiaSupport = true;
    monitors = myvars.hostsConfig.monitors.pc;
  };

  modules.desktop.conf = {
    enableCavaIntegration = true;
    enableZellijIntegration = true;
    enableBottomIntegration = true;
  };

  modules.desktop.nupkgs.enable = true;
  modules.programs.tools.user.enable = true;
  modules.programs.archbox.user.enable = true;
  modules.programs.virtualization.user.enable = true;
  modules.programs.media.user.enable = true;
  modules.programs.devtools.user.enable = true;
  modules.programs.desktopapps.user.enable = true;
  modules.programs.bottom.user.enable = true;
  modules.programs.browsers.user.enable = true;
  modules.programs.games.user.enable = true;
  modules.programs.anki.user.enable = true;
  modules.programs.krita.user.enable = true;
  modules.desktop.addons.gtk.user.enable = true;
  modules.desktop.addons.xdg.user.enable = true;

  modules.programs.git.enable = true;
  modules.programs.terminal.default = myvars.hostsConfig.terminal;

  home.file.".local/share/Steam/steamapps/common/Counter-Strike Global Offensive/game/csgo/cfg/autoexec.cfg".source =
    ./kscerato.cfg;

  modules.editors.neovim.user.enable = true;

  modules.desktop.colorscheme = {
    enable = true;
    enableNeovimIntegration = true;
    enableGTKIntegration = true;
    enableFishIntegration = true;
    enableCavaIntegration = true;
    enableZellijIntegration = true;
    enableAlacrittyIntegration = true;
    enableFzfIntegration = true;
    enableNiriIntegration = true;
    enableFuzzelIntegration = true;
  };

  modules.themes.${myvars.hostsConfig.theme}.enable = true;

  systemd.user.services.gpu-crash-monitor = {
    Unit.Description = "Record AMD GPU and hardware errors for crash diagnosis";
    Service = {
      ExecStart = "${gpuCrashMonitor}/bin/gpu-crash-monitor";
      Restart = "always";
      RestartSec = 5;
    };
    Install.WantedBy = ["default.target"];
  };

  xdg.configFile."opencode/opencode.json".text = builtins.toJSON {
    "$schema" = "https://opencode.ai/config.json";
    model = "ollama/qwen3.8-flash-next:125b-a6b-q4_K_M";
    provider.ollama = {
      name = "Local Ollama";
      npm = "@ai-sdk/openai-compatible";
      options.baseURL = "http://127.0.0.1:11434/v1";
      models."qwen3.8-flash-next:125b-a6b-q4_K_M" = {
        name = "Qwen3.8 Flash Next";
        modalities.input = ["text" "image"];
        modalities.output = ["text"];
        limit = {
          context = 131072;
          output = 32768;
        };
      };
    };
  };

  xdg.configFile."opencode/cli.json".text = builtins.toJSON {
    "$schema" = "https://opencode.ai/v2/cli.json";
    theme = {
      name = "system";
      mode = "system";
    };
  };
}
