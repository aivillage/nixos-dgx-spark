# Morpheus playbook

Run NVIDIA Morpheus, a cybersecurity AI pipeline framework, on the DGX Spark.

## Usage

```bash
nix develop .#morpheus
morpheus-shell
```

### Features

- NVIDIA's official prebuilt runtime container (multi-arch: works on the
  Spark's aarch64 and on x86_64)
- GPU access via the CDI device interface
- Host networking, so pipelines that talk to a local Kafka/Triton/MLflow
  instance work without extra port mapping

### Why container, not Nix-native

Morpheus's dependency stack (pinned CUDA 12.8, RAPIDS cuDF, and a custom C++
runtime core called MRC) is distributed as conda packages, not via nixpkgs.
Packaging that stack as native Nix derivations is a substantial undertaking
in its own right, so this playbook runs NVIDIA's prebuilt container instead,
following the same pattern as the other `🟠 Container` playbooks in this repo.

### Volume mounts

- `$PWD` → `/workspace/host` (your pipeline scripts/config)
- `$HOME/.cache/morpheus` → `/workspace/data` (persisted models/datasets
  across container restarts)

### Advanced: Docker/Digital Fingerprinting (DFP) pipelines

Some Morpheus examples (e.g. the DFP production pipeline) launch sibling
containers via the Docker API — see
[Getting Started](https://docs.nvidia.com/morpheus/getting_started.html) for
details. On this repo's DGX Spark NixOS module, rootful podman exposes a
Docker-compatible socket at `/run/docker.sock`; mount it in with
`-v /run/docker.sock:/var/run/docker.sock` if you need that.

DGX Spark hardware with an NVIDIA GPU is required.

## References

- [Morpheus GitHub](https://github.com/nv-morpheus/Morpheus)
- [Morpheus documentation](https://docs.nvidia.com/morpheus/)
