{
  description = "slidev - Presentation slides for developers";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  outputs = {
    self,
    nixpkgs,
    treefmt-nix,
  }: let
    supportedSystems = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
    pkgsBySystem = nixpkgs.lib.getAttrs supportedSystems nixpkgs.legacyPackages;
    forAllSystems = fn: nixpkgs.lib.mapAttrs (system: pkgs: (fn system pkgs)) pkgsBySystem;

    treefmtEval = forAllSystems (
      system: pkgs:
        treefmt-nix.lib.evalModule pkgs {
          projectRootFile = "flake.nix";
          programs.alejandra.enable = true;
          programs.shfmt.enable = true;
          programs.prettier.enable = true;
        }
    );
  in {
    formatter = forAllSystems (system: pkgs: treefmtEval.${system}.config.build.wrapper);

    checks = forAllSystems (system: pkgs: {
      formatting = treefmtEval.${system}.config.build.check self;
    });

    packages = forAllSystems (system: pkgs: {
      slidev = pkgs.callPackage ./default.nix {};
      default = self.packages.${system}.slidev;
    });

    apps = forAllSystems (system: pkgs: {
      slidev = {
        type = "app";
        program = "${self.packages.${system}.slidev}/bin/slidev";
      };
      default = self.apps.${system}.slidev;
    });

    devShells = forAllSystems (system: pkgs: {
      default = pkgs.mkShell {
        packages = [
          self.packages.${system}.slidev
          treefmtEval.${system}.config.build.wrapper
        ];
      };
    });
  };
}
