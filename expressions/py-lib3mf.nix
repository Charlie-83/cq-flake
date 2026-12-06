{
  buildPythonPackage,
  fetchFromGitHub,
  # Buildtime dependencies
  setuptools,
  lib3mf,
  python,
}:
let
  pname = "py-lib3mf";
  version = "2.5.0";
  src = fetchFromGitHub {
    owner = "jdegenstein";
    repo = pname;
    rev = "44411b9120f789676a6289dc9ae045741a011a3f";
    hash = "sha256-WovqHQiv2dymd8kxfIRsTJifD2AaDOoaaA8uxiq6nME=";
  };
in
buildPythonPackage {
  inherit src pname version;
  pyproject = true;

  build-system = [ setuptools ];

  patchPhase = ''
    substituteInPlace pyproject.toml --replace-fail 'version = "2.3.1"' 'version = "2.5.0"'
    cp ${lib3mf.dev}/include/lib3mf/Bindings/Python/Lib3MF.py py_lib3mf/Lib3MF.py
    cp ${lib3mf}/lib/lib3mf.so.${lib3mf.version}.0 py_lib3mf/lib3mf.so
  '';

  # build123d imports the official package as `lib3mf`, while py-lib3mf
  # installs the same module under the `py_lib3mf` name.
  postInstall = ''
    cp -r $out/${python.sitePackages}/py_lib3mf \
      $out/${python.sitePackages}/lib3mf
  '';

}

