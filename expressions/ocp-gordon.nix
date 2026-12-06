{
  buildPythonPackage,
  fetchPypi,
  git,
  setuptools-scm,
  # Runtime dependencies
  numpy,
  ocp,
  scipy,
}:
let
  pname = "ocp_gordon";
  version = "0.2.2";
  src = fetchPypi {
    inherit pname version;
    hash = "sha256-QDwmKKjem2lPGOzS2YwZVtOq98hp9y41VlddM9jfA/E=";
  };
in
buildPythonPackage {
  inherit src pname version;
  pyproject = true;

  patchPhase = ''
    substituteInPlace pyproject.toml \
      --replace "cadquery_ocp_proxy" "ocp" \
      --replace 'license = "Apache-2.0"' 'license = { text = "Apache-2.0" }'
  '';

  build-system = [ setuptools-scm git ];

  dependencies = [ numpy ocp scipy ];

  pythonRelaxDeps = [ "ocp" ];
}
