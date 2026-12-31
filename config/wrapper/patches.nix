{
  lib,
  pkgs,
  config,
  ...
}:
{
  options.neovim.neovimPatches = lib.mkOption {
    type = lib.types.listOf (
      lib.types.oneOf [
        lib.types.package
        lib.types.path
        lib.types.str
        (lib.types.attrsOf lib.types.str)
      ]
    );
    default = [ ];
    description = "Extra patches for Neovim: `{ url, hash }`, a URL, a file or a derivation.";
  };

  config = lib.mkIf (config.neovim.neovimPatches != [ ]) {
    vim.package = pkgs.neovim-unwrapped.overrideAttrs (old: {
      patches = old.patches ++ map pkgs.fetchNeovimPatch config.neovim.neovimPatches;
    });
  };
}
