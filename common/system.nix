# Shared by NixOS and nix-darwin hosts.
{ inputs, ... }:
{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # `nixpkgs` is registered automatically (upstream, free packages only). `pkgs` is this flake's
  # `legacyPackages`: the same nixpkgs with unfree allowed, e.g. `nix shell pkgs#ngrok`.
  nix.registry.pkgs.flake = inputs.self;

  nixpkgs.config.allowUnfree = true;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    backupFileExtension = "hm-backup";
    sharedModules = [
      inputs.nix-index-database.homeModules.nix-index
      ./home
    ];
  };
}
