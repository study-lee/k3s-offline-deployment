# Offline Image Import Guide
 
This document describes how to prepare container images on an internet-connected machine and import them into an air-gapped K3s cluster.

## Prerequisites

- Docker installed on the **online** machine
- A list of required images (see `scripts/images-list.txt`)
- A USB drive or shared folder to transfer `.tar` files

## Steps

### 1. Pull and save images on the online machine

```bash
cd k3s-offline-deployment
./scripts/pull-images.sh
```
The script will:
- Read `scripts/images-list.txt`
- For each image,run `docker pull`
- Save each image as a `.tar` file inside the `images/` directory (created automatically)

### 2. Transfer the .tar files to the offline server

Copy the entire images/ folder (or the individual .tar files) to the offline server using a USB drive,SCP,or shared folder.

### 3. Import images into K3s (on the offline server)

On the offline server,run:

```bash
cd k3s-offline-deployment
./scripts/import-images.sh /path/to/images # if images are not in ./images
```

Or place the images/ folder in the project root and simply run:

```bash
./scripts/import-images.sh
```

The script uses sudo k3s ctr image import to load ever .tar file into containerd (K3s container runtime).

### 4. Verify imported images

```bash
sudo k3s ctr image list | grep -E "rancher|myapp|mysql|redis"
```

## Notes

The pull-images.sh script requires Docker to be installed and running.
For large images,ensure enough disk space on both machines.
If you need to add more images,simply edit scripts/images-list.txt and rerun the pull script.

