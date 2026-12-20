#!/usr/bin/env bash
# Build data/position_features/phantom_check*.so against the prebuilt ftxi libraries (run in nix-shell).
set -euo pipefail
cd "$(dirname "$0")/.."
E=repos/5dchess_engine
mkdir -p data/position_features
g++ -std=c++23 -O3 -DNDEBUG -fPIC -shared -flto=auto -fvisibility=hidden \
  -fconstexpr-depth=1000000 -fconstexpr-ops-limit=100000000 \
  -I$E/src -I$E/src/core -I$E/src/client -I$E/src/engine -I$E/src/misc -I$E/extern/pybind11/include \
  $(python3-config --includes) scripts/phantom_check.cpp \
  $E/build/lib5dchess_client.a $E/build/lib5dchess_core.a \
  -o data/position_features/phantom_check$(python3-config --extension-suffix)
