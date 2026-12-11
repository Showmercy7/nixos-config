rebuild:
  sudo nixos-rebuild switch --flake .#nixos

test:
  sudo nixos-rebuild test --flake .#nixos --show-trace --verbose

check:
  nix flake check --no-build --show-trace

build:
  nixos-rebuild build --flake .#nixos

format:
  nix fmt .

clean:
  nix-collect-garbage -d

update:
  nix flake update --commit-lock-file
