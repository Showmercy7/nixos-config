{
  inputs,
  outputs,
  ...
}:
{
  imports = [
    ./packages.nix
    ./programs
  ];

  nixpkgs = {
    overlays = [ outputs.overlays.additions ];
    config = {
      allowUnfree = true;
    };
  };

  home = {
    username = "nix";
    homeDirectory = "/home/nix";
    sessionPath = [ "$HOME/bin" ];
  };

  xdg.mimeApps.enable = true;

  # Terminal=true 的 .desktop（Vim、btop 等）由 glib 找终端来启动：先找 PATH 里的
  # xdg-terminal-exec，找不到再退回内置候选列表（kgx、gnome-terminal、xterm…）。
  # 剔除 gnome-console 和 xterm 后那个列表全空，点 Vim 会报
  # "Unable to find terminal required for application"，所以这里补上 xdg-terminal-exec
  # 并把 kitty 设为默认终端。
  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "kitty.desktop" ];
  };

  fonts.fontconfig.enable = true;
  # 改配置时平滑重载 systemd user units
  systemd.user.startServices = "sd-switch";

  home.stateVersion = "26.11";
}
