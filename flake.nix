# The weaselway image's system flake. nixpkgs and NixOS-WSL come from
# weaselway's lock, so the patched packages match the binary cache.
# `sudo nix flake update --flake /etc/nixos` moves to the newest weaselway.
{
  inputs.weaselway.url = "github:weaselway/weaselway";
  inputs.home-manager.url = "github:nix-community/home-manager/release-26.11";

  outputs =
    { weaselway, home-manager, ... }:
    {
      # For nixos-unstable, use weaselway.inputs.nixpkgs-unstable.lib.nixosSystem.
      # CI builds both, see README.md.
      nixosConfigurations.nixos = weaselway.inputs.nixpkgs-unstable.lib.nixosSystem {
        modules = [
          weaselway.inputs.nixos-wsl.nixosModules.default
          weaselway.nixosModules.weaselway
          weaselway.nixosModules.image
          ./configuration.nix

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            home-manager.users.pp = {
              imports = [ ./home/pp.nix ];
            };
          }

          ({ config, pkgs, ... }: {
            nixpkgs.overlays = [
              (final: prev: {
                weston = prev.weston.overrideAttrs (old: {
                  mesonFlags = (old.mesonFlags or []) ++ [
                    "-Dsimple-clients=all"
                  ];
                });
              })
            ];
          })
        ];
      };
    };
}
