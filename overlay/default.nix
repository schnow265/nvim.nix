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

  # Adds `patches` to `neovim`. The build fails before patching if the source
  # already contains one of them, i.e. it applies in reverse
  patchNeovim =
    neovim: patches:
    neovim.overrideAttrs (
      old:
      let
        inherit (final) lib;

        checked = map (patch: {
          name = toString (patch.url or patch.name or patch);
          file = "${final.fetchNeovimPatch patch}";
        }) patches;
      in
      {
        patches = (old.patches or [ ]) ++ map (patch: patch.file) checked;

        prePatch = (old.prePatch or "") + ''
          upstreamed=()
          ${lib.concatMapStrings (patch: ''
            if patch -p1 --reverse --force --fuzz=0 --dry-run < ${lib.escapeShellArg patch.file} > /dev/null 2>&1; then
              upstreamed+=(${lib.escapeShellArg patch.name})
            fi
          '') checked}
          if (( ''${#upstreamed[@]} )); then
            echo "error: these patches are already in upstream Neovim, remove them from neovimPatches:" >&2
            printf '  - %s\n' "''${upstreamed[@]}" >&2
            exit 1
          fi
        '';
      }
    );

  neovim-unwrapped = (final.patchNeovim prev.neovim-unwrapped final.neovimPatches).overrideAttrs (old: {
    version = inputs.neovim.shortRev;
    src = inputs.neovim;

    # we don't need to run these checks as they don't properly work.
    doCheck = false;
    doInstallCheck = false;

    buildInputs = old.buildInputs ++ [ final.libghostty-vt ];
    nativeBuildInputs = old.nativeBuildInputs ++ [ final.libghostty-vt ];
  });
}
