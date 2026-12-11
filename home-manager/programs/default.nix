# --- programs ---
# 软件模块入口：按 modules-enables.nix 的开关导入 programs/ 下的模块。
# 模块发现只看直接子级的 .nix 文件；gnome/、rime/ 这类辅助目录
# 由各自模块自行导入，不会被重复发现。
{ lib, enabled, ... }:
let
  helpers = import ../../lib/module-discovery.nix { inherit lib; };
  control = [
    "default"
    "modules-enables"
  ];
  modules = lib.filterAttrs (n: _: !(builtins.elem n control)) (helpers.nixModules ./.);
  invalidFlags = builtins.filter (n: !(builtins.isBool enabled.enable.${n})) flags;
  flags = builtins.attrNames (enabled.enable or { });
  selected =
    assert lib.assertMsg (
      invalidFlags == [ ]
    ) "programs/modules-enables.nix: flags must be booleans: ${lib.concatStringsSep ", " invalidFlags}";
    builtins.filter (n: enabled.enable.${n} or false) (builtins.attrNames modules);

  # 开关板与目录双向一致：漏登记的文件、无文件的开关都会点名报错。
  allFiles = builtins.attrNames modules;
  drift =
    map (n: "unlisted ${n}") (builtins.filter (n: !(builtins.elem n flags)) allFiles)
    ++ map (n: "unknown ${n}") (builtins.filter (n: !(builtins.elem n allFiles)) flags);
in
{
  imports = map (n: modules.${n}) selected ++ [ ./gnome ];

  assertions = [
    {
      assertion = drift == [ ];
      message = "programs/modules-enables.nix and programs/ disagree: ${lib.concatStringsSep ", " drift}";
    }
  ];

  programs = {
    home-manager.enable = true;
    vim.enable = true;
  };

  # GNOME 用户层配置（dconf、扩展、壁纸）在 ./gnome/，始终导入。
}
