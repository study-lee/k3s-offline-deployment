# Troubleshooting Common Offline Issues

This page collects typical errors when deploying K3s offline and how to resolve them.

## 1. Pod stays in `Pending` or `ContainerCreating`

### Symptom

```bash
kubectl get pods
# NAME                  READY   STATUS              RESTARTS   AGE
# coredns-xxx           0/1     ContainerCreating   0          5m
```

### Diagnosis

Check pod events:

```bash
kubectl describe pod <pod-name> -n kube-system
```

### Common Cause - SandBox (pause) image missing

You may see an error like:

```text
Failed to create pod sandbox: failed to get sandbox image "rancher/mirrored-pause:3.6"
```

Solution: Import the pause image manually

```bash
sudo k3s ctr image import /path/to/pause-image.tar
```

Or set a custom pause image path (see below).

### Setting custom pause image path (systemd override)

Create a drop-in file:

```bash
sudo mkdir -p /etc/systemd/system/k3s.service.d
cat <<EOF | sudo tee /etc/systemd/system/k3s.service.d/pause.conf
[Service]
Environment="K3S_IMAGE_PAUSE=your-registry/pause:3.6"
EOF
sudo systemctl daemon-reload
sudo systemctl restart k3s
```

## 2. ImagePullBackOff for system components (CoreDNS, local-path-provisioner,etc.)

### Symptom

```text
coredns-xxx 0/1 ImagePullBackOff
```

### Cause

The required container images are not present in containerd.

### Solution

Ensure all images listed in scripts/images-list.txt are imported successfully. Run the import script again and verify:

```bash
sudo k3s ctr image list | grep -E "coredns|local-path-provisioner"
```

If missing,obtain the .tar files from an online machine and import them.

## 3. Permission denied on /var/lib/rancher/k3s/agent/etc/containerd/config.toml

### Symptom

K3s fails to start or logs show permission errors.
 
### Solution

Restore correct permissions:

```bash
sudo chown root:root /var/lib/rancher/k3s/agent/etc/containerd/config.toml
sudo chmod 644 /var/lib/rancher/k3s/agent/etc/containerd/config.toml
```

If the file is missing, stop K3s, remove the directory, and restart:

```bash
sudo systemctl stop k3s
sudo rm -rf /var/lib/rancher/k3s/agent/etc/containerd/
sudo systemctl start k3s
```

## 4. K3s installation script fails with connection refused

### Symptom

INSTALL_K3S_SKIP_DOWNLOAD=true ./install.sh still tries to reach GitHub.

### Cause
The install.sh script may attempt to download additional components even with SKIP_DOWNLOAD=true.

### Solution

Download k3s-airgap-images-amd64.tar from GitHub releases and place it in /var/lib/rancher/k3s/agent/images/ before running install.sh. Then use:

```bash
INSTALL_K3S_SKIP_DOWNLOAD=true INSTALL_K3S_AIRGAP_IMAGES=true ./install.sh
```

## 5. FailedCreatePodSandBox with error about config.toml not found

### Symptom
Pod fails to start with an event similar to:

### Cause
K3s containerd configuration is not properly initialized.

### Solution
Restart K3s – it will regenerate the configuration:

```bash
sudo systemctl restart k3s
```

If the problem persists, check that the /var/lib/rancher/k3s/agent/etc/containerd/ directory is writable.


