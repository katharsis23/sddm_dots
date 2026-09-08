{
  description = "Custom SDDM theme";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.stdenvNoCC.mkDerivation {
            pname = "sddm-theme-katharsis23";
            version = "1.0";

            src = ./.;

            dontBuild = true;
            dontWrapQtApps = true;

            propagatedBuildInputs = [
              pkgs.kdePackages.qt5compat
              pkgs.kdePackages.qtsvg
            ];

            installPhase = ''
              mkdir -p $out/share/sddm/themes/custom-theme
              cp -r ./* $out/share/sddm/themes/custom-theme/
              echo 6 > $out/share/sddm/themes/custom-theme/.qtversion
              rm -f $out/share/sddm/themes/custom-theme/flake.nix
              rm -f $out/share/sddm/themes/custom-theme/flake.lock
              rm -rf $out/share/sddm/themes/custom-theme/result
            '';
          };
        }
      );
    };
}
