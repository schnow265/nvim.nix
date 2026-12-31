# nvf.nix

My nvim config, made using [nvf](https://nvf.notashelf.dev)

## Special "Features"

- Patched `nvim` via [`tack`](./.tack/tack.toml)
- *fun* [lsp setup](./config/plugins/lsp/servers.nix)
- [per-project features](#per-project)

## Usage

### home-manager

After adding the input, add the following statemept to your `modules` array:

```nix
inputs.<input-name>.homeModules.default
```

> The Plugin `barbar.nvim` uses the JSON license, so the package has to be added manually to `nixpkgs.config.allowUnfreePredicate` for this to work properly.

### NixOS

After adding the input, add the following statement to your `modules` array:

```nix
inputs.<input-name>.nixosModules.default
```

> The `barbar.nvim` license note above applies here too.

### Running from Git

You just need to have nix installed and the features `nix-command` and `flakes` enabled in your config.

The following command will download everything required and then launch you directly into neovim.

```shell
nix run github:schnow265/nvf.nix

# To open a file or folder
nix run github:schnow265/nvf.nix -- path/to/item
```

### Per project

`lib.mkNeovim` builds this config plus the modules of a project. `path` is either
a directory of `.nix` files or a single file.

```nix
# in the project's flake, with this repo as the input `nvim`
devShells.${system}.default = pkgs.mkShell {
  packages = [
    (nvim.lib.mkNeovim {
      inherit system;
      path = ./nvim; # or ./nvim.nix
    })
  ];
};
```

Each file is an ordinary nvf module and all [default options are avaliable](https://nvf.notashelf.dev/options.html).

The extras `my.languages`, `my.lsps` and `my.servers` add to the lists in [`servers.nix`](./config/plugins/lsp/servers.nix), making it easier to enable more languages:

```nix
# nvim/rust.nix
{ pkgs, ... }:
{
  my.languages = [ "rust" ];
  my.lsps = [ "tailwindcss-language-server" ];

  # extra packages on Neovim's PATH
  my.runtimeDeps.rust = [ pkgs.cargo ];
}
```

Files in a directory are imported recursively using `import-tree` (files / folders starting with `_` are ignored).
Ensure that all config files are tracked by Git for the flake to see it.

### Add to Profile

If you don't want to start using home-manager, you can add it to the profile instead.

```shell
nix profile add github:schnow265/nvf.nix

# then just call nvim as usual
nvim
```
