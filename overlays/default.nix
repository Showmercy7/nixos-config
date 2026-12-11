# 自定义包入口，对应 nixbook 的 overlays/additions：
# 让 `pkgs.workbuddy` 在系统与 home-manager 里都能直接用。
{ inputs, ... }:
{
  additions =
    final: _prev:
    import ../pkgs {
      pkgs = final;
      inherit inputs;
    };

  # 桌面为 GNOME（X11/GDM），不需要额外的显示后端补丁。
  modifications = _final: _prev: { };
}
