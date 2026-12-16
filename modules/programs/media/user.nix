{
  pkgs,
  pkgs-unstable,
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.modules.programs.media.user;
  easyeffectsMovie = pkgs.writeShellApplication {
    name = "easyeffects-movie";
    runtimeInputs = with pkgs; [coreutils socat];
    text = ''
      ${pkgs.easyeffects}/bin/easyeffects &

      preset_socket="''${XDG_RUNTIME_DIR}/EasyEffectsServer"
      for _ in {1..100}; do
        if [ -S "$preset_socket" ] &&
          printf '%s\n' 'load_preset:output:Movie Dialogue Boost' |
          socat -u -T 1 - UNIX-CONNECT:"$preset_socket"; then
          exit 0
        fi
        sleep 0.1
      done

      echo 'EasyEffects opened, but its movie preset could not be loaded.' >&2
      exit 1
    '';
  };
in {
  options.modules.programs.media.user.enable = mkEnableOption "Media utilities and mpv setup";

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      easyeffects
      ffmpeg-full
      imagemagick
      pavucontrol
      playerctl
      pulsemixer
      nvtop
      cava
      libva-utils
      vdpauinfo
      vulkan-tools
      mesa-demos
    ];

    services.playerctld.enable = true;

    # Movie Dialogue Boost by M0Rf30 (MIT):
    # https://github.com/M0Rf30/easyeffects-presets/blob/main/Movie%20Dialogue%20Boost.json
    xdg.dataFile."easyeffects/output/Movie Dialogue Boost.json".source =
      ./presets/movie-dialogue-boost.json;

    # EasyEffects only starts when launched. Load the preset through its local
    # server so the window stays open for the on/off control.
    xdg.desktopEntries."com.github.wwmm.easyeffects" = {
      name = "EasyEffects";
      genericName = "Audio Effects";
      exec = "${easyeffectsMovie}/bin/easyeffects-movie";
      icon = "com.github.wwmm.easyeffects";
      type = "Application";
      categories = ["Audio" "AudioVideo"];
      terminal = false;
    };

    programs.mpv = {
      enable = true;
      defaultProfiles = ["gpu-hq"];
      scripts =
        map (path:
          pkgs.stdenv.mkDerivation {
            pname = "mpv-${builtins.baseNameOf path}";
            version = "1.0";
            src = ./conf;
            installPhase = ''
              mkdir -p $out/share/mpv/scripts
              cp ${builtins.baseNameOf path} $out/share/mpv/scripts/
            '';
            passthru.scriptName = builtins.baseNameOf path;
          }) [./conf/autosave.lua ./conf/notify-send.lua]
        ++ [pkgs.mpvScripts.mpris];
    };
  };
}
