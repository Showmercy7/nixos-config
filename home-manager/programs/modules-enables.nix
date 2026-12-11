# --- enabled ---
# 用户层软件开关板：programs/ 下每个 .nix 模块一个布尔开关。
# 键必须与模块文件名一一对应（default.nix 里的断言会检查），
# 新增模块忘了登记、或登记了却没有文件，都会在求值时报错。
#
# GNOME 用户层配置在 ./gnome/，由 programs/default.nix 直接导入，不在开关板内。
{
  enable = {
    git = true;
    kitty = true;
    rime = true;
    ssh = true;
    zsh = true;
  };
}
