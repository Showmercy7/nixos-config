{ pkgs, ... }:
{
  fonts = {
    enableDefaultPackages = true;
    fontconfig = {
      enable = true;
      defaultFonts = {
        emoji = [ "Noto Color Emoji" ];
        monospace = [
          "JetBrains Mono"
          "Source Han Mono SC"
        ];
        sansSerif = [
          "Inter"
          "Source Han Sans SC"
        ];
        serif = [
          "Source Han Serif SC"
        ];
      };
      hinting = {
        enable = true;
        style = "full";
        autohint = true;
      };
    };
    fontDir.enable = true;
    enableGhostscriptFonts = true;
    packages = with pkgs; [
      eb-garamond
      fira
      fira-mono
      fira-code
      hack-font
      inter
      iosevka
      jetbrains-mono
      liberation_ttf
      maple-mono.NF-CN
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      roboto
      roboto-mono
      roboto-serif
      sarasa-gothic
      source-han-mono
      source-han-sans
      source-han-serif
      wqy_microhei
      wqy_zenhei
      # nixbook 这里还有 nur.repos.rewine.ttf-wps-fonts / ttf-ms-win10。
      # 那两条依赖 nur 输入 + unfree 字体，需要 WPS/Office 排版时再打开：
      # nur.repos.rewine.ttf-wps-fonts
      # nur.repos.rewine.ttf-ms-win10
    ];
  };
}
