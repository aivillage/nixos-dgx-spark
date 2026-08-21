# NVIDIA DOCA SDK, packaged as a set of Nix derivations -- one per
# doca-sdk-<name> component -- unpacked straight from NVIDIA's public DOCA
# apt mirror (see builder.nix). DGX Spark has a ConnectX-7 NIC but no
# BlueField DPU, so this only covers the "arm64-sbsa" (plain aarch64 host)
# profile of DOCA-Host, and only the components that build against what a
# host actually has: libc, rdma-core and CUDA. Left out on purpose:
#
#   - doca-sdk-{dpa,pcc,sta}: DPA (Data Path Accelerator) programming --
#     DPA cores only exist on BlueField DPUs, not on a ConnectX-7 host NIC.
#   - doca-sdk-dpdk-bridge: pulls in a full DPDK build as a second binary
#     blob dependency for a feature (DPDK/OVS bridging) nothing here needs.
#   - doca-sdk-telemetry-exporter: needs the proprietary CollectX library;
#     niche enough not to be worth a third blob dependency.
#
# All of it is unfree -- NVIDIA's DOCA EULA, not an open-source license.
{ lib, callPackage, rdma-core, zlib, ucx }:

let
  mkDocaSdk = callPackage ./builder.nix { };
  libnvhws = callPackage ./libnvhws { };
