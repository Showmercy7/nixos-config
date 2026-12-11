{ pkgs, ... }:
{
  users.users.nix = {
    description = "nix";
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  programs.zsh.enable = true;

  # nixbook 用 users.mutableUsers = false + hashedPasswordFile 全声明式管密码。
  # 这台机器现在只有 passwd 里那份密码，拿不到明文/哈希，直接关掉 mutableUsers
  # 会让账号失去密码、GDM 登不进去。要切换成 nixbook 的做法，先执行：
  #   mkdir -p /home/nix/Nixos/secrets && nix run nixpkgs#mkpasswd -- -m sha-512 > /home/nix/Nixos/secrets/nix.passwd
  # 再打开下面两行：
  # users.mutableUsers = false;
  # users.users.nix.hashedPasswordFile = "/home/nix/Nixos/secrets/nix.passwd";
}
