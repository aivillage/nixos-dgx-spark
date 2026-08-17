{ mkShell
, nixglhost
, podman
}:

# NVIDIA Morpheus (https://github.com/nv-morpheus/Morpheus) is a cybersecurity
# AI pipeline framework. Its dependency stack (pinned CUDA 12.8, RAPIDS cuDF,
# a custom C++ runtime core called MRC) is distributed as conda packages, not
# via nixpkgs, so unlike the *-nix playbooks this runs NVIDIA's prebuilt
# container rather than a Nix-native build. The image is a multi-arch
# manifest, so the same tag works on the Spark's aarch64 as well as x86_64.
mkShell {
  packages = [
    nixglhost
    podman
  ];

  shellHook = ''
    if [ ! -f /etc/NIXOS ]; then
      if [ ! -f "$HOME/.config/containers/policy.json" ] && [ ! -f /etc/containers/policy.json ]; then
        echo "ERROR: No container policy.json found. Podman will not be able to pull images."
        echo "Fix with: mkdir -p ~/.config/containers && cp ${../../containers/policy.json} ~/.config/containers/policy.json"
        return 1
      fi
      if [ ! -f "$HOME/.config/containers/registries.conf" ] && [ ! -f /etc/containers/registries.conf ]; then
        echo "ERROR: No registries.conf found. Podman will not be able to resolve short image names."
        echo "Fix with: mkdir -p ~/.config/containers && cp ${../../containers/registries.conf} ~/.config/containers/registries.conf"
        return 1
      fi
      if [ ! -f /etc/cdi/nvidia.yaml ] && [ ! -f /var/run/cdi/nvidia-container-toolkit.json ]; then
        echo "ERROR: No CDI spec found. Podman will not be able to access GPUs."
        echo "Fix with: sudo nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml"
        return 1
      fi
    fi

    echo "=== Morpheus Playbook ==="
    echo "Container: nvcr.io/nvidia/morpheus/morpheus:25.10-runtime"
    echo "Docs: https://docs.nvidia.com/morpheus/getting_started.html"
    echo ""
    echo "Commands:"
    echo "  morpheus-shell    Drop into an interactive shell in the runtime container"
    echo ""
    echo "Volume mounts:"
    echo "  \$PWD                       -> /workspace/host   (your pipeline scripts/data)"
    echo "  \$HOME/.cache/morpheus      -> /workspace/data    (persisted models/datasets)"
    echo ""
    echo "Inside the container, fetch example models/datasets and try a pipeline:"
    echo "  morpheus --help"
    echo ""

    morpheus-shell() {
      mkdir -p "$HOME/.cache/morpheus"
      echo "Starting Morpheus runtime container..."
      exec ${podman}/bin/podman run --rm -it \
        --device nvidia.com/gpu=all \
        --net=host \
        -v "$PWD:/workspace/host" \
        -v "$HOME/.cache/morpheus:/workspace/data" \
        -w /workspace/host \
        nvcr.io/nvidia/morpheus/morpheus:25.10-runtime \
        bash
    }

    export -f morpheus-shell
  '';
}
