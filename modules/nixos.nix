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
  imports = [ inputs.nvf.nixosModules.default ];

  nixpkgs.overlays = [ overlay ];

  programs.nvf = {
    enable = true;
    settings.imports = settings;
  };

  environment.sessionVariables = {
    MANPAGER = "${nvim} +Man!";
  };
}
