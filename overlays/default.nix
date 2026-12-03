{ inputs, ... }:
let
  local = final: prev: import ../pkgs { pkgs = final; };
  unstable-picks =
    final: prev:
    let
      pkgs-unstable = import inputs.nixpkgs-unstable {
        system = final.stdenv.hostPlatform.system;
        # config.allowUnfree = true;
      };
    in
    {
      # jellyfin = pkgs-unstable.jellyfin;
    };
  homebank-fix = final: prev: {
    homebank = final.callPackage "${
      final.fetchFromGitHub {
        owner = "NixOS";
        repo = "nixpkgs";
        rev = "refs/pull/595504/head";
        hash = "sha256-SUacRc/V3ji8oaJwKwA7xl5o5BYEQ76ewV7Uw+D7lbg=";
      }
    }/pkgs/by-name/ho/homebank/package.nix" { };
  };
  llm-agents =
    final: prev:
    let
      system = final.stdenv.hostPlatform.system;
      llm-agents = inputs.llm-agents.packages.${system};
    in
    {
      kimi-code = llm-agents.kimi-code;
    };
in
{
  flake.nixosModules.base.nixpkgs.overlays = [
    local
    unstable-picks
    homebank-fix
    llm-agents
  ];
}
