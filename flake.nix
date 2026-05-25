{
  description = "Pear Desktop with custom plugins";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      systems = lib.systems.flakeExposed;
      forAllSystems = lib.genAttrs systems;

      pluginNames = lib.attrNames (
        lib.filterAttrs (_name: type: type == "directory") (builtins.readDir ./plugins)
      );

      mkPearDesktopWithPlugins =
        pkgs: pluginSource:
        pkgs.pear-desktop.overrideAttrs (old: {
          postPatch =
            (old.postPatch or "")
            + lib.concatMapStringsSep "\n" (pluginName: ''
              mkdir -p src/plugins/${pluginName}
              cp -r ${pluginSource}/plugins/${pluginName}/. src/plugins/${pluginName}/
            '') pluginNames;
        });
    in
    {
      lib = {
        inherit pluginNames mkPearDesktopWithPlugins;
        pluginSource = self.outPath;
      };

      overlays.default = final: prev: {
        pear-desktop-with-plugins = mkPearDesktopWithPlugins final self.outPath;
      };

      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          pearDesktopWithPlugins = mkPearDesktopWithPlugins pkgs self.outPath;
        in
        {
          default = pearDesktopWithPlugins;
          pear-desktop = pearDesktopWithPlugins;
        }
      );
    };
}
