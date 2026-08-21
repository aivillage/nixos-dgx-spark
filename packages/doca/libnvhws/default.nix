{ lib
, stdenv
, fetchurl
, dpkg
, autoPatchelfHook
, rdma-core
}:

# Small proprietary support library (NVIDIA "hardware steering") that
# doca-sdk-flow links against. From the same unauthenticated DOCA mirror as
# the doca-sdk-* packages -- see ../builder.nix for why this isn't built
# from source.
stdenv.mkDerivation {
  pname = "libnvhws";
  version = "26.04.14";

  srcRuntime = fetchurl {
    url = "https://linux.mellanox.com/public/repo/doca/3.4.0-4.15.0-13977/ubuntu24.04/arm64-sbsa/pool/libnvhws1_26.04.14-1_arm64.deb";
    sha256 = "sha256-csfwj75qPjALHg4zvfYIXlPH96dncT9oU4ETs0nM4z0=";
  };
  srcDev = fetchurl {
    url = "https://linux.mellanox.com/public/repo/doca/3.4.0-4.15.0-13977/ubuntu24.04/arm64-sbsa/pool/libnvhws-dev_26.04.14-1_arm64.deb";
    sha256 = "sha256-32J4sLHTrXpVM68aSC7j3NUfV+iebG+qcejVnfYtLpM=";
  };

  dontUnpack = true;
  nativeBuildInputs = [ dpkg autoPatchelfHook ];
  buildInputs = [ rdma-core ];

  installPhase = ''
    runHook preInstall

    dpkg-deb -x "$srcRuntime" runtime
    dpkg-deb -x "$srcDev" dev

    mkdir -p $out/lib/pkgconfig $out/include
    cp -P runtime/usr/lib/aarch64-linux-gnu/*.so* $out/lib/
    cp -P dev/usr/lib/aarch64-linux-gnu/*.so $out/lib/ 2>/dev/null || true
    cp -r dev/usr/include/. $out/include/ 2>/dev/null || true
    cp dev/usr/lib/aarch64-linux-gnu/pkgconfig/*.pc $out/lib/pkgconfig/ 2>/dev/null || true
    sed -i "s#^prefix=.*#prefix=$out#" $out/lib/pkgconfig/*.pc || true

    runHook postInstall
  '';

  meta = {
    description = "NVIDIA hardware-steering support library used by DOCA Flow";
    homepage = "https://developer.nvidia.com/networking/doca";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-linux" ];
  };
}
