{
  pkgs,
  lib,
  ...
}: {
  environment.systemPackages = with pkgs; [
    efibootmgr
    sbctl
    sbsigntool
    cachyosKernels.cachyos-eac-signing-key
  ];

  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
  security.lsm = lib.mkForce [];

  boot.initrd.kernelModules = ["amdgpu"];

  boot.kernelParams = [
    "amdgpu.dcfeaturemask=0x402"
    "ttm.pages_limit=30720000"
    "amdgpu.gttsize=120000"
  ];

  boot.blacklistedKernelModules = ["hid_magicmouse" "hid_apple"];

  boot.loader = {
    grub.enable = false;
    systemd-boot.enable = true;

    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
  };

  time.hardwareClockInLocalTime = true;
}
