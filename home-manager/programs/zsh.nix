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
      # 在配置目录里执行
      rebuild = "sudo nixos-rebuild switch --flake .#nixos";
    };
  };
}