in
lib.fix (self: {
  inherit libnvhws;

  common = mkDocaSdk {
    pname = "common";
    rtHash = "sha256-1bThQVZgBg+Dqa6VcSuWffgBxPwT+j2hX03at2ee7z0=";
    devHash = "sha256-NYR7upIq9wEBPeFPI61Sg1d/KvfQKxg7swDlvv9UsCw=";
    buildInputs = [ rdma-core ];
    description = "DOCA SDK common library";
  };

  argp = mkDocaSdk {
    pname = "argp";
    rtHash = "sha256-pNiGnvSVb18i5BJuo/G6jYBYYeiJVStVSL661MjOuxc=";
    devHash = "sha256-Lby/Ck/IXnkbseLWSNB2jRevntfAX2GxxxV3DdmX9ak=";
    buildInputs = [ self.common ];
    description = "DOCA SDK argument-parsing library";
  };

  aes-gcm = mkDocaSdk {
    pname = "aes-gcm";
    rtHash = "sha256-3KNImkgfrYYDzbs0Mydpts0/+1s2m35dhbXeRkBCt9Y=";
    devHash = "sha256-FkOq28Xw7oKUwX58/72xQHX52zPLhlujB8Cb3fpW5gM=";
    buildInputs = [ self.common ];
    description = "DOCA SDK AES-GCM crypto offload library";
  };

  comch = mkDocaSdk {
    pname = "comch";
    rtHash = "sha256-jYV38/fR06oUHKO5v6rokYKm4w+qFgmmUpmi7Ly0fg0=";
    devHash = "sha256-LDrzoL4kjPy83KPCtf2+Uwbq9gXBDLZ4cTurmn+3W7w=";
    buildInputs = [ self.common ];
    description = "DOCA SDK Comm Channel library";
  };

  compress = mkDocaSdk {
    pname = "compress";
    rtHash = "sha256-jo0q4ta3Abj1xC/DneVxpcUgLI6aH/Q2O2MIswRlvTU=";
    devHash = "sha256-wVq/cYvQPc9kIpr7QYZuz5UMUoy9m3I2cR14HWdDVtw=";
    buildInputs = [ self.common ];
    description = "DOCA SDK compression offload library";
  };

  devemu = mkDocaSdk {
    pname = "devemu";
    rtHash = "sha256-wY1RcYqQnobBUtkqA9XpMzXpCU3F2aVp2MISC+n0s7s=";
    devHash = "sha256-mBM6Ot3oeTIB8Wg3mVx5fKtt/dmCv8bVkY0tkTFjgDI=";
    buildInputs = [ self.common ];
    description = "DOCA SDK device-emulation library";
  };

  dma = mkDocaSdk {
    pname = "dma";
    rtHash = "sha256-iD8Yr62eYn0QwgYRpyE7B+1Y1Sg18Z5xkxnsZ6o4JwM=";
    devHash = "sha256-kbpBkpZdrrAFEiUvDWMHw1GGll6pr4DUBeFzYe4KhAw=";
    buildInputs = [ self.common ];
    description = "DOCA SDK DMA library";
  };

  erasure-coding = mkDocaSdk {
    pname = "erasure-coding";
    rtHash = "sha256-smFftM6XA3kRIoAbUvNT+ohUYHPsq8/g1X2FqLK7pnk=";
    devHash = "sha256-rI8e4Nhmht7zavhkGyCYGrGpwbhYYyBYVIgrldCUGzc=";
    buildInputs = [ self.common ];
    description = "DOCA SDK erasure-coding offload library";
  };

  eth = mkDocaSdk {
    pname = "eth";
    rtHash = "sha256-h2BEaFp4ChuthwxSShj9uzajwhyreOg67Awi5ANoCEc=";
    devHash = "sha256-A+aAHN0mGk/DyD/0PaGZ3tsDbXZdbiMgZruzKiQX/Dg=";
    buildInputs = [ self.common ];
    description = "DOCA SDK Ethernet library";
  };

  mgmt = mkDocaSdk {
    pname = "mgmt";
    rtHash = "sha256-Udbb2gFV4T2w0dxllMfJoVduRjMHEvJwVEnt9mOkIxc=";
    devHash = "sha256-IirFZaYKW1Uw9SGlIty35q8KkHNMkFfzoOzLWJRTYX0=";
    buildInputs = [ self.common ];
    description = "DOCA SDK device-management library";
  };

  sha = mkDocaSdk {
    pname = "sha";
    rtHash = "sha256-QVMdARK4Ol3MwAPetqQlGn47T82fzrk5B4WjqHTRpyU=";
    devHash = "sha256-N+Hj+xa8tS+3Rw3g8jUN/ehY8ehynfg+sDLk9t6UFwk=";
    buildInputs = [ self.common ];
    description = "DOCA SDK SHA offload library";
  };

  telemetry = mkDocaSdk {
    pname = "telemetry";
    rtHash = "sha256-Cw+yMxkhdvudMjWAcE7rT0EXg9yZoSImayG4bY0gYPk=";
    devHash = "sha256-1KNcmBQaZQTlIfaEmlLRXxTbJaIJ9itnuu59DWnAkC0=";
    buildInputs = [ self.common ];
    description = "DOCA SDK telemetry library";
  };

  verbs = mkDocaSdk {
    pname = "verbs";
    rtHash = "sha256-RpYoROrPeV0Z7x1epHhgQeyR0jC4EwBHDkfAiqrAd0M=";
    devHash = "sha256-a/9r94nMsAaG3cyHejcM8xi0AeGSsF5W3cl3ac2Ph4o=";
    buildInputs = [ self.common rdma-core ];
    description = "DOCA SDK verbs (RDMA queue) library";
  };

  rdma = mkDocaSdk {
    pname = "rdma";
    rtHash = "sha256-9h0u+TM28sar1xAhFh4H/I/DKFLCHsiDQdgPEnHmTUw=";
    devHash = "sha256-xNOvaXOiC6SrHhUbFh8l/k+pSathdKvZwLE923TeyMw=";
    buildInputs = [ self.common rdma-core ];
    description = "DOCA SDK RDMA library";
  };

  urom = mkDocaSdk {
    pname = "urom";
    rtHash = "sha256-2o7WWIo2/rFmVqSOFnvd8lY633tgAgHDH9fIDXHhsVI=";
    devHash = "sha256-iy/6Cp2YqSAGjjwsZzZ7H5AItYaW5UogvrqSqj7YFbw=";
    buildInputs = [ self.common ucx ];
    description = "DOCA SDK UCX-based offload-management (UROM) library";
  };

  flow = mkDocaSdk {
    pname = "flow";
    rtHash = "sha256-MAv12Kwxt9Oe/GfyxtoWeSGbWetXiz8/ClNcN0LAwZk=";
    devHash = "sha256-1irO8x1WprZU7Syb0KWRp3RC8GGILr9P3At3ZtT5fOI=";
    buildInputs = [ self.common rdma-core self.libnvhws zlib ];
    description = "DOCA SDK Flow (hardware packet steering) library";
  };

  gpunetio = mkDocaSdk {
    pname = "gpunetio";
    rtHash = "sha256-8meDqKziJyK1YfebKm9EPeLT9sznO6ZvfVprlCl3jT0=";
    devHash = "sha256-C5fDSLRhqy/eZc4NkhYKuBI91mUcRtewB5aCJKoD7mc=";
    buildInputs = [ self.common self.verbs ];
    needsCuda = true;
    description = "DOCA SDK GPUNetIO library (GPU-driven network dataplane)";
  };
})
