{
  lib,
  myvars,
  mylib,
  system,
  inputs,
  genSpecialArgs,
  ...
} @ args: let
  name = "dtsf-pc";
  nixos-modules =
    [
      inputs.sops-nix.nixosModules.sops
      inputs.cachyos-eac.nixosModules.cachyos-eac
      inputs.cachyos-eac.nixosModules.epic-eac
      {nixpkgs.overlays = [inputs.cachyos-eac.overlays.default];}
    ]
    ++ (map mylib.file.relativeToRoot [
      "hosts/${name}"
      "modules/secrets/os.nix"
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
  nixosConfigurations = {
    "${name}" = mylib.nixosSystem (args // {inherit nixos-modules home-modules;});
  };
}
