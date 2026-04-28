# k3s Offline Deployment Guide

This repository documents the complete process of deploying a K3s cluster in an air-gapped (offline) environment, including manual image loading, cluster configuration, and sample application deployment.

## Purpose

When the network is restricted (e.g., no access to Docker Hub or GitHub), standard 'k3s' installation fails due to image pull errors. This guide provides step-by-step instructions and scripts to:

- Download necessary container images on an internet-connected machine
- Transfer them to the target offline server
- Install K3s without internet access
- Load images into containerd (K3s runtime)
- Deploy a sample Flask application with MySQL and Redis

## Prerequisites

- One or more servers (Linux, Ubuntu 20.04/22.04) with **no internet access** (or limited)
- A temporary internet-connected machine (e.g., your local PC) to download images
- USB drive or shared folder to transfer files

## Required Images

List of images used in this guide (see `scripts/images-list.txt`):

- `rancher/klipper-helm:v0.9.14-build20260309`
- `rancher/mirrored-pause:3.6`
- `rancher/mirrored-coredns-coredns:1.14.2`
- `rancher/local-path-provisioner:v0.0.35`
- `myapp-flask:latest`
- `mysql:8.0`
- `redis:alpine`
- (plus any other images you need)

## File
```text
.
├── docs
│   ├── image-import.md
│   ├── k3s-install.md
│   └── troubleshooting.md
├── manifests
│   ├── my-flask-deployment.yaml
│   └── my-flask-service.yaml
├── README.md
└── scripts
    ├── images-list.txt
    ├── import-images.sh
    └── pull-images.sh
```

## Quick Offline Installation Steps

1. **On the online machine** - Pull and save images:

```bash
./scripts/pull-images.sh
```

This script will pull all images from the list and save them as .tar files.

2. Transfer the .tar files and the scripts/import-images.sh to the offline server.

3. On the offline server - Load images into containerd:

```bash
./scripts/import-images.sh
```

4. Install K3s (offline) - use the pre-downloaded binaries (see docs/K3s-install.md).

```bash
#Example: install K3s with custom pause image
INSTALL_K3S_SKIP_DOWNLOAD=true ./install.sh
```

5. Verify the cluster:

```bash
k3s kubectl get nodes
```

6. Deploy sample application:

```bash
k3s kubectl apply -f manifests/
```

## Common Issues

See docs/troubleshooting.md for solutions to typical errors like:
ImagePullBackoff  for pause or coredns images
FailedCreatePodSandBox due to missing sandbox image
Permissions on /var/lib/rancher/k3s/agent/etc/containerd/config.toml

## Detailed Documentation

K3s Installation
Offline Image Import
Troubleshooting

## Contributing

Feel free to open issues or PRs with improvements.

## License
MIT
