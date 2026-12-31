{ lib, ... }: let
  inherit (lib.generators) mkLuaInline;
in {
  vim.lsp.servers.lua-language-server.settings.Lua = {
    runtime.version = "LuaJIT";
    workspace.library = [ (mkLuaInline "vim.env.VIMRUNTIME") ];
  };
}
