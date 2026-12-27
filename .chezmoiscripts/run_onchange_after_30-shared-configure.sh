#!/usr/bin/env bash

set -euo pipefail

yazi_pkgs=(
  "yazi-rs/plugins:full-border"
)

echo "Start installing yazi packages..."

for package in "${yazi_pkgs[@]}"; do
  if ya pkg list | grep -q "$package"; then
    echo "Package already installed: $package"
  else
    ya pkg add "$package"
  fi
done

echo "Finished installing yazi packages..."
