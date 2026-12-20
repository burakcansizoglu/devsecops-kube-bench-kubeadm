# kube-bench by node role

This offline exercise runs two stock CIS checks against synthetic files. It demonstrates how the chosen check and target determine the meaning of a report. It creates no Kubernetes resources and takes no credentials.

## Run

Install Podman for your platform and confirm it connects to a Linux engine. Use a Bash shell and run:

```bash
bash run.sh
```

From WSL, if you use the Windows Podman client and a named existing Linux machine connection:

```bash
PODMAN=podman.exe PODMAN_CONNECTION=podman-machine-default bash run.sh
```

The wrapper pins the upstream Aqua kube-bench v0.17.0 image by digest. Podman may fetch the image if it is absent. The process runs in an automatically removed container with networking disabled, no host mounts, no credentials, and all capabilities dropped. Both files live only in its writable layer. The kube-bench binary reads them locally and its JSON results are checked by ID. The worker's fixture file deliberately starts with mode `0644`. The exercise tightens the mode to `0600` and verifies that the file's contents are unchanged.

With the explicit `cis-2.0` profile, `master` check `1.1.1` should pass both times and `node` check `4.1.9` should fail before the change and pass after it. kube-bench may warn that Kubernetes version detection cannot reach an API. The fixture explicitly named the benchmark, and both selected checks come from that profile. An unexpected status or missing check causes the wrapper to fail.

This is a file-level exercise. Scan an approved Linux node with the benchmark that matches the actual distribution and version when you need an environment finding. See [the article](https://www.nextrazen.com/blog/kube-bench-kubeadm-worker-control-plane) for the read-only commands and reporting guidance. If you downloaded the image for this exercise, remove that exact image reference when you no longer need it.
