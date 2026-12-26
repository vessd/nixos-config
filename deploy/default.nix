{ inputs, self, ... }:
let
  # Подменяем deploy-rs из inputs.deploy-rs на пакет из nixpkgs,
  # чтобы не собирать его из исходников
  deployRsOverlay = final: prev: {
    deploy-rs = prev.deploy-rs // {
      inherit (prev) deploy-rs;
      lib = (inputs.deploy-rs.overlays.default final prev).deploy-rs.lib;
    };
  };

  deployPkgsFor =
    system:
    import inputs.nixpkgs {
      inherit system;
      overlays = [ deployRsOverlay ];
    };
in
{
  flake.deploy.nodes.nas =
    let
      nixos = self.nixosConfigurations.nas;
      deployPkgs = deployPkgsFor nixos.pkgs.stdenv.hostPlatform.system;
    in
    {
      hostname = "nas";
      # копировать из локального кэша, а не из cache.nixos.org
      fastConnection = true;
      profiles.system = {
        sshUser = "root";
        path = deployPkgs.deploy-rs.lib.activate.nixos nixos;
      };
    };

  perSystem =
    { system, ... }:
    {
      # Оставляем только deploy-schema вместо двух проверок по умолчанию,
      # deploy-activate заставляет nix flake check качать пакеты.
      checks = {
        inherit ((deployPkgsFor system).deploy-rs.lib.deployChecks self.deploy) deploy-schema;
      };
    };
}
