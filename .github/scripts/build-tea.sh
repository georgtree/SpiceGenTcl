#!/usr/bin/env bash
set -euo pipefail
root=$PWD
prefix="$root/_ci/runtime"
platform=unix
toolchain=linux-gcc
native_path() { printf '%s' "$1"; }
if [[ ${MSYSTEM:-} == UCRT64 ]]; then
    # TCLLIBPATH is a Tcl list of native paths, not an MSYS colon-separated
    # path list. Preserve it when make's shell starts the native Tcl process.
    export MSYS2_ENV_CONV_EXCL="${MSYS2_ENV_CONV_EXCL:+$MSYS2_ENV_CONV_EXCL;}TCLLIBPATH"
    export MSYS2_ARG_CONV_EXCL="${MSYS2_ARG_CONV_EXCL:+$MSYS2_ARG_CONV_EXCL;}TCLLIBPATH="
    platform=win
    toolchain=windows-ucrt64
    native_path() { cygpath -m "$1"; }
fi
if [[ ${RUNTIME_CACHE_HIT:-false} != true ]]; then
    mkdir -p _ci/tcl-build
    cd _ci/tcl-build
    "$root/_ci/tcl/$platform/configure" --prefix="$prefix"
    make -j2
    make install
else
    echo "Using cached Tcl runtime"
fi
export PATH="$prefix/bin:$PATH"
export LD_LIBRARY_PATH="$prefix/lib:${LD_LIBRARY_PATH:-}"
build="$root/_ci/spicegentcl-build"
mkdir -p "$build"
cd "$build"
"$root/configure" --with-tcl="$prefix/lib" --prefix="$prefix" --exec-prefix="$prefix"
make -j2
# Pure Tcl package: exercise the source tree, including actual RBC vector operations.
export TCLLIBPATH="{$(native_path "$root")}"
for dep in argparse rbc tclmeasure tclsimrawreader ngspicetclbridge; do
    pkg=$(cat "$root/_ci/$dep/package-dir.txt")
    TCLLIBPATH+=" {$(native_path "$root/_ci/$dep/lib/$pkg")}"
done
TCLLIBPATH+=" {$(native_path "$root/_ci/tcllib/modules")}"
tclsh="$prefix/bin/tclsh9.1"
if [[ $platform == win ]]; then tclsh="$prefix/bin/tclsh91.exe"; fi
export SPICEGENTCL_CI=1
export SPICE_SCRIPTS="$(native_path "$root/_ci/ngspice/share/ngspice/scripts")"
export NGSPICE_CODEMODEL_DIR="$(native_path "$root/_ci/ngspice/lib/ngspice")"
export PATH="$root/_ci/ngspice/bin:$PATH"
export NGSPICE_DLL="$(native_path "$root/_ci/ngspice/lib")"
runner=()
if [[ $platform == win ]]; then
    export NGSPICE_DLL="$(native_path "$root/_ci/ngspice/bin")"
    for sim in xyce ltspice; do
        exe=$(cat "$root/_ci/$sim/executable.txt")
        exe=${exe//\\//}
        export PATH="$root/_ci/$sim/$(dirname "$exe"):$PATH"
    done
else
    export PATH="$root/_ci/xyce/bin:$PATH"
    export WINEPREFIX="$root/_ci/wine-prefix" WINEARCH=win64 WINEDEBUG=-all
    export WINEDLLOVERRIDES='mscoree,mshtml='
    export LTSPICE_PREFIX="$root/_ci/ltspice/$(cat "$root/_ci/ltspice/executable.txt")"
    runner=(xvfb-run -a timeout 1800s)
    export SPICE_BUILD_TEST_TCLCONFIG="$prefix/lib"
fi
"${runner[@]}" "$tclsh" "$(native_path "$root/.github/scripts/preflight.tcl")" 2>&1 | tee preflight.log
"${runner[@]}" make test TCLLIBPATH="$TCLLIBPATH" 2>&1 | tee "$build/tcltest.log"
python "$root/.github/scripts/check-tests.py" "$build/tcltest.log"
if [[ ${MAKE_DIST:-false} == true ]]; then
    ext=tar.gz
    target=dist
    if [[ $platform == win ]]; then ext=zip; target=dist-zip; fi
    make "$target" DOC_DIR="$root/docs" DIST_ROOT="$root/_ci/dist"
    archive=("$root"/_ci/dist/*."$ext")
    name=$(basename "${archive[0]}" ".$ext")
    mkdir -p "$root/_ci/package"
    cp "${archive[0]}" "$root/_ci/package/$name-$toolchain.$ext"
fi
