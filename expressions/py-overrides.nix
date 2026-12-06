{
  llvmPackages
  , pywrap-src
  , pywrap-gen
  , pywrap-stdenv
  , pywrap-glibc
  , ocp-src
  , ocp-stubs-src
  , cadquery-src
  , occt
  , fetchFromGitHub
  , pybind11-stubgen-src
  , cq-cli-src
  , cadquery-freecad-import-plugin-src
  , lib3mf
}: self: super: rec {

  clang = self.callPackage ./clang.nix {
    inherit llvmPackages;
  };

  pywrap = self.callPackage ./pywrap {
    inherit llvmPackages;
    src = pywrap-src;
  };

  ocp = self.callPackage ./OCP {
    llvmPackages = llvmPackages;
    src = ocp-src;
    opencascade-occt = occt;
    pywrap-gen = pywrap-gen;
    pywrap-stdenv = pywrap-stdenv;
    pywrap-glibc = pywrap-glibc;
  };

  ocp-stubs = self.callPackage ./OCP/stubs.nix {
    src = ocp-stubs-src;
  };

  cadquery = self.callPackage ./cadquery.nix {
    src = cadquery-src;
  };

  runtype = self.callPackage ./runtype.nix { };

  ocp-gordon = self.callPackage ./ocp-gordon.nix { };

  pybind11-stubgen = self.callPackage ./OCP/pybind11-stubgen.nix {
    src = pybind11-stubgen-src;
  };

  cq-kit = self.callPackage ./cq-kit {};

  cq-warehouse = self.callPackage ./cq-warehouse.nix { };

  ocpsvg = self.callPackage ./ocpsvg.nix {};

  py-lib3mf = self.callPackage ./py-lib3mf.nix {inherit lib3mf;};

  trianglesolver = self.callPackage ./trianglesolver.nix {};

  build123d = self.callPackage ./build123d.nix {};

  cadquery-freecad-import-plugin = self.callPackage ./cadquery-freecad-import-plugin.nix {
    src = cadquery-freecad-import-plugin-src;
  };

  cq-cli = self.callPackage ./cq-cli.nix {
    src = cq-cli-src;
  };

  yacv-server = self.callPackage ./yacv/server.nix {};
}
