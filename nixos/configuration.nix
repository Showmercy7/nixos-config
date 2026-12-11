{
  inputs,
  outputs,
  theme,
  pkgs,
  ...
}:
{
  imports = [
    ./desktop
    ./hardware.nix
    ./locale.nix
    ./nix.nix
    ./user.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  nixpkgs = {
    overlays = [
      outputs.overlays.additions
      outputs.overlays.modifications
    ];
    config = {
      allowUnfree = true;
    };
  };

  home-manager = {
    backupFileExtension = "bak";
    extraSpecialArgs = {
      inherit inputs outputs theme;
      enabled = import ../home-manager/programs/modules-enables.nix;
    };
    users.nix = import ../home-manager/home.nix;
  };

  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
    firewall.enable = true;
    # 不要设 networking.proxy.*：它会把 http_proxy/https_proxy/all_proxy
    # 写进所有登录会话的环境变量，v2ray 一关就等于全系统断网。
    # nix 下载改用国内镜像（见 nix.nix），v2ray 只在需要时手动开。
  };

  environment = {
    systemPackages = with pkgs; [
      git
      wget
      curl
      unzip
      workbuddy
    ];
    sessionVariables.NIXOS_OZONE_WL = "1";
  };

  services = {
    openssh = {
      enable = true;
      hostKeys = [
        {
          path = "/etc/ssh/ssh_host_ed25519_key";
          type = "ed25519";
        }
        {
          path = "/etc/ssh/ssh_host_rsa_key";
          type = "rsa";
          bits = 4096;
        }
      ];
      settings = {
        # nixbook 这里是 false。保持 true，避免你还没配 authorized_keys 就被锁在门外。
        PasswordAuthentication = true;
        PermitRootLogin = "no";
      };
      # 放行 22 端口：firewall.enable = true 时不开这个，外面连不进来
      openFirewall = true;
    };

    ntp.enable = true;
  };

  security.sudo.execWheelOnly = true;

  programs.nix-ld.enable = true;

  system.stateVersion = "26.11";
}
