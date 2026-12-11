# --- kitty ---
# GPU 加速终端。配色与字体全部由 nixos/theme.nix 生成、写进 kitty.conf，
# 不 include ~/.config/kitty/current-theme.conf（那份是 gruvbox 时代的残留，
# 和 Koru Fern 调色板不是一套）。改 theme.nix 就能重刷终端外观。
#
# 鼠标保持 kitty 默认：左键选择、右键扩展选择、Ctrl+Shift+C/V 复制粘贴。
# Linux 版 kitty 没有右键上下文菜单（menu_map 只对 macOS 全局菜单栏生效），
# 想要"右键弹 Copy/Paste 小框"只能用 GNOME 系终端。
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

      # 标签栏
      active_tab_background = theme.accent;
      active_tab_foreground = theme.bg;
      inactive_tab_background = theme.bg-alt;
      inactive_tab_foreground = theme.muted;

      # 中文改由 Sarasa Mono SC 渲染。Maple Mono NF CN 的 CJK 字形虽然宽度正好
      # 是 2 个单元格（1200/600），但左边距有 195（约 16%），字被缩在中间，
      # 中文之间看起来比英文空。Sarasa Mono SC 同为 2:1，左边距只有 96（约 9.6%）。
      # 英文和 Nerd Font 图标仍走 Maple Mono NF CN。
      symbol_map = "U+3000-U+303F,U+3040-U+30FF,U+3400-U+4DBF,U+4E00-U+9FFF,U+F900-U+FAFF,U+FF00-U+FFEF Sarasa Mono SC";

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
  };
}
