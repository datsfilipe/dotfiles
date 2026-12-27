{
  lib,
  mylib,
  pkgs,
  myvars,
  ...
}: {
  imports = (mylib.file.scanPaths ../../../modules "user.nix") ++ [./packages.nix ./wallpaper.nix];

  modules.hardware.machine.hostname = "dtsf-mac";

  modules.core.shell.fish.user.enable = true;
  modules.core.user.home.enable = true;

  modules.desktop.conf = {
    enableZellijIntegration = true;
    enableBottomIntegration = true;
  };

  modules.desktop.nupkgs.enable = true;
  modules.programs.tools.user.enable = true;
  modules.programs.devtools.user.enable = false;
  modules.programs.bottom.user.enable = true;

  modules.programs.git.enable = true;
  modules.programs.terminal.default = myvars.hostsConfig.terminal;
  modules.programs.terminal.alacritty.enableDecorations = true;
  programs.alacritty.settings.terminal.shell.program = lib.mkForce (lib.getExe pkgs.fish);

  programs.alacritty.settings.keyboard.bindings = lib.mkAfter (
    lib.mapAttrsToList (key: chars: {
      inherit key chars;
      mods = "Command";
      mode = "~Vi|~Search";
    }) (builtins.fromJSON ''
      {
        "A": "\u0001",
        "B": "\u0002",
        "D": "\u0004",
        "E": "\u0005",
        "F": "\u0006",
        "G": "\u0007",
        "H": "\u0008",
        "I": "\u0009",
        "J": "\u000a",
        "K": "\u000b",
        "L": "\u000c",
        "M": "\u000d",
        "N": "\u000e",
        "O": "\u000f",
        "P": "\u0010",
        "R": "\u0012",
        "S": "\u0013",
        "T": "\u0014",
        "U": "\u0015",
        "W": "\u0017",
        "X": "\u0018",
        "Y": "\u0019",
        "Z": "\u001a"
      }
    '')
  );

  modules.editors.neovim.user.enable = true;

  home.sessionVariables = {
    EDITOR = "nvim";
    MANPAGER = "nvim +Man!";
  };

  modules.desktop.colorscheme = {
    enable = true;
    enableNeovimIntegration = true;
    enableFishIntegration = true;
    enableAlacrittyIntegration = true;
    enableFzfIntegration = true;
    enableZellijIntegration = true;
  };

  modules.themes.${myvars.hostsConfig.theme}.enable = true;
}
