#!/bin/bash
# Downloads only the sky130 NMOS and PMOS SPICE models (about 25 MB). Run from the repo root.
set -e
cd "$(dirname "$0")"
[ -d pdk ] || git clone -q --depth 1 --filter=blob:none --sparse \
    https://github.com/google/skywater-pdk-libs-sky130_fd_pr pdk
git -C pdk sparse-checkout set models cells/nfet_01v8 cells/pfet_01v8
echo "models ready in analog/sky130/pdk"
