{ pkgs, ... }:
{
  # curl / wget / unzip 已在 nixos/configuration.nix 的 systemPackages 里，这里不再重复。
  # htop 由 btop 取代（同类只留一个）。
  home.packages = with pkgs; [
    btop
    fastfetch
    gh
    just
    tree
    p7zip
    xclip
    mark-shot
    dconf2nix
    dconf-editor
    # GNOME 外观
    gnome-tweaks
    papirus-icon-theme
    phinger-cursors
    # nixbook 的个人应用清单（按需打开，很多是 unfree / 体积大）
    # discord
    # inkscape
    # obsidian
    # kdePackages.okular
    # qbittorrent
    # qq
    # slack
    # snipaste
    # spotify
    # strawberry
    # telegram-desktop
    # vlc
    # via
    # wechat-uos
    # zoom-us
    # zotero
    # wineWow64Packages.waylandFull
  ];
}
