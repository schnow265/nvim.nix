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

      # Standalone Neovim: `nix run .`
      packages = forEachSupportedSystem (
        { system }:
        {
          default = mkNeovim { inherit system; };
        }
      );
    };
}
