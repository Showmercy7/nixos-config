{ pkgs, ... }:
{
  workbuddy = pkgs.callPackage ./workbuddy.nix { };
  mark-shot = pkgs.callPackage ./mark-shot.nix { };
}
