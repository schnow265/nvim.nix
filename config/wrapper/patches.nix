# `my.neovimPatches` adds patches on top of the ones in ../../patches.nix
{
  lib,
  pkgs,
  config,
  ...
}:
{
  options.my.neovimPatches = lib.mkOption {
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

  config = lib.mkIf (config.my.neovimPatches != [ ]) {
    vim.package = pkgs.neovim-unwrapped.overrideAttrs (old: {
      patches = old.patches ++ map pkgs.fetchNeovimPatch config.my.neovimPatches;
    });
  };
}
