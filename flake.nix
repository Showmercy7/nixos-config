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
      # `import nixpkgs` 而不是 legacyPackages：legacyPackages 不带 config，
      # workbuddy 是 unfree 包，`nix flake check` / `nix build .#workbuddy` 会拒绝求值。
      # 系统侧不受影响（nixos/configuration.nix 里另设了 allowUnfree）。
      packages = forAllSystems (
        system:
        import ./pkgs {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        }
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
