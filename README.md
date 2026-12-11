# nixos-config

按 [nixbook](https://github.com/cu1ch3n/nixbook) 的结构重写的本机 NixOS 配置：**一个 flake 同时管理 NixOS 与 Home Manager**，桌面为 GNOME + GDM。

目标主机：`nixos`（Intel i7-12650H / Hyper-V 虚拟机 / ext4 根 + 独立 ESP）

## 目录

| 文件 | 作用 | 对应 nixbook |
| --- | --- | --- |
| `flake.nix` | 固定 inputs，输出 `nixosConfigurations.nixos`、`overlays`、`packages` | `flake.nix` |
| `nixos/configuration.nix` | 系统入口：导入各模块、挂 Home Manager、系统级软件 | `nixos/configuration.nix` |
| `nixos/hardware.nix` | systemd-boot（限 5 代）、文件系统、Hyper-V guest、`tmp.cleanOnBoot` | `nixos/hardware.nix` |
| `nixos/nix.nix` | 开 flakes、`auto-optimise-store`、每周 GC 保留 14 天、registry 跟随 inputs | `nixos/nix.nix` |
| `nixos/locale.nix` | 时区 Asia/Shanghai、英文 locale + 中文分类 locale、fcitx5 + rime | `nixos/locale.nix` |
| `nixos/user.nix` | 用户 `nix`、zsh 登录 shell、wheel/networkmanager | `nixos/user.nix` |
| `nixos/desktop/` | X11 + GNOME + GDM、gnome-keyring、pipewire、polkit/rtkit、控制台字体 | `nixos/desktop/` |
| `nixos/desktop/fonts.nix` | 字体栈（Inter / JetBrains Mono / Source Han / Noto / Sarasa） | 同 |
| `home-manager/home.nix` | Home Manager 入口（用户名 `nix`） | 同 |
| `home-manager/packages.nix` | 用户级软件（nixbook 的个人应用清单保留为注释） | 同 |
| `home-manager/programs/` | git / kitty / zsh / ssh / rime / gnome(dconf)，开关在 `modules-enables.nix` | 同 |
| `overlays/default.nix` + `pkgs/` | 自定义包入口，`workbuddy` 走 `callPackage` | 同 |

## 相对 nixbook 的改动（都有原因，不是漏做）

| 项目 | nixbook | 这里 | 原因 |
| --- | --- | --- | --- |
| nixpkgs 分支 | `nixos-unstable` + HM `master` | `nixos-26.11` + HM `release-26.11` | 本机 `stateVersion = 26.11`；走 unstable 会锁到 27.05 并整机跨大版本升级。要跟 nixbook 一致就改回 unstable/master |
| 磁盘布局 | disko：GPT + LUKS + ext4 `/persist` + tmpfs 根 + 32G swap | 沿用现有 ext4 根与 ESP | disko 会**抹盘重建分区**；本机根在 ext4 上、也没有 LUKS，属于不可逆操作，不替你决定 |
| 持久化 | impermanence（重启恢复声明式状态） | 未启用 | 依赖 tmpfs 根 + `/persist`，与上一条绑定 |
| 用户密码 | `mutableUsers = false` + `/persist/passwordFiles/*` | 沿用 `passwd` 里的现有密码 | 关闭 `mutableUsers` 而拿不到哈希会让账号失去密码、GDM 登不进去；`user.nix` 里写了切过去的步骤 |
| 时区 | Asia/Hong_Kong | Asia/Shanghai | 本机原设置 |
| 桌面 | GNOME + paperwm 平铺扩展 + 9 工作区 | GNOME，未开 paperwm | paperwm 与 GNOME 版本强绑定，版本不匹配时可能让 shell 起不来；要从 bspwm 的平铺手感接过来可以再加 |
| 字体 | 含 `nur` 的 WPS 字体 | 去掉那两条 | 需要额外 nur 输入 + unfree 字体，已留注释 |
| 个人应用 | 1Password、Mullvad、v2raya、Steam、Waydroid、Wine、texliveFull、Haskell… | 未装 | 与这台机器无关，且 texliveFull/Wine 会让闭包涨几十 GB；`packages.nix` 里留了清单 |
| SSH | `PasswordAuthentication = false` | 保持 `true` | 你还没有 `authorized_keys`，直接关掉会把自己锁在门外 |
| Docker | 启用 | 未启用 | 当前没有容器需求；要就加 `virtualisation.docker.enable = true;` |
| pipewire | `jack.enable = true` | 关掉 | 本机 nixpkgs 已把该选项标为弃用（全局注入 `LD_LIBRARY_PATH`），需要时用 `pw-jack` |
| 保留 | — | `workbuddy` 包 | 原来靠 `/home/nix/Nixos/workbuddy.nix` 引入，这里改成 flake 内的 `pkgs/workbuddy.nix`，否则切换后 WorkBuddy 会消失 |
| 新增应用 | — | `mark-shot` 0.2.8 | 截图/标注/贴图/录屏工具，nixpkgs 里没有，用官方 Linux x86_64 便携包 + `autoPatchelfHook` 打包（`pkgs/mark-shot.nix`）。它自带 FFmpeg 录制库，从源码编译要几十分钟，预编译包只差一个 RPATH。同时把包内自带的 `mark-shot-pin@jswysnemc` 扩展到 `~/.local/share/gnome-shell/extensions` 并启用——GNOME Wayland 没有 `wlr-layer-shell`，不装这个贴图窗口浮不到最上层 |

## 已经验证到什么程度

- 26 个 `.nix` 文件全部通过语法解析，`nix eval .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath` 离线求值通过（当前系统 26.11 第 23 代就是这份配置切出来的）。
- **系统侧用本机正在跑的 nixpkgs（26.11.937）真求值通过**，产出了 `nixos-system-nixos` 的 drvPath，无告警、无选项冲突。现在 flake 已钉在 `nixos-26.11`，与这次验证用的分支同源，所以这份结果对最终要建的配置直接成立。
- home-manager 侧引用的包名（`papirus-icon-theme`、`phinger-cursors`、`gnomeExtensions.kimpanel` 等）已逐个核对，全部存在。
- **没验证到的**：Home Manager 模块没能整体求值（本机 nix 拉 `github.com` 被代理拦了）。第一次 `nixos-rebuild build` 会把它验掉，报错请发我。
- `pkgs/WorkBuddy.deb` 是 WorkBuddy 的安装包（430MB），为了让 flake 保持纯求值必须放在目录内；它只会在内容变化时才重新拷进 store。
- `pkgs/mark-shot.nix` 用 flake 锁定的 nixpkgs 实际构建通过（`nix build .#packages.x86_64-linux.mark-shot`），`auto-patchelf` 报告 0 个缺失依赖，`mark-shot --version` 输出 `mark-shot 0.2.8`。**没验证到的**：这台机器上拿不到图形会话的截图权限，实际截屏/标注流程没有跑过。

## 现在怎么用（2026-12-11 整理后）

### 配置在哪

`/home/nix/Nixos/nixconfig`，也就是本目录；目录里只有活文件，历史件都在 `archive/`。

`/etc/nixos` 里留了一根软链 `flake.nix -> /home/nix/Nixos/nixconfig/flake.nix`。它的作用是让 `nixos-rebuild` 认出这台机器走 flake 而不是 `/etc/nixos/configuration.nix`（`nixos_rebuild/models.py` 的 `Flake.from_arg`，注释写明 "It can be a symlink to the actual flake"）。

**但软链救不回"不带参数的命令"。** `nixos-rebuild` 顺着软链拿到的是裸路径 `/home/nix/Nixos/nixconfig`，而裸路径在 git 仓库里会被解析成 `git+file`，只复制 git 跟踪的文件 → 看不到被 ignore 的 deb，实测报 `Path 'pkgs/WorkBuddy.deb' ... is not tracked by Git`。所以不带参数的 `sudo nixos-rebuild switch` / `nixos-rebuild build` 会失败，这是"目录同时是 git 仓库 + 有一个 430MB 不能入库的输入"的必然结果，不是配置写错了。

也试过"转发 flake"（`inputs.inner.url = "path:..."` 那种壳子）：拒绝，因为 `path:` 输入会把自己的 lock 钉在旧内容上，改了配置可能不生效；`path:` 指向软链目录则直接报 `is a symlink`。

### 日常维护

```console
just check     # 只求值，最快，改完先跑这个
just build     # 构建到 result，不动系统
just test      # 临时生效，重启回滚
just rebuild   # 正式切换
just update    # 更新 inputs（要求工作区干净）
```

等价的裸命令：`sudo nixos-rebuild switch --flake path:/home/nix/Nixos/nixconfig#nixos`。

**`path:` 前缀不能省，也不能写成 `.#nixos` 或裸路径。** 本目录是 git 仓库，这些写法会被解析成 `git+file`，Nix 只复制 git 跟踪的文件；而 `pkgs/WorkBuddy.deb`（430MB，GitHub 单文件上限 100MB）被 `.gitignore` 排除，于是求值直接报 `Path 'pkgs/WorkBuddy.deb' ... is not tracked by Git`。显式 `path:` 走文件系统复制、不看 git，换 deb 也不用动 lock。

不要用 `git add -N pkgs/WorkBuddy.deb` 来"修好"裸命令（这是 Nix 报错里的建议）：那条路能让裸路径看见 deb，但 `git status` 会永远挂着一个新增文件，任何一次 `git add -A` / `git commit -a` 都会把 430MB 塞进提交。

### 回滚

开机菜单选上一代（`systemd-boot` 限 5 代），或 `sudo nixos-rebuild switch --rollback`。

### git 仓库

远端 `https://github.com/Showmercy7/nixos-config`，分支 `main`。提交身份写在仓库本地配置里（`Showmercy7 <Showmercy7@users.noreply.github.com>`），没有动全局 gitconfig。

`.gitignore` 只排除四类：`pkgs/WorkBuddy.deb`、`/result*`、`.direnv/`、编辑器垃圾。`archive/` 里的历史快照是跟踪的（只有 7KB）。

**克隆到新机器后要先补 deb**，否则 workbuddy 那一步求值就会停：

```console
# 从 workbuddy.cn 下载 Linux deb，放到：
/home/nix/Nixos/nixconfig/pkgs/WorkBuddy.deb
```

版本号对不上时改 `pkgs/workbuddy.nix` 里的 `version`。

## 归档（archive/）

- `etc-nixos-20261211/`：切 flake 之前 `/etc/nixos/` 下的 `configuration.nix` 与 `hardware-configuration.nix` 原件。后者内容已完整搬进 `nixos/hardware.nix`；前者引用的 `/home/nix/Nixos/workbuddy.nix` 已经不存在，**别再拿它当活配置改**，写了也不生效。
- `nixconfig-history-archive-20261211.tar.gz`：niri / i3 两个时期的配置快照。

## 首次切换时做过什么（历史，已完成）

1. 从 `/home/nix/WorkBuddy/2026-12-09-23-01-10/nixos-config` 移到 `/home/nix/Nixos/nixconfig`——`/etc/nixos` 是 `nobody:nogroup` 755，日常写不进去。
2. `nix flake lock` 拉 `nixos-26.11` 与 `home-manager/release-26.11`；当时 `github.com` 被代理拦过，现在锁文件已就位，`nix eval` 可离线跑。
3. 首次切换时系统还没开 flakes，用 `sudo NIX_CONFIG='experimental-features = nix-command flakes' nixos-rebuild switch --flake .#nixos` 过的门槛；现在 `nixos/nix.nix` 已经永久开好，不需要再带环境变量。

## 切换前后要知道的

- **登录界面从 lightdm 换成 GDM**，用原来的 `nix` 密码登录。
- **`~/.config/bspwm`、polybar/eww 那套 rice 不再被使用**，文件原样保留，没删。
- Home Manager 接管 kitty / fcitx5-rime / git / ssh 配置。kitty 的配色和字体全由 `nixos/theme.nix` 生成，`~/.config/kitty/kitty.conf` 是 store 软链，改它会被下次切换覆盖；要改外观就改 `theme.nix`。已存在的同名文件会被重命名成 `*.bak`（`backupFileExtension = "bak"`），不会静默覆盖。
- 雾凇拼音会铺到 `~/.local/share/fcitx5/rime`，**原来的用户词库目录会变成 `rime.bak`**。词库要带走的话切完拷回去。
- 想回滚：开机菜单选上一代，或 `sudo nixos-rebuild switch --rollback`。
- `system.stateVersion` 与 `home.stateVersion` 都保持 `26.11`，没有跟着 nixbook 降级。
