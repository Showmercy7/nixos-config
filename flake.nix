{
  description = "nixbook 风格的单 flake NixOS + Home Manager 配置";

  inputs = {
    # 钉在 26.11 稳定分支，与本机 system.stateVersion 26.11 对齐。
    # 想跟 nixbook 一样上不稳定分支，把这两行换成 nixos-unstable / master。
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      # 全局主题：颜色/字体单一来源，系统层与 Home Manager 共用。
      theme = import ./nixos/theme.nix;
    in
    {
      packages = forAllSystems (
        system:
        import ./pkgs { pkgs = nixpkgs.legacyPackages.${system}; }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      overlays = import ./overlays { inherit inputs; };

      # sudo nixos-rebuild switch --flake .#nixos
      nixosConfigurations = {
        nixos = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs theme; };
          modules = [ ./nixos/configuration.nix ];
        };
      };
    };
}
