# --- kitty ---
# GPU 加速终端。配色与字体全部由 nixos/theme.nix 生成、写进 kitty.conf，
# 不 include ~/.config/kitty/current-theme.conf（那份是 gruvbox 时代的残留，
# 和 Koru Fern 调色板不是一套）。改 theme.nix 就能重刷终端外观。
#
# gnome/default.nix 里的 Dock 收藏项 kitty.desktop 和 Super+B 的
# `kitty --class dashboard -e btop` 都依赖这里把 kitty 装进 profile。
{ theme, ... }:
{
  programs.kitty = {
    enable = true;

    font = {
      name = theme.font;
      size = theme.font-size;
    };

    settings = {
      # 窗口与文本
      background = theme.bg;
      foreground = theme.fg;
      selection_background = theme.accent-bg;
      selection_foreground = theme.fg;
      cursor = theme.cursor;
      cursor_text_color = theme.bg;
      url_color = theme.ansi.blue;

      # 窗口边框，让 Super+B 那种独立窗口也能看出焦点
      active_border_color = theme.accent;
      inactive_border_color = theme.border;
      bell_border_color = theme.accent-yellow;

      # 剪贴板：选中即写入系统剪贴板，复制不需要再按键
      copy_on_select = "clipboard";

      # 标签栏
      active_tab_background = theme.accent;
      active_tab_foreground = theme.bg;
      inactive_tab_background = theme.bg-alt;
      inactive_tab_foreground = theme.muted;

      # ANSI 16 色：color0-7 取 theme.ansi，color8-15 取 theme.ansi-bright
      color0 = theme.ansi.black;
      color1 = theme.ansi.red;
      color2 = theme.ansi.green;
      color3 = theme.ansi.yellow;
      color4 = theme.ansi.blue;
      color5 = theme.ansi.magenta;
      color6 = theme.ansi.cyan;
      color7 = theme.ansi.white;
      color8 = theme.ansi-bright.black;
      color9 = theme.ansi-bright.red;
      color10 = theme.ansi-bright.green;
      color11 = theme.ansi-bright.yellow;
      color12 = theme.ansi-bright.blue;
      color13 = theme.ansi-bright.magenta;
      color14 = theme.ansi-bright.cyan;
      color15 = theme.ansi-bright.white;
    };

    # 鼠标：右键单击粘贴。默认右键是"扩展选择"（press 时触发），
    # 这里先把它清空，否则单击会先动一下选区再粘贴。
    # 右键拖拽因此不再扩展选择，选择统一走左键。
    mouseBindings = {
      "right press" = "ungrabbed";
      "right click" = "ungrabbed paste_from_clipboard";
    };
  };
}
