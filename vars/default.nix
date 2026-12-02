let
  username = "dtsf";
  userfullname = "Filipe Lima";
  localbin = "$HOME/.local/bin";
  gobin = "$HOME/go/bin";
  rustbin = "$HOME/.cargo/bin";
in {
  username = username;
  dotfiles = "/home/${username}/.dotfiles";
  userfullname = userfullname;
  useremail = "datsfilipe.foss@proton.me";
  path = "PATH=\"$PATH:${localbin}:${gobin}:${rustbin}\"";
  sshAuthorizedKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINaF8YTdblaxjJATw1segJGHw69ooLnVY25Vz8hAo9kk datsfilipe.foss@proton.me"
  ];

  blockedHosts = [
    "instagram.com"
    "www.instagram.com"
  ];

  cache = {
    cachix = "datsfilipe-dotfiles";
    publicKeys = [
      "datsfilipe-dotfiles.cachix.org-1:lMJDrZFhAuqQrZXHPxJ/XceIptpJVnr3XNBVKDQHCOE="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    ];
  };

  ollama = {
    modelsDir = "/home/${username}/.ollama/models";
    models = ["qwen3.8-flash-next:125b-a6b-q4_K_M"];
  };

  hostsConfig = {
    theme = "carbon";
    terminal = "alacritty";
    browser = "brave";
    wallpaper = "/home/dtsf/gdrive/walls/70.png";
    wallpaper-zoom = 0;

    monitors = {
      pc = [
        {
          name = "HDMI-A-1";
          focus = true;
          resolution = "3840x2160";
          refreshRate = "120.000";
          scale = "2";
          nvidiaSettings = {
            coordinate = {
              x = 0;
              y = 420;
            };
            forceFullCompositionPipeline = true;
            rotation = "normal";
          };
        }
      ];

      laptop = [
        {
          name = "eDP-1";
          resolution = "1920x1080";
          refreshRate = "59.997";
          scale = "1.5";
          nvidiaSettings = {
            coordinate = {
              x = 0;
              y = 0;
            };
            forceFullCompositionPipeline = true;
            rotation = "normal";
          };
        }
      ];
    };
  };
}
