#!/usr/bin/env bash
set -e

cd -- "$(dirname -- "$0")"

docker build -t bios611-final-project .
docker run --rm \
  -e USERID="$(id -u)" -e GROUPID="$(id -g)" \
  -p 127.0.0.1:8787:8787 \
  -v "$PWD:/home/rstudio/work" \
  bios611-final-project
