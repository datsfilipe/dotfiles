{
  config,
  lib,
  pkgs,
  myvars,
  ...
}:
with lib; let
  cfg = config.modules.desktop.wallpaper;
  monitorCfg = config.modules.hardware.monitors;
  activeMonitors = monitorCfg.monitors or [];

  getRawWidth = m: builtins.fromJSON (builtins.elemAt (splitString "x" m.resolution) 0);
  getRawHeight = m: builtins.fromJSON (builtins.elemAt (splitString "x" m.resolution) 1);

  isRotated = m: let
    rotation = m.nvidiaSettings.rotation or "normal";
  in
    rotation == "left" || rotation == "right";

  getWidth = m:
    if isRotated m
    then getRawHeight m
    else getRawWidth m;
  getHeight = m:
    if isRotated m
    then getRawWidth m
    else getRawHeight m;

  getMonitorMaxX = m: m.nvidiaSettings.coordinate.x + (getWidth m);
  getMonitorMaxY = m: m.nvidiaSettings.coordinate.y + (getHeight m);

  offsetX =
    if activeMonitors == []
    then 0
    else foldl' (acc: m: min acc m.nvidiaSettings.coordinate.x) (builtins.head (map (m: m.nvidiaSettings.coordinate.x) activeMonitors)) activeMonitors;
  offsetY =
    if activeMonitors == []
    then 0
    else foldl' (acc: m: min acc m.nvidiaSettings.coordinate.y) (builtins.head (map (m: m.nvidiaSettings.coordinate.y) activeMonitors)) activeMonitors;

  totalWidth =
    if activeMonitors == []
    then 1920
    else (foldl' (acc: m: max acc (getMonitorMaxX m)) 0 activeMonitors) - offsetX;
  totalHeight =
    if activeMonitors == []
    then 1080
    else (foldl' (acc: m: max acc (getMonitorMaxY m)) 0 activeMonitors) - offsetY;

  cropLogic =
    concatMapStringsSep "\n" (m: let
      w = toString (getWidth m);
      h = toString (getHeight m);
      x = toString (m.nvidiaSettings.coordinate.x - offsetX);
      y = toString (m.nvidiaSettings.coordinate.y - offsetY);
      name = m.name;
    in ''
      echo "[Wallpaper] Cropping ${name}: ${w}x${h} at ${x},${y}..."
      ${pkgs.imagemagick}/bin/magick "$CACHE_DIR/master.png" \
        -crop "${w}x${h}+${x}+${y}" \
        +repage \
        "$CACHE_DIR/${name}.png"
    '')
    activeMonitors;

  swaybgArgs =
    concatMapStringsSep " " (
      m: "-o ${m.name} -i $CACHE_DIR/${m.name}.png -m fill"
    )
    activeMonitors;

  layoutSignature =
    "canvas=${toString totalWidth}x${toString totalHeight}"
    + concatMapStringsSep "" (m: ";${m.name}=${toString (getWidth m)}x${toString (getHeight m)}+${toString (m.nvidiaSettings.coordinate.x - offsetX)}+${toString (m.nvidiaSettings.coordinate.y - offsetY)}") activeMonitors;

  expectedCrops = concatMapStringsSep " " (m: "${m.name}.png") activeMonitors;

  gdriveMountPoint = "/home/${myvars.username}/gdrive";
  wallpaperPath = toString cfg.file;
  wallpaperUsesGdrive =
    config.modules.services.gdrive.enable
    && hasPrefix "${gdriveMountPoint}/" wallpaperPath;
  gdriveWallpaperPath = removePrefix "${gdriveMountPoint}/" wallpaperPath;
in {
  options.modules.desktop.wallpaper = {
    enable = mkEnableOption "Wallpaper service";
    file = mkOption {
      type = types.path;
      default = "/home/${myvars.username}/gdrive/walls/01.png";
      description = "Master wallpaper path";
    };
  };

  config = mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d /var/cache/dats-wallpaper 0755 ${myvars.username} users - -"
    ];

    systemd.user.services.wallpaper = {
      enable = true;
      description = "Wallpaper Renderer";
      after = ["graphical-session.target"];
      wantedBy = ["graphical-session.target"];

      unitConfig.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=GNOME";

      path = [pkgs.swaybg];
      script = ''
        CACHE_DIR="/home/${myvars.username}/.cache/wallpapers"
        if [ ! -f "$CACHE_DIR/master.png" ]; then
          sleep 5
          exit 1
        fi
        exec ${pkgs.swaybg}/bin/swaybg ${swaybgArgs}
      '';
      serviceConfig = {
        Type = "simple";
        Restart = "on-failure";
        RestartSec = "2s";
      };
    };

    systemd.user.services.wallpaper-updater = {
      enable = true;
      description = "Wallpaper Updater Logic";
      after = ["graphical-session.target"] ++ (optional config.modules.services.gdrive.enable "rclone-gdrive-mount.service");
      wantedBy = ["graphical-session.target"];

      path = with pkgs; [imagemagick coreutils procps diffutils gawk systemd glib rclone networkmanager];

      script = ''
        CACHE_DIR="/home/${myvars.username}/.cache/wallpapers"
        SUM_FILE="$CACHE_DIR/source.md5"
        ZOOM_FILE="$CACHE_DIR/zoom.txt"
        LAYOUT_FILE="$CACHE_DIR/layout.txt"
        mkdir -p "$CACHE_DIR"

        ${
          if wallpaperUsesGdrive
          then ''
            SOURCE_WALLPAPER="$CACHE_DIR/source-wallpaper"
            DOWNLOAD="$CACHE_DIR/source-wallpaper.download"
            nm-online --quiet --timeout=30 || true
            if timeout 30s rclone copyto \
              "gdrive:${gdriveWallpaperPath}" "$DOWNLOAD" \
              --config=${lib.escapeShellArg config.sops.secrets."rclone/config".path}; then
              mv "$DOWNLOAD" "$SOURCE_WALLPAPER"
            else
              rm -f "$DOWNLOAD"
              if [ ! -f "$SOURCE_WALLPAPER" ]; then
                echo "[Updater] Could not fetch source and no cached copy exists."
                exit 0
              fi
              echo "[Updater] Fetch failed; using the cached source."
            fi
          ''
          else ''
            SOURCE_WALLPAPER=${lib.escapeShellArg wallpaperPath}
          ''
        }

        CANVAS_W="${toString totalWidth}"
        CANVAS_H="${toString totalHeight}"
        ZOOM="${toString (myvars.hostsConfig.wallpaper-zoom or 0)}"

        if [ ! -f "$SOURCE_WALLPAPER" ]; then
           echo "[Updater] Source not found. Assuming offline."
           exit 0
        fi

        CURRENT_SUM=$(md5sum "$SOURCE_WALLPAPER" | awk '{print $1}')
        SAVED_SUM=$(cat "$SUM_FILE" 2>/dev/null || echo "")
        SAVED_ZOOM=$(cat "$ZOOM_FILE" 2>/dev/null || echo "")
        LAYOUT=${lib.escapeShellArg layoutSignature}
        SAVED_LAYOUT=$(cat "$LAYOUT_FILE" 2>/dev/null || echo "")

        CHANGES_DETECTED=0
        if [ "$CURRENT_SUM" != "$SAVED_SUM" ] || [ "$ZOOM" != "$SAVED_ZOOM" ] || [ ! -f "$CACHE_DIR/master.png" ]; then
           CHANGES_DETECTED=1
        fi

        if [ "$LAYOUT" != "$SAVED_LAYOUT" ]; then
           echo "[Updater] Monitor layout changed."
           CHANGES_DETECTED=1
        fi

        for crop in ${expectedCrops}; do
           if [ ! -f "$CACHE_DIR/$crop" ]; then
              echo "[Updater] Missing crop $crop."
              CHANGES_DETECTED=1
           fi
        done

        if [ "$CHANGES_DETECTED" -eq 1 ]; then
           echo "[Updater] Change detected. Processing..."
           RESIZE_W=$(awk -v w="$CANVAS_W" -v z="$ZOOM" 'BEGIN { printf "%.0f", w * (1 + z) }')
           RESIZE_H=$(awk -v h="$CANVAS_H" -v z="$ZOOM" 'BEGIN { printf "%.0f", h * (1 + z) }')

           ${pkgs.imagemagick}/bin/magick "$SOURCE_WALLPAPER" \
             -resize "''${RESIZE_W}x''${RESIZE_H}^" \
             -gravity center \
             -extent "$CANVAS_W"x"$CANVAS_H" \
             "$CACHE_DIR/master.png"

           ${cropLogic}

           echo "$CURRENT_SUM" > "$SUM_FILE"
           echo "$ZOOM" > "$ZOOM_FILE"
           echo "$LAYOUT" > "$LAYOUT_FILE"
        else
           echo "[Updater] No changes detected."
        fi

        GREETER_WALLPAPER="/var/cache/dats-wallpaper/master.png"
        if [ "$CHANGES_DETECTED" -eq 1 ] || [ ! -f "$GREETER_WALLPAPER" ]; then
            cp "$CACHE_DIR/master.png" "$GREETER_WALLPAPER.tmp"
            chmod 0644 "$GREETER_WALLPAPER.tmp"
            mv "$GREETER_WALLPAPER.tmp" "$GREETER_WALLPAPER"
        fi

        if [[ "$XDG_CURRENT_DESKTOP" == *"GNOME"* ]]; then
            echo "[Updater] Detected GNOME environment."
            gsettings set org.gnome.desktop.background picture-uri "file://$CACHE_DIR/master.png"
            gsettings set org.gnome.desktop.background picture-uri-dark "file://$CACHE_DIR/master.png"

            systemctl --user stop wallpaper.service || true

        else
            echo "[Updater] Detected Sway/Niri/Other."

            if [ "$CHANGES_DETECTED" -eq 1 ]; then
                systemctl --user try-restart --no-block wallpaper.service
            fi
        fi
      '';

      serviceConfig = {
        Type = "oneshot";
      };
    };
  };
}
