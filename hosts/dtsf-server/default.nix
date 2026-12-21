{mylib, ...}: {
  imports =
    [
      ./hardware-configuration.nix
      ./boot.nix
      ./services/nginx.nix
      ./services/dashboard.nix
      ./services/apps.nix
      (import ../common/nixos-base.nix {hostName = "dtsf-server";})
    ]
    ++ (mylib.file.scanPaths ../../modules "os.nix");

  modules.editors.neovim.system.enable = true;

  fileSystems."/home/dtsf/storage" = {
    device = "/dev/disk/by-label/dtsf-nvme";
    fsType = "ext4";
    options = ["nofail"];
  };

  networking = {
    networkmanager.unmanaged = ["interface-name:enp2s0" "interface-name:wlp3s0"];
    interfaces.enp2s0.ipv4.addresses = [
      {
        address = "192.168.31.2";
        prefixLength = 24;
      }
    ];
    defaultGateway = {
      address = "192.168.31.1";
      interface = "enp2s0";
    };
    nameservers = ["192.168.31.1"];
  };

  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  system.stateVersion = "26.05";
}
