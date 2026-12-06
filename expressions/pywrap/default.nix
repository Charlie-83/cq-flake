{
  lib
  , buildPythonPackage
  , pythonOlder
  , src
  , clang
  , pybind11
  , joblib
  , toml
  , cmake
  , ninja
  , click
  , jinja2
  , logzero
  , pandas
  , path
  , pyparsing
  , schema
  , tqdm
  , toposort
  , llvmPackages
  , python
  , setuptools
  , fetchpatch
}:

buildPythonPackage rec {
  version = "0.0.0+git.${builtins.substring 0 7 src.rev}";
  pname = "pywrap";
  inherit src;

  pyproject = true;

  build-system = [ setuptools ];

  propagatedBuildInputs = [
    clang
    pybind11
    joblib
    toml
    cmake
    ninja
    click
    jinja2
    logzero
    pandas
    path
    pyparsing
    schema
    tqdm
    toposort
    llvmPackages.libclang
  ];

  dontUseCmakeConfigure = true;

  patches = [
    ./less-warnings.patch
    ./fix-byref-arg-name.patch
    ./fix-arg-default-typo.patch
  ];

  # do I need this at all?
  postPatch = ''
    substituteInPlace setup.py --replace-fail 'version="0.1dev"' 'version="${version}"'
    substituteInPlace bindgen/CMakeLists.j2 --replace '$ENV{CONDA_PREFIX}/bin/python' ${python}
  '';

  pythonImportsCheck = [ "bindgen" ];

  makeWrapperArgs =
    if lib.versionOlder lib.version "26.05" then [
      ''--add-flags "-l ${llvmPackages.libclang.lib}/lib/libclang.so"''
    ] else [
      "--add-flags"
      "-l ${llvmPackages.libclang.lib}/lib/libclang.so"
    ];

  meta = with lib; {
    description = "C++ binding generator based on libclang and pybind11";
    homepage = "https://github.com/CadQuery/pywrap/";
    license = licenses.asl20;
    maintainers = with maintainers; [ marcus7070 ];
  };
}
