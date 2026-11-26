#!/usr/bin/env bash
# Recreate all Conda environments from envs/*.yml
set -Eeuo pipefail

for YML in envs/*.yml; do
    echo "Creating Conda environment from $YML..."
    conda env create -f "$YML" || conda env update -f "$YML" --prune
done
