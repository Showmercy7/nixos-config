{ pkgs, theme, ... }:
{
  dconf.enable = true;

  dconf.settings = {
    "org/gnome/shell" = {
      enabled-extensions = [
        "AlphabeticalAppGrid@stuarthayhurst"
        "appindicatorsupport@rgcjonas.gmail.com"
        "caffeine@patapon.info"
        "dash-to-panel@jderose9.github.com"
        "status-area-horizontal-spacing@mathematical.coffee.gmail.com"
        "tray-drawer@igorcardosoy"
        "just-perfection-desktop@just-perfection"
        "kimpanel@kde.org"
        "launch-new-instance@gnome-shell-extensions.gcampax.github.com"
        "mark-shot-pin@jswysnemc"
        "tilingshell@ferrarodomenico.com"
      ];
      favorite-apps = [
        "org.gnome.Nautilus.desktop"
        "firefox.desktop"
        "kitty.desktop"
        "workbuddy.desktop"
      ];
    };

    # v2ray 客户端退出时会把 GNOME 系统代理留在 manual 127.0.0.1:10808，
    # 不开代理就变成全系统断网。这里强制回直连，需要翻墙时再手动开。
    "org/gnome/system/proxy" = {
      mode = "none";
    };

    "org/gnome/desktop/background" = {
      color-shading-type = "solid";
      picture-options = "zoom";
      picture-uri = "file://" + ./wallpapers/sun.png;
      picture-uri-dark = "file://" + ./wallpapers/comet.png;
    };

    "org/gnome/desktop/interface" = {
      cursor-theme = "phinger-cursors-light";
      cursor-size = 32;
      enable-animations = true;
      enable-hot-corners = false;
      gtk-enable-primary-paste = false;
      show-battery-percentage = true;
      # 界面字体统一到全局主题字体（Koru 风格）
      font-name = "${theme.font} ${toString theme.font-size-ui}";
      monospace-font-name = "${theme.font} ${toString theme.font-size-ui}";
      document-font-name = "${theme.font} ${toString theme.font-size-ui}";
      color-scheme = "prefer-dark";
    };

    "org/gnome/desktop/wm/preferences" = {
      titlebar-font = "${theme.font} Bold ${toString theme.font-size-ui}";
    };

    "org/gnome/desktop/lockdown" = {
      disable-lock-screen = false;
    };

    "org/gnome/desktop/search-providers" = {
      enabled = [ "org.gnome.Weather.desktop" ];
      disabled = [ "org.gnome.Contacts.desktop" ];
    };

    "org/gnome/shell/extensions/caffeine" = {
      enable-fullscreen = false;
      indicator-position-max = 2;
      show-indicator = "only-active";
    };

    # ---- 托盘紧凑化：借鉴 NextKDE 的 18px 统一图标 + 6px 间距 ----
    # 状态区间距收紧到 6px（对应 NextKDE SysTray 的 spacing: 6）。
    "org/gnome/shell/extensions/status-area-horizontal-spacing" = {
      hpadding = 6;
    };

    # 第三方托盘图标统一 18px + 紧凑模式，跟系统状态图标尺寸一致。
    "org/gnome/shell/extensions/appindicator" = {
      icon-size = 18;
      compact-mode-enabled = true;
    };

    # tray-drawer（托盘抽屉）无 dconf 键：它是纯行为扩展，图标的收纳状态
    # 存在用户文件里（~/.config/tray-drawer），由中键点击/拖动图标决定，
    # 不在这里配置。面板右侧会出现一个 ▼ 按钮，点开是收起的图标。

    # ---- 底部任务栏：Dash to Panel（KDE Plasma 那种类 Windows 的任务栏）----
    # 它把 GNOME 顶栏整体搬到底部：贴底满宽、方形图标、运行中的程序带下划线、
    # 左下"显示应用程序"、右侧托盘时钟。顶栏搬走后顶部自然就没有 bar 了，
    # 所以 hidetopbar / user-theme / blur-my-shell 全部移除，不再需要。
    "org/gnome/shell/extensions/dash-to-panel" = {
      panel-position = "BOTTOM";   # 贴底（KDE 默认位置）
      panel-size = 40;             # KDE Plasma 默认面板高度 40px
      show-favorites = true;       # 收藏应用常驻
      show-running-apps = true;    # 运行中的应用也显示
      group-apps = true;           # 同一应用多个窗口合并成一个图标（Windows/KDE 风格）
      dot-position = "BOTTOM";     # 运行指示器在图标下方
      dot-style-focused = "METRO"; # 下划线式指示器，不是圆点
      dot-style-unfocused = "METRO";
      show-activities-button = true;  # 左下角"显示应用程序"按钮
      intellihide = false;         # 常驻不自动隐藏
      appicon-style = "NORMAL";    # 方形图标，不是圆形
      appicon-padding = 4;
      appicon-margin = 8;
      animate-appicon-hover = false;
      tray-padding = 2;            # 托盘项间距收紧（默认 -1 偏松）
      status-icon-padding = 2;     # 系统状态图标间距收紧
    };

    # just-perfection 不碰任务栏高度/元素（交给 dash-to-panel 管），
    # 只保留系统菜单等与任务栏无关的精简项。0 表示"不干预系统默认"。
    "org/gnome/shell/extensions/just-perfection" = {
      panel-size = 0;
      panel-icon-size = 0;
      panel-button-padding-size = 0;
      panel-indicator-padding-size = 0;
      activities-button = false;
      accessibility-menu = false;
      keyboard-layout = false;
      panel-notification-icon = false;
      window-picker-icon = false;
      world-clock = false;
      weather = false;
    };

    # ---- 平铺：Tiling Shell，参数照 koru 的 niri layout ----
    # koru: gaps=8、border width=2、焦点色 accent-yellow（嫩黄）、方角。
    # Tiling Shell 只有一种边框色（不分焦点/非焦点），所以取焦点色。
    "org/gnome/shell/extensions/tilingshell" = {
      enable-tiling-system = true;
      enable-snap-assist = true;
      inner-gaps = 8;
      outer-gaps = 8;
      # 不画窗口边框：GNOME 应用是 CSD 圆角，这圈边框会跟着变圆，
      # 跟 koru 那种 compositor 画的直角 2px 边框不是一回事，观感很别扭。
      enable-window-border = false;
      # 顶栏平时不显示，指示器自然也不需要
      show-indicator = false;
    };

    # ---- 按需状态面板（koru 的 btop-on-demand）----
    # 平时桌面什么都没有，Super+B 弹出 btop，看完关掉。
    # 不用 Super+D：GNOME 47+ 把它当成"显示桌面"，会跟自定义绑定抢。
    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/dashboard/"
      ];
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/dashboard" = {
      name = "Dashboard (btop)";
      command = "kitty --class dashboard -e btop";
      binding = "<Super>b";
    };

    "org/gnome/shell/extensions/kimpanel" = {
      font = "Source Han Sans SC 11";
    };

    # 虚拟机里别让 GNOME 自动挂起
    "org/gnome/settings-daemon/plugins/power" = {
      power-saver-profile-on-low-battery = false;
      sleep-inactive-battery-type = "nothing";
      sleep-inactive-ac-type = "nothing";
    };
  };

  home.packages =
    with pkgs;
    with pkgs.gnomeExtensions;
    [
      alphabetical-app-grid
      adw-gtk3
      appindicator
      caffeine
      dash-to-panel
      status-area-horizontal-spacing
      tray-drawer
      just-perfection
      kimpanel
      libnotify
      phinger-cursors
      tiling-shell
    ];

  # GTK 配色照搬 koru：adw-gtk3-dark + libadwaita 命名色覆盖 + 方角 + 2px accent 描边。
  # GTK4/libadwaita 忽略主题名，只能靠覆盖命名色来改观感，所以两套都写。
  gtk = {
    enable = true;
    colorScheme = "dark";

    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };

    font = {
      name = theme.font;
      size = theme.font-size-ui;
    };

    iconTheme = {
      name = "Papirus";
      package = pkgs.papirus-icon-theme;
    };

    gtk3.extraCss = ''
      @define-color accent_color ${theme.accent-yellow};
      @define-color accent_bg_color ${theme.accent-yellow};
      @define-color accent_fg_color ${theme.black};
      @define-color window_bg_color ${theme.bg};
      @define-color window_fg_color ${theme.fg};
      @define-color view_bg_color ${theme.bg};
      @define-color view_fg_color ${theme.fg};
      @define-color headerbar_bg_color ${theme.bg};
      @define-color headerbar_fg_color ${theme.fg};
      @define-color sidebar_bg_color ${theme.bg-alt};
      @define-color sidebar_fg_color ${theme.fg};
      @define-color card_bg_color ${theme.bg-alt};
      @define-color card_fg_color ${theme.fg};
      @define-color dialog_bg_color ${theme.bg};
      @define-color dialog_fg_color ${theme.fg};
      @define-color popover_bg_color ${theme.bg-alt};
      @define-color popover_fg_color ${theme.fg};
      @define-color borders ${theme.border};

      /* 旧版 GTK3 控件名，少数应用还在用 */
      @define-color theme_bg_color ${theme.bg};
      @define-color theme_fg_color ${theme.fg};
      @define-color theme_base_color ${theme.bg};
      @define-color theme_text_color ${theme.fg};
      @define-color theme_selected_bg_color ${theme.accent};
      @define-color theme_selected_fg_color ${theme.black};
      @define-color theme_unfocused_bg_color ${theme.bg};
      @define-color theme_unfocused_fg_color ${theme.muted};

      /* 方角（koru 的窗口不带圆角） */
      window,
      window.background,
      headerbar,
      .titlebar,
      popover,
      popover.background,
      menu,
      tooltip,
      dialog,
      messagedialog,
      decoration {
        border-radius: 0;
      }
    '';

    gtk4.extraCss = ''
      @define-color accent_color ${theme.accent-yellow};
      @define-color accent_bg_color ${theme.accent-yellow};
      @define-color accent_fg_color ${theme.black};
      @define-color window_bg_color ${theme.bg};
      @define-color window_fg_color ${theme.fg};
      @define-color view_bg_color ${theme.bg};
      @define-color view_fg_color ${theme.fg};
      @define-color headerbar_bg_color ${theme.bg};
      @define-color headerbar_fg_color ${theme.fg};
      @define-color sidebar_bg_color ${theme.bg-alt};
      @define-color sidebar_fg_color ${theme.fg};
      @define-color card_bg_color ${theme.bg-alt};
      @define-color card_fg_color ${theme.fg};
      @define-color dialog_bg_color ${theme.bg};
      @define-color dialog_fg_color ${theme.fg};
      @define-color popover_bg_color ${theme.bg-alt};
      @define-color popover_fg_color ${theme.fg};
      @define-color borders ${theme.border};

      window,
      window.background,
      headerbar,
      popover,
      popover.background,
      menu,
      tooltip,
      dialog {
        border-radius: 0;
      }
    '';

    # GTK4 的暗色要写在它自己的键上：home-manager 默认写的
    # gtk-application-prefer-dark-theme 会被 libadwaita 警告，
    # 而 gtk-interface-color-scheme 要的是枚举 nick "dark"，不是数字。
    gtk4.colorScheme = null;
    gtk4.extraConfig."gtk-interface-color-scheme" = "dark";
  };

  # mark-shot 的 GNOME 扩展随包提供：让贴图窗口能浮在最上层（Wayland 没有 layer-shell 时必需）
  home.file.".local/share/gnome-shell/extensions/mark-shot-pin@jswysnemc".source =
    "${pkgs.mark-shot}/share/gnome-shell/extensions/mark-shot-pin@jswysnemc";
}
