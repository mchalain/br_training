#!/bin/bash

DOCKERDIR=$(dirname $0)

BR_VERSION=${BR_VERSION:-2025.11.3}
IMAGE_NAME="buildroot-builder:${BR_VERSION}"

BR_DEFCONFIG="${1:-${BR_DEFCONFIG}}"

echo "=== Project configuration ==="
echo "BR_DEFCONFIG: ${BR_DEFCONFIG}"
echo "BR_VERSION: ${BR_VERSION}"
echo "BR_DL: ${BR_DL}"
echo "Docker Image: ${IMAGE_NAME}"
echo
echo "=== Building Docker image ==="
docker build \
    --build-arg BR_DEFCONFIG="$BR_DEFCONFIG" \
    --build-arg BR_VERSION="${BR_VERSION}" \
    -t "$IMAGE_NAME" \
    ${DOCKERDIR}

docker run --entrypoint /usr/bin/bash -it \
    -v "$BR_DL:/mnt/buildroot-dl" \
    -v "$PWD:/home/builder/br_system" \
    "$IMAGE_NAME"
