# adapted from github:conda-forge/occt-feedstock which is the canonical cadquery source.
{
  stdenv
  , lib
  , fetchFromGitHub
  , fetchpatch
  , cmake
  , ninja
  , tcl
  , tk
  , libGL
  , libGLU
  , libXext
  , libXmu
  , libXi
  , vtk
  , xorg
  , freetype
  , freeimage ? null
  , fontconfig
  , tbb
  , rapidjson
  , glew
}:
let
  vtk_version = lib.versions.majorMinor vtk.version;
in
  stdenv.mkDerivation rec {
  pname = "opencascade-occt";
  version = "7.9.3";

  src = fetchFromGitHub {
    owner = "Open-Cascade-SAS";
    repo = "OCCT";
    tag = "V${builtins.replaceStrings ["."] ["_"] version}";
    hash = "sha256-Zp4m+f1wrzynoCrzIwvYELUXsY/NQIBY+HFk5UteufI=";
  };

  nativeBuildInputs = [ cmake ninja ];
  buildInputs = [
    tcl
    tk
    libGL
    libGLU
    libXext
    libXmu
    libXi
    vtk
    xorg.libXt
    freetype
    fontconfig
    tbb
    rapidjson
    glew
  ] ++ lib.optional (freeimage != null) freeimage;

  patches = [
    (fetchpatch {
      url = "https://raw.githubusercontent.com/conda-forge/occt-feedstock/fe338a7ce2/recipe/patches/switch-vtk-freetype-cmake-order.patch";
      hash = "sha256-HNHpsDL6LV4FAGY5z6jdkE5TXl8tiNnjGZRyvbZe1l8=";
    })
  ];

  # I've removed the 3RDPARTY_DIR flag, not really sure if it's needed or not
  cmakeFlags = [
    "-D BUILD_MODULE_Draw:BOOL=OFF"
    "-D USE_TBB:BOOL=ON"
    "-D BUILD_RELEASE_DISABLE_EXCEPTIONS=OFF"
    "-D USE_VTK:BOOL=ON"
    "-D 3RDPARTY_VTK_LIBRARY_DIR:FILEPATH=${vtk}/lib"
    "-D 3RDPARTY_VTK_INCLUDE_DIR:FILEPATH=${vtk}/include/vtk"
    "-D VTK_RENDERING_BACKEND:STRING=\"OpenGL2\""
    "-D USE_RAPIDJSON:BOOL=ON"
  ] ++ lib.optional (freeimage != null) "-D USE_FREEIMAGE:BOOL=ON";

  seperateDebugInfo = true;

  meta = with lib; {
    description = "Open CASCADE Technology, libraries for 3D modeling and numerical simulation";
    homepage = "https://www.opencascade.org/";
    license = licenses.lgpl21;  # essentially...
    # The special exception defined in the file OCCT_LGPL_EXCEPTION.txt
    # are basically about making the license a little less share-alike.
    maintainers = with maintainers; [ marcus7070 ];
    platforms = platforms.all;
  };

}
