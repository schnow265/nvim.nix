# Neovim built from the pinned upstream source, with the patches in .tack/pins.toml
{ inputs, tackOverrides }:
final: prev: {
  neovim-unwrapped = prev.neovim-unwrapped.overrideAttrs (old: {
    version = builtins.substring 0 7 inputs._meta.neovim.rev;
    # a derivation, so a build creates the patched tree when it is missing
    src =
      ((import ./.tack) {
        overrides = tackOverrides;
        pkgs = final;
      })._patched.neovim;

    # we don't need to run these checks as they don't properly work.
    doCheck = false;
    doInstallCheck = false;

    buildInputs = old.buildInputs ++ [ final.libghostty-vt ];
    nativeBuildInputs = old.nativeBuildInputs ++ [ final.libghostty-vt ];
  });
}
