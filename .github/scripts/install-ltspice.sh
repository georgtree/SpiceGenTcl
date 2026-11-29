#!/usr/bin/env bash
set -euo pipefail
root=$PWD
export WINEPREFIX="$root/_ci/wine-prefix"
export WINEARCH=win64
export WINEDEBUG=-all
export WINEDLLOVERRIDES='mscoree,mshtml='
python3 .github/scripts/download-simulator.py ltspice _ci/installers/ltspice.msi
mkdir -p _ci/ltspice
# Administrative extraction is relocatable: no registry-dependent installation cache.
timeout 180s xvfb-run -a wine msiexec /a "$(winepath -w "$root/_ci/installers/ltspice.msi")" \
    /qn "TARGETDIR=$(winepath -w "$root/_ci/ltspice")"
timeout 60s wineserver -w
python3 - <<'PY'
from pathlib import Path
root=Path('_ci/ltspice')
exe, = (p for p in root.rglob('*') if p.name.lower()=='ltspice.exe')
(root/'executable.txt').write_text(str(exe.relative_to(root)))
PY
