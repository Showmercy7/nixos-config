{ ... }:
{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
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
