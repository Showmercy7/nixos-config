{
  lib,
  ...
}:
{
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
      efi.canTouchEfiVariables = true;
    };

    initrd.availableKernelModules = [
      "sd_mod"
      "sr_mod"
      "usb_storage"
      "xhci_pci"
    ];

    kernelModules = [ ];

    # 清空 /tmp，与 nixbook 的 tmpfs 思路保持一致（这里是 ext4 根，只能是 cleanOnBoot）
    tmp.cleanOnBoot = true;
  };

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/87c0f1f7-3648-4c37-9874-4591dcc58ba9";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/1070-C238";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  virtualisation.hypervGuest.enable = true;
}
