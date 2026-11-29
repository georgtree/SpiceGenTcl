#!/usr/bin/env bash
set -euo pipefail
root=$PWD
stage=${1:?trilinos or xyce}
manifest="$root/.github/scripts/simulators.json"
commit() { python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))[sys.argv[2]]["commit"])' "$manifest" "$1"; }
checkout() {
    local name=$1 url=$2 sha=$3
    if [[ ! -d _ci/$name-src/.git ]]; then git init "_ci/$name-src"; fi
    git -C "_ci/$name-src" fetch --depth 1 "$url" "$sha"
    git -C "_ci/$name-src" checkout --detach FETCH_HEAD
    test "$(git -C "_ci/$name-src" rev-parse HEAD)" = "$sha"
}
checkout xyce https://github.com/Xyce/Xyce.git "$(commit xyce)"
if [[ $stage == trilinos ]]; then
    # Ubuntu 24.04's SuiteSparse predates Xyce 7.10's documented baseline.
    # Only AMD and SuiteSparse_config are needed, and share the Trilinos cache.
    checkout suitesparse https://github.com/DrTimothyAldenDavis/SuiteSparse.git "$(commit suitesparse)"
    cmake -S _ci/suitesparse-src -B _ci/suitesparse-build -G Ninja \
        -DCMAKE_INSTALL_PREFIX="$root/_ci/trilinos" -DCMAKE_INSTALL_LIBDIR=lib \
        -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON \
        -DCMAKE_INSTALL_RPATH="$root/_ci/trilinos/lib" \
        '-DSUITESPARSE_ENABLE_PROJECTS=suitesparse_config;amd'
    cmake --build _ci/suitesparse-build --parallel 2
    cmake --install _ci/suitesparse-build
    checkout trilinos https://github.com/trilinos/Trilinos.git "$(commit trilinos)"
    cmake -S _ci/trilinos-src -B _ci/trilinos-build -G Ninja \
        -C "$root/_ci/xyce-src/cmake/trilinos/trilinos-base.cmake" \
        -DCMAKE_INSTALL_PREFIX="$root/_ci/trilinos" -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_STANDARD=17 \
        -DTPL_ENABLE_MPI=OFF -DTrilinos_ENABLE_Fortran=OFF \
        -DAMD_INCLUDE_DIRS="$root/_ci/trilinos/include/suitesparse" \
        -DAMD_LIBRARY_DIRS="$root/_ci/trilinos/lib"
    cmake --build _ci/trilinos-build --parallel 2
    cmake --install _ci/trilinos-build
elif [[ $stage == xyce ]]; then
    cmake -S _ci/xyce-src -B _ci/xyce-build -G Ninja \
        -DCMAKE_INSTALL_PREFIX="$root/_ci/xyce" -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_STANDARD=17 \
        -DTrilinos_ROOT="$root/_ci/trilinos" -DXyce_USE_FFT=ON -DXyce_USE_FFTW=ON
    cmake --build _ci/xyce-build --parallel 2
    cmake --install _ci/xyce-build
    _ci/xyce/bin/Xyce -v
else
    echo "Unknown build stage: $stage" >&2; exit 1
fi
