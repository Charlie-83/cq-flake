{
  buildPythonPackage,
  fetchFromGitHub,
  # Buildtime dependencies
  pytestCheckHook,
  setuptools,
  setuptools-scm,
  # Runtime dependencies
  anytree,
  ezdxf,
  ipython,
  numpy,
  ocp,
  ocp-gordon,
  ocpsvg,
  py-lib3mf,
  requests,
  scikit-learn,
  scipy,
  sympy,
  svgpathtools,
  trianglesolver,
  typing-extensions,
  vtk,
  webcolors,
}: let
  pname = "build123d";
  version = "0.11.1";
  src = fetchFromGitHub {
    owner = "gumyr";
    repo = pname;
    rev = "v${version}";
    hash = "sha256-Ua5njNi82iMJQciPSeg+fkdQlnVtLPaNW3JDjiJDDNo=";
  };
in
  buildPythonPackage {
    inherit src pname version;
    pyproject = true;

    env.SETUPTOOLS_SCM_PRETEND_VERSION = version;

    patchPhase = ''
      substituteInPlace pyproject.toml \
        --replace "cadquery-ocp" "ocp"
    '';

    build-system = [ setuptools setuptools-scm ];

    nativeCheckInputs = [ pytestCheckHook ];

    # The upstream test suite segfaults against this OCP/VTK combination.
    doCheck = false;

    propagatedBuildInputs = [
      anytree
      ezdxf
      ipython
      numpy
      ocp
      ocp-gordon
      ocpsvg
      py-lib3mf
      requests
      scikit-learn
      scipy
      sympy
      svgpathtools
      trianglesolver
      typing-extensions
      vtk
      webcolors
    ];

    disabledTests = [
      # These attempt to access the network
      "test_assembly_with_oriented_parts"
      "test_move_single_object"
      "test_single_label_color"
      "test_single_object"
      "test_roundtrip_component_color_overrides_parent"
      "test_roundtrip_nested_labels_colors"
      "test_roundtrip_preserves_component_location"
    ];

    # The upstream pins don't line up exactly with the versions in nixpkgs.
    pythonRelaxDeps = [
      "ocp"
      "webcolors"
    ];

    # py-lib3mf provides the `lib3mf` module used by build123d.
    pythonRemoveDeps = [ "lib3mf" ];
  }
