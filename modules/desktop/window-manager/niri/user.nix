{
  pkgs,
  mypkgs,
  config,
  lib,
  ...
}:
with lib; let
  cfg = config.modules.desktop.wm.niri.user;
  generateConfig = rootConfig: builtins.concatStringsSep "\n" rootConfig.modules.desktop.wm.niri.user.rawConfigValues;
  hostMonitors = config.modules.hardware.monitors.monitors or [];
  focusedMonitors = builtins.filter (m: m.focus or false) hostMonitors;
  touchOutput =
    if focusedMonitors != []
    then (builtins.head focusedMonitors).name
    else if hostMonitors != []
    then (builtins.head hostMonitors).name
    else "eDP-1";
in {
  options.modules.desktop.wm.niri.user = {
    enable = mkEnableOption "Niri configuration";

    rawConfigValues = mkOption {
      type = types.listOf types.lines;
      default = [];
      description = "List of raw Niri configuration snippets";
    };
  };

  config = mkIf cfg.enable {
    home.packages =
      (with pkgs; [
        niri
        wl-clipboard
        xwayland-satellite
      ])
      ++ [mypkgs.niri-stack-to-n];

    modules.desktop.wm.niri.user.rawConfigValues = [
      ''spawn-at-startup "sh" "-c" "udiskie --tray --notify"''
      ''spawn-at-startup "sh" "-c" "systemctl --user restart wallpaper.service"''
      ''spawn-at-startup "sh" "-c" "nm-applet"''
      ''spawn-at-startup "niri-stack-to-n"''

      (lib.concatStringsSep "\n" (map (m: ''
          output "${m.name}" {
            mode "${m.resolution}@${toString m.refreshRate}"
            scale ${m.scale or "1.0"}
            ${(
            if (m.focus or false)
            then "focus-at-startup"
            else ""
          )}
            transform "${(
            if m.nvidiaSettings.rotation == "left"
            then "90"
            else if m.nvidiaSettings.rotation == "right"
            then "270"
            else "normal"
          )}"
            position x=${toString m.nvidiaSettings.coordinate.x} y=${toString m.nvidiaSettings.coordinate.y}
          }
        '')
        hostMonitors))

      (builtins.replaceStrings ["@TOUCH_OUTPUT@"] [touchOutput] (lib.fileContents ./conf/niri.kdl))
    ];

    xdg.configFile."niri/config.kdl".text = generateConfig config;

    systemd.user.services.quickshell = {
      Unit = {
        Description = "Quickshell desktop shell";
        PartOf = ["graphical-session.target"];
        After = ["graphical-session.target"];
      };

      Service = {
        ExecStart = "${mypkgs.quickshell}/bin/wmain";
        Restart = "on-failure";
        RestartSec = 2;
      };

      Install.WantedBy = ["graphical-session.target"];
    };

    systemd.user.services.polkit-gnome-authentication-agent-1 = {
      Unit = {
        Description = "Polkit authentication agent";
        PartOf = ["graphical-session.target"];
        After = ["graphical-session.target"];
      };

      Service = {
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
      };

      Install.WantedBy = ["graphical-session.target"];
    };
  };
}
