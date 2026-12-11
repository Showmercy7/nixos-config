# NixOS 配置的日常入口。
#
# 为什么到处带 path: 前缀，而不是惯用的 .#nixos 或裸路径：
# 本目录是 git 仓库，`.#nixos`、`.`、`/home/nix/Nixos/nixconfig` 这几种写法都会被
# Nix 解析成 git+file，只复制 git 跟踪的文件，看不到被 .gitignore 排除的
# pkgs/WorkBuddy.deb（430MB，GitHub 单文件上限 100MB 装不下），
# 求值直接报 "Path 'pkgs/WorkBuddy.deb' ... is not tracked by Git"。
# 显式 path: 前缀走文件系统复制、不看 git，换 deb 不用动 lock。
dir := justfile_directory()
flake := "path:" + dir + "#nixos"

rebuild:
  sudo nixos-rebuild switch --flake {{flake}}

test:
  sudo nixos-rebuild test --flake {{flake}} --show-trace --verbose

check:
  nix flake check --no-build --show-trace path:{{dir}}

build:
  nixos-rebuild build --flake {{flake}}

format:
  nix fmt path:{{dir}}

clean:
  nix-collect-garbage -d

# --commit-lock-file 要求工作区干净：先 git commit 再跑
update:
  nix flake update --commit-lock-file path:{{dir}}
