#!/bin/bash
set -e
TAR_DIR="${1:-./images}"
if [ ! -d "$TAR_DIR" ]; then
    echo "Error: Directory $TAR_DIR not found. Pass the path to the directory containing .tar files."
    exit 1
fi
for tar in "$TAR_DIR"/*.tar; do
    echo "Importing $tar"
    sudo k3s ctr image import "$tar"
done
