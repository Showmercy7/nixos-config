{ pkgs, theme, ... }:
{
  dconf.enable = true;

  dconf.settings = {
    "org/gnome/shell" = {
      enabled-extensions = [
        "AlphabeticalAppGrid@stuarthayhurst"
        "appindicatorsupport@rgcjonas.gmail.com"
        "caffeine@patapon.info"
        "hidetopbar@mathieu.bidon.ca"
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
        "org.gnome.Console.desktop"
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

    # ---- 顶栏：平时不存在，碰顶才出来 ----
    # koru 原设计是"没有常驻 bar"，状态信息按需开 btop 看。
    # GNOME 顶栏是 shell 核心组件删不掉，所以让它始终隐藏：
    # enable-intellihide=false 表示不依赖"有没有窗口"，一律收起；
    # mouse-sensitive=true 保留鼠标碰顶部滑出，方便临时看时间/音量。
    # show-in-overview=false：按 Super 进 overview 时也不再冒出来，
    # 否则一按 Super 屏幕顶上就多一条条，破坏干净的观感。
    "org/gnome/shell/extensions/hidetopbar" = {
      enable-intellihide = false;
      mouse-sensitive = true;
      mouse-sensitive-fullscreen-window = true;
      hot-corner = false;
      show-in-overview = false;
    };

    # 就算滑出来也尽量薄、尽量少：去掉 activities 文字、无障碍菜单、
    # 键盘布局、通知圆点，高度压到 28px。0 表示"不干预系统默认"。
    "org/gnome/shell/extensions/just-perfection" = {
      panel-size = 28;
      panel-icon-size = 16;
      panel-button-padding-size = 4;
      panel-indicator-padding-size = 4;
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
      hide-top-bar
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
