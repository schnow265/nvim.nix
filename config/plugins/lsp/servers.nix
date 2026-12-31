# `my.languages`, `my.lsps` and `my.servers` are lists that other modules (such
# as the files passed to `mkNeovim`) can add to.
{ lib, config, ... }:
let
  mkNames =
    description:
    lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      inherit description;
    };

  languages = [
    "clang"
    "cmake"
    "csharp"
    "elixir"
    "env"
    "fsharp"
    "json"
    "lua"
    "markdown"
    "nix"
    "python"
    "query"
    "toml"
  ];

  lsps = [
    "harper"
  ];

  # Each name is enabled as `vim.lsp.servers.<name>`, and configured by
  # `./_servers/<name>.nix` if that file exists.
  servers = [
    "lua-language-server"
  ];

  # Imports `dir/<name>.nix` (if present) as the value of `vim.<path>.<name>`.
  # The file may be a plain attrset or a module-style function, and may set
  # `runtimeDeps` to add packages to Neovim's PATH.
  mkModule =
    dir: path: name:
    let
      file = dir + "/${name}.nix";
    in
    lib.optional (builtins.pathExists file) (
      { lib, pkgs, ... }@args:
      let
        imported = import file;
        value = if lib.isFunction imported then imported args else imported;
      in
      {
        vim = lib.setAttrByPath (path ++ [ name ]) (removeAttrs value [ "runtimeDeps" ]);
        my.runtimeDeps.${name} = value.runtimeDeps or [ ];
      }
    );
in
{
  imports = [
    ./_lib/runtime-deps.nix
  ]
  ++ lib.concatMap (mkModule ./_langs [ "languages" ]) languages
  ++ lib.concatMap (mkModule ./_servers [
    # path to lsp.servers
    "lsp"
    "servers"
  ]) servers;

  options.my = {
    languages = mkNames "Languages to enable as `vim.languages.<name>`.";
    lsps = mkNames "LSP presets to enable as `vim.lsp.presets.<name>`.";
    servers = mkNames "Servers to enable as `vim.lsp.servers.<name>`.";
  };

  config = {
    my = { inherit languages lsps servers; };

    vim.languages = lib.genAttrs config.my.languages (_: {
      enable = true;
    });

    vim.lsp.presets = lib.genAttrs config.my.lsps (_: {
      enable = true;
    });

    vim.lsp.servers = lib.genAttrs config.my.servers (_: {
      enable = true;
    });
  };
}
