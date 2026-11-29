# Run from the repository root in an x64 Visual Studio developer PowerShell.
# Tcl and Tcllib source trees must be at _ci/tcl and _ci/tcllib.
$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$prefix = Join-Path $root '_ci/runtime'
function Invoke-Nmake {
    & nmake /nologo /f makefile.vc @args
    if ($LASTEXITCODE -ne 0) { throw "nmake failed with exit code $LASTEXITCODE" }
}
if ($env:RUNTIME_CACHE_HIT -eq 'true') {
    Write-Host "Using cached Tcl runtime"
} else {
    Push-Location _ci/tcl/win
    try {
        Invoke-Nmake "INSTALLDIR=$prefix" release
        Invoke-Nmake "INSTALLDIR=$prefix" install
    } finally { Pop-Location }
}

$out = Join-Path $root '_ci/spicegentcl-build'
$env:Path = "$prefix\bin;" + $env:Path
$paths = @($root)
foreach ($dep in 'argparse','rbc','tclmeasure','tclsimrawreader','ngspicetclbridge') {
    $pkg = (Get-Content "$root/_ci/$dep/package-dir.txt" -Raw).Trim()
    $paths += "$root/_ci/$dep/lib/$pkg"
}
$paths += "$root/_ci/tcllib/modules"
$env:TCLLIBPATH = ($paths | ForEach-Object { '{' + $_.Replace('\','/') + '}' }) -join ' '
$buildArgs = @("INSTALLDIR=$prefix", "TCLDIR=$prefix", "OUT_DIR=$out")
$env:SPICEGENTCL_CI = '1'
$env:NGSPICE_DLL = "$root/_ci/ngspice/bin"
$env:NGSPICE_CODEMODEL_DIR = "$root/_ci/ngspice/lib/ngspice"
$env:SPICE_SCRIPTS = "$root/_ci/ngspice/share/ngspice/scripts"
$env:Path = "$root\_ci\ngspice\bin;" + $env:Path
foreach ($sim in 'xyce','ltspice') {
    $relative = (Get-Content "$root/_ci/$sim/executable.txt" -Raw).Trim()
    $exe = Join-Path "$root/_ci/$sim" $relative
    $env:Path = (Split-Path $exe) + ';' + $env:Path
}
Push-Location win
try { Invoke-Nmake @buildArgs } finally { Pop-Location }
Push-Location $out
try {
    & "$prefix/bin/tclsh91.exe" "$root/.github/scripts/preflight.tcl" 2>&1 | Tee-Object preflight.log
    if ($LASTEXITCODE -ne 0) { throw 'Simulator preflight failed' }
} finally { Pop-Location }
Push-Location win
try {
    Invoke-Nmake @buildArgs test 2>&1 | Tee-Object "$out/tcltest.log"
    & python "$root/.github/scripts/check-tests.py" "$out/tcltest.log"
    if ($LASTEXITCODE -ne 0) { throw 'MSVC tests did not run successfully' }
} finally { Pop-Location }
if ($env:MAKE_DIST -ne 'true') { return }
Push-Location win
try { Invoke-Nmake @buildArgs "DIST_ROOT=$root\_ci\dist" dist-zip } finally { Pop-Location }

$archive = Get-Item "$root/_ci/dist/*.zip"
New-Item -ItemType Directory -Force "$root/_ci/package" | Out-Null
Copy-Item $archive.FullName "$root/_ci/package/$($archive.BaseName)-windows-msvc.zip"
