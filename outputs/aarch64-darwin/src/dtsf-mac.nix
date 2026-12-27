{
  lib,
  myvars,
  mylib,
  system,
  inputs,
  genSpecialArgs,
  ...
} @ args: let
  name = "dtsf-mac";
  mkMac = username: let
    macVars = myvars // {inherit username;};
    specialArgs = genSpecialArgs system // {myvars = macVars;};
  in
    mylib.darwinSystem (args
      // {
        inherit darwin-modules home-modules specialArgs;
        myvars = macVars;
      });

  darwin-modules =
    [
      inputs.sops-nix.darwinModules.sops
    ]
    ++ (map mylib.file.relativeToRoot [
      "hosts/${name}"
    ]);

  home-modules =
    [
      inputs.datsnvim.homeManagerModules.default
    ]
    ++ (map mylib.file.relativeToRoot [
      "hosts/${name}/home"
      "modules/desktop/nupkgs/user.nix"
    ]);
in {
  darwinConfigurations = {
    "${name}" = mkMac "filipe.lima";
    "${name}-dtsf" = mkMac "dtsf";
  };
}
