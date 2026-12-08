#!/bin/sh
set -eu

: "${MAKO_IMAGE:?Set MAKO_IMAGE to the Mako image published by build-binaries.yml}"
VERSION=$(cat VERSION_BUILD)
docker build \
    --build-arg MAKO_IMAGE="$MAKO_IMAGE" \
    -t hub.rykovanov.com/internal/ubuntu-build:$VERSION .
docker push hub.rykovanov.com/internal/ubuntu-build:$VERSION
