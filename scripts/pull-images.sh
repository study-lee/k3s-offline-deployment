#!/bin/bash
set -e
IMAGES_LIST="images-list.txt"
mkdir -p images
while IFS= read -r img; do
    echo "Pulling $img"
    docker pull "$img"
    tar_name=$(echo "$img" | tr '/' '_' | tr ':' '_').tar
    docker save "$img" -o "images/$tar_name"
    echo "Saved to images/$tar_name"
done < "$IMAGES_LIST"
