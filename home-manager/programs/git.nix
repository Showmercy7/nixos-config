{ ... }:
{
  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      # nixbook 用 SSH key + 1Password 签名。这里留空，按需填：
      # user = {
      #   name = "Your Name";
      #   email = "you@example.com";
      # };
    };
  };
}
