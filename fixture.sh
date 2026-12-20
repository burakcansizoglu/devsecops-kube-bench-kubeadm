#!/usr/bin/env bash
set -euo pipefail

# This script runs inside the disposable kube-bench container. Refuse an
# existing Kubernetes layout so this fixture cannot change a real node file.
test ! -e /etc/kubernetes/manifests/kube-apiserver.yaml
test ! -e /var/lib/kubelet/config.yaml
install -d -m 700 /etc/kubernetes/manifests /var/lib/kubelet
control_plane=/etc/kubernetes/manifests/kube-apiserver.yaml
worker=/var/lib/kubelet/config.yaml
printf '# Synthetic API server manifest for a mode check\n' > "$control_plane"
printf '# Synthetic kubelet configuration for a mode check\n' > "$worker"
chmod 600 "$control_plane"
chmod 644 "$worker"

check() {
    local phase=$1 target=$2 id=$3 file=$4 expected=$5 report status
    report=$(kube-bench run --benchmark cis-2.0 --targets "$target" --check "$id" --json)
    status=$(jq -er --arg id "$id" '
        [.. | objects | select(.test_number? == $id) | .status] |
        if length == 1 then .[0] else error("expected exactly one selected check") end
    ' <<< "$report")
    printf '%-8s %-7s %-6s mode=%s status=%s\n' "$phase" "$target" "$id" "$(stat -c '%a' "$file")" "$status"
    test "$status" = "$expected"
}

printf 'kube-bench %s | profile cis-2.0 | synthetic file checks\n' "$(kube-bench version)"
check baseline master 1.1.1 "$control_plane" PASS
check baseline node 4.1.9 "$worker" FAIL
worker_content=$(sha256sum "$worker")
chmod 600 "$worker"
test "$(sha256sum "$worker")" = "$worker_content"
check retest node 4.1.9 "$worker" PASS
check retest master 1.1.1 "$control_plane" PASS
printf '%s\n' 'Fixture control passed. The worker file contents did not change.'
