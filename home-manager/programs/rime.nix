{ pkgs, ... }:
let
  rime-ice-pkg = pkgs.callPackage ./rime/rime-ice.nix { };
in
{
  # 雾凇拼音直接铺到 fcitx5 的 rime 用户目录
  xdg.dataFile."fcitx5/rime" = {
    source = "${rime-ice-pkg}/share/rime-data";
    recursive = true;
  };
}
