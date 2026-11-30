#!/usr/bin/env bash
set -euo pipefail
python3 .github/scripts/download-simulator.py ltspice _ci/installers/ltspice.msi
mkdir -p _ci/ltspice
# Extract the MSI directly: Wine's installer can hang on first-run setup.
# Wine is needed only to run LTspice, under the test runner's X display.
msiextract -C _ci/ltspice _ci/installers/ltspice.msi
python3 - <<'PY'
from pathlib import Path
root=Path('_ci/ltspice')
# The MSI's Directory table uses APPDIR:. for the application directory.
# msiextract retains that spelling; ':' is not valid in a Wine Windows path.
appdir=root/'APPDIR:.'
if appdir.is_dir():
    appdir.rename(root/'app')
exe, = (p for p in root.rglob('*') if p.name.lower()=='ltspice.exe')
(root/'executable.txt').write_text(str(exe.relative_to(root)))
PY
