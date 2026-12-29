{ lib, ... }:
{
  services.openssh.enable = true;
  boot.tmp.useTmpfs = true;
  zramSwap.enable = true;

  # https://github.com/NixOS/nixpkgs/issues/433324
  services.speechd.enable = lib.mkForce false;

  networking.proxy.noProxy = "localhost,127.0.0.0/8,192.168.1.0/24";
}
