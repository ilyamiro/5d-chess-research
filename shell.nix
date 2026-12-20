# Development and experiment shell for 5D Chess piece valuation research.
# Provides Rust (Kairos), C++23/CMake (ftxi, Fractal), PDF utilities, and the
# Python analytics, regression, and PyTorch stack.
{ pkgs ? import <nixpkgs> { } }:

let
  python = pkgs.python3.withPackages (p: with p; [
    numpy
    scipy
    pandas
    pyarrow
    statsmodels
    scikit-learn
    matplotlib
    seaborn
    pytest
    pybind11
    pymupdf
    python-docx
    tqdm
    torch
  ]);
in
pkgs.mkShell {
  name = "5d-chess-research";

  packages = with pkgs; [
    # Rust toolchain (Kairos / 5d-chess-engine)
    rustc
    cargo
    clippy
    rustfmt

    # C++23 toolchain (ftxi/5dchess_engine, Fractal)
    gcc
    cmake
    ninja
    pkg-config

    # Document and PDF utilities
    pandoc
    poppler-utils

    # Python scientific, statistical, and ML stack
    python
  ];

  shellHook = ''
    export ROOT_DIR="$PWD"
    if [ -d "$ROOT_DIR/repos/5d-chess-engine/target/release" ]; then
      export PATH="$ROOT_DIR/repos/5d-chess-engine/target/release:$PATH"
    fi
    if [ -d "$ROOT_DIR/repos/5dchess_engine/build" ]; then
      export PATH="$ROOT_DIR/repos/5dchess_engine/build:$PATH"
      export PYTHONPATH="$ROOT_DIR/repos/5dchess_engine/build''${PYTHONPATH:+:$PYTHONPATH}"
    fi
  '';
}
