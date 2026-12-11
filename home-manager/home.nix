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
  fonts.fontconfig.enable = true;
  # 改配置时平滑重载 systemd user units
  systemd.user.startServices = "sd-switch";

  home.stateVersion = "26.11";
}
