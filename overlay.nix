# Neovim built from the pinned upstream source, with the patches in
# `neovimPatches` applied
{ inputs }:
final: prev: {
  # other overlays can append to this list
  neovimPatches = (prev.neovimPatches or [ ]) ++ import ./patches.nix;

  # A patch is a URL with a hash, a bare URL (needs `--impure`), or a local file
  # or derivation
  fetchNeovimPatch =
    patch:
    if builtins.isAttrs patch && !(patch ? outPath) then
      final.fetchurl patch
    else if builtins.isString patch && builtins.match "https?://.*" patch != null then
      builtins.fetchurl patch
    else
      patch;

  neovim-unwrapped = prev.neovim-unwrapped.overrideAttrs (old: {
    version = builtins.substring 0 7 inputs._meta.neovim.rev;
    src = inputs.neovim;
    patches = (old.patches or [ ]) ++ map final.fetchNeovimPatch final.neovimPatches;

    # we don't need to run these checks as they don't properly work.
    doCheck = false;
    doInstallCheck = false;

    buildInputs = old.buildInputs ++ [ final.libghostty-vt ];
    nativeBuildInputs = old.nativeBuildInputs ++ [ final.libghostty-vt ];
  });
}
