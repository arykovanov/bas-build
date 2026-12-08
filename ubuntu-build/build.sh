#!/bin/sh
set -eu

: "${MAKO_IMAGE:?Set MAKO_IMAGE to the Mako image published by build-mako.yml}"
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
VERSION=$(cat "$script_dir/../VERSION_BUILD")
docker build \
    --build-arg MAKO_IMAGE="$MAKO_IMAGE" \
    -t hub.rykovanov.com/internal/ubuntu-build:$VERSION "$script_dir"
docker push hub.rykovanov.com/internal/ubuntu-build:$VERSION
