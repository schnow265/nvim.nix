{
  inputs,
  overlay,
  settings,
}:
{
  config,
  ...
}:
let
  nvim = "${config.programs.nvf.settings.mnw.finalPackage}/bin/nvim";
in
{
  imports = [ inputs.nvf.homeModules.default ];

  nixpkgs.overlays = [ overlay ];

  programs.nvf = {
    enable = true;
    settings.imports = settings;
  };

  home.sessionVariables = {
    MANPAGER = "${nvim} +Man!";
  };

  programs.zk.settings.tool = {
    editor = nvim;
  };
}
