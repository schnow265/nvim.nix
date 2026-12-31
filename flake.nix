{
  description = "schnow265's neovim";

  # Inputs are pinned by tack, see .tack/pins.toml
  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; };
      inherit (inputs.nixpkgs) lib;

      overlay = import ./overlay.nix {
        inherit inputs;
        tackOverrides = args.tackOverrides or { };
      };

      # The Neovim config itself, a list of nvf modules
      settings = [ (inputs.import-tree ./config) ];

      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forEachSupportedSystem =
        f:
        lib.genAttrs supportedSystems (
          system:
          f {
            inherit system;
            pkgs = import inputs.nixpkgs {
              inherit system;
              config.allowUnfree = true;
              overlays = [ overlay ];
            };
          }
        );
    in
    {
      overlays.default = overlay;

      homeModules.default = import ./modules/home.nix { inherit inputs overlay settings; };

      # Standalone Neovim: `nix run .`
      packages = forEachSupportedSystem (
        { pkgs, ... }:
        {
          default =
            (inputs.nvf.lib.neovimConfiguration {
              inherit pkgs;
              modules = settings;
            }).neovim;
        }
      );

      devShells = forEachSupportedSystem (
        { pkgs, system }:
        {
          default = pkgs.mkShellNoCC {
            packages = [
              self.formatter.${system}
              pkgs.tack
            ];
          };
        }
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt);
    };
}
