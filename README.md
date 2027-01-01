# nvim.nix

> Let's just framework a framework

My nvim config, made using [nvf](https://nvf.notashelf.dev)

## Special "Features"

- dynamic [LSP Server setup](./config/plugins/lsp/servers.nix)
- [per-project configuration](#per-project)
- the ability to [patch neovim](#patches)

## Defaults

### Language servers

There are some default LSP servers / languages enabled in [lsp/servers.nix](./config/plugins/lsp/servers.nix):

- Enabled Languages:
  - `env`
  - `json`
  - `markdown`
  - `toml`
- Enabled LSPs:
  - `harper`

## Usage

Add this flake as an input. To build it against your own `nixpkgs`, use
`follows`:

```nix
inputs.nvimnix = {
  url = "github:schnow265/nvim.nix";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

`nix flake update` updates the pins, including Neovim's source (the `neovim`
input).

### Using with tack

If you perfer tack's patching mechanism, you have to follow a few more steps.

After adding a neovim source input with `type = "fetch"`, tell this flake to follow the input:

```toml
[inputs.nvf-nix]
url = "gh:schnow265/nvim.nix"
follows = { neovim = "neovim" }

[inputs.neovim]
url = "gh:neovim/neovim"
type = "fetch"
```

Then within your `flake.nix` add the following to the let block of your flake:

```nix
tack = import ./.tack;
overrides = args.tackOverrides or { };
pins = tack { inherit overrides; };

neovim = {
  outPath = pins.neovim;
  shortRev = builtins.substring 0 7 pins._meta.neovim.rev;
};

inputs = tack { overrides = { inherit neovim; } // overrides; };
```

This sets the shortRev which this flake needs to get the version.

### home-manager

After adding the input, add the following statemept to your `modules` array:

```nix
inputs.nvimnix.homeModules.default
```

> The Plugin `barbar.nvim` uses the JSON license, so the package has to be added manually to `nixpkgs.config.allowUnfreePredicate` for this to work properly.

### NixOS

After adding the input, add the following statement to your `modules` array:

```nix
inputs.nvimnix.nixosModules.default
```

> The `barbar.nvim` license note above applies here too.

### Running from Git

You just need to have nix installed and the features `nix-command` and `flakes` enabled in your config.

The following command will download everything required and then launch you directly into neovim.

```shell
nix run github:schnow265/nvim.nix

# To open a file or folder
nix run github:schnow265/nvim.nix -- path/to/item
```

### Add to Profile

If you don't want to start using home-manager, you can add it to the profile instead.

```shell
nix profile add github:schnow265/nvim.nix

# then just call nvim as usual
nvim
```

### Special Features

#### Per project

`lib.mkNeovim` builds this config plus the modules of a project. `path` is either a directory of `.nix` files or a single file.

```nix
devShells.${system}.default = pkgs.mkShell {
  packages = [
    (nvimnix.lib.mkNeovim {
      inherit system;
      path = ./nvim; # or ./nvim.nix
    })
  ];
};
```

Each file is an ordinary nvf module and all [default options are avaliable](https://nvf.notashelf.dev/options.html).

The extras `neovim.languages`, `neovim.lsps` and `neovim.servers` add to the lists in [`servers.nix`](./config/plugins/lsp/servers.nix), making it easier to enable more languages:

```nix
# nvim/rust.nix
{ pkgs, ... }:
{
  neovim.languages = [ "rust" ];
  neovim.lsps = [ "tailwindcss-language-server" ];

  # extra packages on Neovim's PATH
  neovim.runtimeDeps.rust = [ pkgs.cargo ];
}
```

Files in a directory are imported recursively using `import-tree` (files / folders starting with `_` are ignored).
Ensure that all config files are tracked by Git for the flake to see it.

#### Patches

Neovim is built from upstream with the patches in [`patches.nix`](./overlay/patches.nix).

A patch can be:

- `{ url = "https://..."; hash = "sha256-..."; }`
- `"https://..."`: no hash, but the build then needs `--impure`
- a local file (`./fix.patch`) or a derivation

`nix store prefetch-file <url>` prints the hash of a URL. A GitHub pull request
URL changes when the PR is updated, which makes its hash stale.

The URL should end in `.diff` to get the actual diff the MR provides.

Once a patch has landed in the pinned Neovim source (usually after a
`nix flake update`), the build fails and names the patch to remove. A patch that
was changed before it was merged is not detected and fails as a normal patch
conflict.

Add more from an nvf module, such as a file passed to `mkNeovim`:

```nix
{
  neovim.neovimPatches = [
    {
      url = "https://github.com/neovim/neovim/pull/<number>.diff";
      hash = "sha256-...";
    }
  ];
}
```

With home-manager or NixOS, set `programs.nvf.settings.neovim.neovimPatches`.
