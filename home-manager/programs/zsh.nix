{ ... }:
{
  programs.zsh = {
    enable = true;
    # 灰字补全提示（zsh-autosuggestions）关掉了：输入时背景里的暗色历史建议
    # 会和 fcitx5 的候选词、以及 btop 那类 TUI 叠在一起，看着脏。
    # 历史检索不受影响：historySubstringSearch 仍可用 ↑/↓ 做前缀搜索。
    autosuggestion.enable = false;
    syntaxHighlighting.enable = true;
    historySubstringSearch.enable = true;

    oh-my-zsh = {
      enable = true;
      plugins = [
        "extract"
        "git"
        "sudo"
      ];
      theme = "robbyrussell";
    };

    shellAliases = {
      ll = "ls -alh";
      # 必须带 path: 前缀，且必须是绝对路径：目录是 git 仓库后，`.#nixos` 走 git+file，
      # 看不到被 .gitignore 排除的 pkgs/WorkBuddy.deb，求值会报 not tracked by Git。
      rebuild = "sudo nixos-rebuild switch --flake path:/home/nix/Nixos/nixconfig#nixos";
    };
  };
}
