# nvf.nix

My nvim config, made using [nvf](https://nvf.notashelf.dev)

## Special "Features"

- Patched `nvim` via [`tack`](./.tack/tack.toml)
- *fun* [lsp setup](./config/plugins/lsp/servers.nix)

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

### Add to Profile

If you don't want to start using home-manager, you can add it to the profile instead.

```shell
nix profile add github:schnow265/nvf.nix

# then just call nvim as usual
nvim
```
