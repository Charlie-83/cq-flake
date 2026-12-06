{ lib
  , buildPythonPackage
  , setuptools
  , setuptools-scm
  , isPy3k
  , pythonOlder
  , fetchFromGitHub
  , makeFontsConf
  , freefont_ttf
  , pytestCheckHook
  , pytest-xdist
  , ocp
  , casadi
  , ezdxf
  , ipython
  , src
  , vtk
  , nlopt
  , multimethod
  , runtype
  , pyparsing
  , scipy
  , numba
  , docutils
  , path
}:

buildPythonPackage rec {
  pname = "cadquery";
  version = "2.8.0";
  inherit src;

  SETUPTOOLS_SCM_PRETEND_VERSION = "${version}";

  pyproject = true;

  build-system = [ setuptools setuptools-scm ];

  patchPhase = ''
    substituteInPlace setup.py \
      --replace "cadquery-ocp" "ocp"
  '';

  propagatedBuildInputs = [
    ocp
    ezdxf
    casadi
    ipython
    vtk
    nlopt
    multimethod
    runtype
    pyparsing
    scipy
    numba
  ];

  pythonRelaxDeps = [ "multimethod" ];

  # trame is not packaged in nixpkgs and the trame-based figure support is disabled.
  pythonRemoveDeps = [
    "casadi"
    "trame"
    "trame-components"
    "trame-vtk"
    "trame-vuetify"
  ];

  # If the user wants extra fonts, probably have to add them here
  FONTCONFIG_FILE = makeFontsConf {
    fontDirectories = [ freefont_ttf ];
  };

  disabled = !isPy3k;

  checkInputs = [
    pytestCheckHook
    pytest-xdist
    docutils
    path
  ];

  pytestFlags = [
    "-W" "ignore::FutureWarning"
    "-n" "auto"
    "-k" "not example and not testTextAlignment"
    # trame is not packaged in nixpkgs
    "--ignore=tests/test_fig.py"
  ];

  meta = with lib; {
    description = "Parametric scripting language for creating and traversing CAD models";
    homepage = "https://github.com/CadQuery/cadquery";
    license = licenses.asl20;
    maintainers = with maintainers; [ costrouc marcus7070 ];
  };
}
