{ lib
, stdenv
, fetchurl
, dpkg
, autoPatchelfHook
, addDriverRunpath
}:

# DOCA's SDK is closed-source: NVIDIA ships it only as prebuilt .deb packages
# from a public (unauthenticated) apt mirror, split into a runtime package
# (the .so) and a "-dev" package (headers, .a, pkgconfig). There is no source
# to build from -- unlike MLNX_OFED, which mlnx-ofed-nixos compiles from the
# debian source tarball NVIDIA also publishes there.
#
# repoVersion pins the DOCA release; every doca-sdk-* package in that release
# shares one debVersion, so components only need their own name + hashes.
let
  repoVersion = "3.4.0-4.15.0-13977";
  debVersion = "3.4.0112-1";
  baseUrl = "https://linux.mellanox.com/public/repo/doca/${repoVersion}/ubuntu24.04/arm64-sbsa/pool";
in
{ pname
, rtHash
, devHash
, buildInputs ? [ ]
, needsCuda ? false
, description
}:

stdenv.mkDerivation {
  pname = "doca-sdk-${pname}";
  version = "3.4.0112";

  srcRuntime = fetchurl {
    url = "${baseUrl}/doca-sdk-${pname}_${debVersion}_arm64.deb";
    sha256 = rtHash;
  };
  srcDev = fetchurl {
    url = "${baseUrl}/libdoca-sdk-${pname}-dev_${debVersion}_arm64.deb";
    sha256 = devHash;
  };

  dontUnpack = true;
  nativeBuildInputs = [ dpkg autoPatchelfHook ]
    ++ lib.optional needsCuda addDriverRunpath;
  inherit buildInputs;

  # libcuda.so.1 is the driver stub, not something to build against: on
  # NixOS it only exists at /run/opengl-driver/lib once a GPU driver is
  # actually installed, which is exactly what addDriverRunpath wires up.
  autoPatchelfIgnoreMissingDeps = lib.optional needsCuda "libcuda.so.1";

  installPhase = ''
    runHook preInstall

    dpkg-deb -x "$srcRuntime" runtime
    dpkg-deb -x "$srcDev" dev

    mkdir -p $out/lib/pkgconfig $out/include
    cp -P runtime/opt/mellanox/doca/lib/aarch64-linux-gnu/*.so* $out/lib/
    cp -P dev/opt/mellanox/doca/lib/aarch64-linux-gnu/*.so $out/lib/ 2>/dev/null || true
    cp dev/opt/mellanox/doca/lib/aarch64-linux-gnu/*.a $out/lib/ 2>/dev/null || true
    cp -r dev/opt/mellanox/doca/include/. $out/include/ 2>/dev/null || true
    cp dev/opt/mellanox/doca/lib/aarch64-linux-gnu/pkgconfig/*.pc $out/lib/pkgconfig/ 2>/dev/null || true
    # The .pc files bake in NVIDIA's own installer path; repoint at $out.
    sed -i "s#^prefix=.*#prefix=$out#" $out/lib/pkgconfig/*.pc || true

    runHook postInstall
  '';

  postFixup = lib.optionalString needsCuda ''
    for lib in $out/lib/*.so*; do
      addDriverRunpath "$lib"
    done
  '';

  meta = {
    inherit description;
    homepage = "https://developer.nvidia.com/networking/doca";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-linux" ];
    maintainers = [ ];
  };
}
