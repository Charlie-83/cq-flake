{
  description = "CQ-editor and CadQuery";

  nixConfig = {
    extra-experimental-features = "nix-command flakes";
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # pywrap's libclang parser is not compatible with LLVM 21, so keep an
    # LLVM 20 toolchain around for generating the OCP bindings.
    nixpkgs-llvm20.url = "github:NixOS/nixpkgs/698214a32beb4f4c8e3942372c694f40848b360d";
    flake-utils.url = "github:numtide/flake-utils";
    cadquery-src = {
      url = "github:CadQuery/cadquery/v2.8.0";
      flake = false;
    };
    cq-editor-src = {
      url = "github:CadQuery/CQ-editor/0.7.0";
      flake = false;
    };
    ocp-src = {
      url = "github:cadquery/ocp/7.9.3.1";
      flake = false;
    };
    ocp-stubs-src = {
      url = "github:cadquery/ocp-stubs";
      flake = false;
    };
    pywrap-src = {
      url = "github:CadQuery/pywrap/e4d75702b6345a3deeadea01fa57919da3120df4";
      flake = false;
    };
    pybind11-stubgen-src = {
      url = "github:CadQuery/pybind11-stubgen";
      flake = false;
    };
    cq-cli-src = {
      url = "github:CadQuery/cq-cli";
      flake = false;
    };
    cadquery-freecad-import-plugin-src = {
      url = "github:jmwright/cadquery-freecad-import-plugin";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, flake-utils, ... } @ inputs:
    let
      # someone else who can do the testing might want to extend this to other systems
      systems = [ "aarch64-linux" "x86_64-linux" ];
      overlay = final: prev:
      let
        llvm20Pkgs = inputs.nixpkgs-llvm20.legacyPackages.${final.stdenv.hostPlatform.system};
        pywrapGen = llvm20Pkgs.python312Packages.callPackage ./expressions/pywrap {
          src = inputs.pywrap-src;
          llvmPackages = llvm20Pkgs.llvmPackages_20;
          clang = llvm20Pkgs.python312Packages.callPackage ./expressions/clang.nix {
            llvmPackages = llvm20Pkgs.llvmPackages_20;
          };
        };
      in {
        # TODO: This was here but not actually referenced by anything.
        # scotch = prev.scotch.overrideAttrs (oldAttrs: {
        #   buildFlags = ["scotch ptscotch esmumps ptesmumps"];
        #   installFlags = ["prefix=\${out} scotch ptscotch esmumps ptesmumps" ];
        # } );
        # Newer nixpkgs already provides a suitable OCCT and builds VTK
        # against it. Replacing it there causes an OCCT -> VTK -> OCCT cycle.
        opencascade-occt =
          if final.lib.versionAtLeast prev.opencascade-occt.version "7.9.3"
          then prev.opencascade-occt
          else final.callPackage ./expressions/opencascade-occt {
            # FreeImage has been removed from newer nixpkgs.
            freeimage = null;
          };
        # OCP needs the VTK-enabled OCCT. Keep this separate from
        # opencascade-occt so VTK -> OCCT -> VTK does not recurse.
        opencascade-occt-vtk =
          if final.lib.versionAtLeast prev.opencascade-occt.version "7.9.3"
          then prev.opencascade-occt.override { withVtk = true; }
          else final.opencascade-occt;
        lib3mf-231 = final.callPackage ./expressions/lib3mf.nix {};
        pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [(
          import expressions/py-overrides.nix {
            inherit (inputs) pywrap-src ocp-src ocp-stubs-src cadquery-src pybind11-stubgen-src cq-cli-src cadquery-freecad-import-plugin-src;
            pywrap-gen = pywrapGen;
            pywrap-stdenv = llvm20Pkgs.stdenv;
            pywrap-glibc = llvm20Pkgs.glibc;
            inherit (final) fetchFromGitHub;
            llvmPackages = inputs.nixpkgs-llvm20.legacyPackages.${final.stdenv.hostPlatform.system}.llvmPackages_20;
            occt = final.opencascade-occt-vtk;
            lib3mf = final.lib3mf;
          }
        )];
        cq-editor = final.libsForQt5.callPackage ./expressions/cq-editor.nix {
          src = inputs.cq-editor-src;
        };
        yacv-env = final.python3.withPackages (pkgs: [pkgs.yacv-server]);
        yacv-frontend = final.callPackage ./expressions/yacv/frontend.nix {};
      };
    in {
      overlays.default = overlay;
    } // flake-utils.lib.eachSystem systems ( system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [overlay];
            config.permittedInsecurePackages = [
              "freeimage-3.18.0-unstable-2024-04-18"
            ];
          };
        in rec {
          packages = {
            inherit (pkgs.python3.pkgs) cadquery cq-kit cq-warehouse build123d cq-cli cadquery-freecad-import-plugin;
            inherit (pkgs) python3 cq-editor yacv-env yacv-frontend;
            python = pkgs.python3;
          };

          legacyPackages = pkgs;

          defaultPackage = packages.cq-editor;
          apps.default = flake-utils.lib.mkApp { drv = defaultPackage; };
        }
      );
}
