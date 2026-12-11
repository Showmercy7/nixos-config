{ pkgs, ... }:
{
  imports = [
    ./fonts.nix
  ];

  # 同类软件只留一个：终端 → kitty，监视器 → btop，音频 → GNOME Music。
  # 这里剔掉的是 GNOME 模块默认塞进来的重复项和用不上的应用。
  environment.gnome.excludePackages = with pkgs; [
    # 同类重复
    gnome-console # 终端，留 kitty
    decibels # 音频播放器，留 gnome-music
    gnome-system-monitor # 图形化监视器，留 btop
    # 被动带入且用不上
    gnome-tour # 开箱向导，只跑一次
    gnome-weather
    gnome-maps
    gnome-connections
    gnome-characters
    gnome-clocks
    orca # 屏幕阅读器
    gnome-user-docs
  ];

  services = {
    xserver = {
      enable = true;
      xkb.layout = "us";
      # xterm 是 xserver 默认带的兜底终端，已有 kitty 就不需要了
      excludePackages = [ pkgs.xterm ];
    };

    desktopManager.gnome.enable = true;
    displayManager = {
      defaultSession = "gnome";
      gdm.enable = true;
    };
    gnome = {
      gnome-keyring.enable = true;
      # 这两个是 GNOME 模块默认 mkDefault true 开启的服务，不走 excludePackages，
      # 只能在这里单独关掉，否则 rygel(DLNA) 和文件共享会被一起装进来。
      rygel.enable = false;
      gnome-user-share.enable = false;
    };
    libinput.enable = true;
    gvfs.enable = true;

    # nixbook 这里还开了 pipewire.jack，本机 nixpkgs 已把它标成弃用
    # （会往全局注入 LD_LIBRARY_PATH），需要时用 pw-jack 包装器代替。
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  security = {
    pam.services.gdm = {
      enableGnomeKeyring = true;
    };
    polkit.enable = true;
    rtkit.enable = true;
  };

  console = {
    font = "Lat2-Terminus16";
    keyMap = "us";
  };
}
