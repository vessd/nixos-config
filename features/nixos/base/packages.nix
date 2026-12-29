{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.pciutils
    pkgs.ncdu
    pkgs.ripgrep
    pkgs.fd
    pkgs.dig
  ];
}
