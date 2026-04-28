# Offline K3s Installation Guide

This guide explains how to install k3s on a server without internet access,using pre-downloaded binaries and images.

## Prerequisites

- A Linux server (Ubuntu 20.04/22.04)
- `k3s` binary and installation script already downloaded on an online machine
- All required container images already imported (see [image-import.md](image-import.md))

## Download K3s binaries online

On an internet-connected machine, download the latest stable K3s binary and the installation script:

```bash
curl -LO https://github.com/k3s-io/k3s/releases/latest/download/k3s
curl -LO https://get.k3s.io
```

Make the binary executable and transfer both files (plus the installation script)to the offline server.

## Offline Installation Steps

### 1. Place files

Copy k3s and install.sh to the offline server,e.g., to /root/k3s-setup/ 

### 2. Make binary executable

```bash
chmod +x k3s
```

### 3. Run the installation script with skip download

```bash
INSTALL_K3S_SKIP_DOWNLOAD=true ./install.sh
```

The script will use the local k3s binary and skip external network calls.

### 4. Verify K3s service

```bash
sudo systemctl status k3s
```

### 5. Check cluster state

```bash
kubectl get nodes
```

## Customizing the Pause Image

if your offline environment uses a custom pause image (e.g., registry.cn-hangzhou.aliyuncs.com/google_containers/pause:3.6),you can set it before installation:

```bash
INSTALL_K3S_SKIP_DOWNLOAD=true INSTALL_K3S_PAUSE_IMAGE=your-custom-pause-image:tag ./install.sh
```

Or edit the K3s service drop-in later (see troubleshooting.md)

## Post-Installation

After K3s starts,you can verify that all system pods are running:

```bash
kubectl get pods -n kube-system
```

If some pods are stuck in ImagePullBackOff, it means images are missing. Import them using import-images.sh

