{
  description = "schnow265's neovim";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    import-tree.url = "github:denful/import-tree";

    # Neovim's source, built by ./overlay.nix
    neovim = {
      url = "github:neovim/neovim/release-0.13";
      flake = false;
    };
  };

  outputs =
    inputs:
    let
      inherit (inputs.nixpkgs) lib;

      overlay = import ./overlay { inherit inputs; };

      # The Neovim config itself, a list of nvf modules
      settings = [ (inputs.import-tree ./config) ];

      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forEachSupportedSystem =
        f: lib.genAttrs supportedSystems (system: f { inherit system; });

      pkgsFor =
        system:
        import inputs.nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ overlay ];
        };

      # This config, plus the modules found at `path`: a directory of .nix files
      # (imported recursively, skipping names starting with `_`) or a single file.
      mkNeovim =
        {
          system,
          path ? null,
        }:
        (inputs.nvf.lib.neovimConfiguration {
          pkgs = pkgsFor system;
          modules = settings ++ lib.optional (path != null) (inputs.import-tree path);
        }).neovim;
    in
    {
      overlays.default = overlay;

      homeModules.default = import ./modules/home.nix { inherit inputs overlay settings; };

      nixosModules.default = import ./modules/nixos.nix { inherit inputs overlay settings; };

      # Per-project Neovim, see the README
      lib.mkNeovim = mkNeovim;

      # Tools for working on this repo: `nix develop`
      devShells = forEachSupportedSystem (
        { system }:
        let
          pkgs = inputs.nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              (mkNeovim {
                inherit system;
                path = ./.nvim;
              })
            ];
          };
        }
      );

      # Standalone Neovim: `nix run .`
      packages = forEachSupportedSystem (
        { system }:
        {
          default = mkNeovim { inherit system; };
        }
      );
    };
}
