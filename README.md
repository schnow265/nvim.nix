# nvf.nix

My Neovim, configured with [nvf](https://github.com/notashelf/nvf).

## Outputs

- `packages.<system>.default`: standalone Neovim (`nix run .`)
- `homeModules.default`: enables `programs.nvf` with this config, sets `MANPAGER` and the `zk` editor
- `overlays.default`: `neovim-unwrapped` from upstream with extra pull requests applied

The `barbar.nvim` plugin is unfree (JSON License). A home-manager config using the module has to allow it in `nixpkgs.config.allowUnfreePredicate`.

## Layout

- `config/`: nvf modules, every file is imported
- `modules/home.nix`: the home-manager module
- `overlay.nix`: the Neovim build

## Updating

Inputs and Neovim patches are pinned with tack in `.tack/pins.toml`:

```bash
tack update
```
