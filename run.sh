#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")"
image=docker.io/aquasec/kube-bench@sha256:6ec44f70a156bc2b622a421c6848b280bfd514fd28ae198d8e78ea1c943984ea
engine=${PODMAN:-podman}
connection=()
if [[ -n ${PODMAN_CONNECTION:-} ]]; then
  connection=(--connection "$PODMAN_CONNECTION")
fi
# Any image download happens before the container runs. The test itself has no
# network, host mounts, host PID access, Kubernetes credentials, or privileges.
"$engine" "${connection[@]}" run --rm -i --network none --cap-drop ALL \
  --security-opt no-new-privileges --entrypoint /bin/bash "$image" -s < fixture.sh
