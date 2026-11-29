param([ValidateSet('xyce','ltspice')][string]$Name)
$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$dest = Join-Path $root "_ci/$Name"
New-Item -ItemType Directory -Force $dest | Out-Null
function Wait-Installer($program, $arguments) {
    $p = Start-Process -FilePath $program -ArgumentList $arguments -PassThru
    if (-not $p.WaitForExit(180000)) { $p.Kill(); throw "$Name installer timed out" }
    if ($p.ExitCode -notin @(0,3010)) { throw "$Name installer failed: $($p.ExitCode)" }
}
if ($Name -eq 'xyce') {
    python .github/scripts/download-simulator.py xyce _ci/installers/xyce.zip
    if ($LASTEXITCODE) { throw 'Xyce download failed' }
    Expand-Archive -Force _ci/installers/xyce.zip _ci/installers/xyce
    $installer = @(Get-ChildItem _ci/installers/xyce -Recurse -Filter *.exe)
    if ($installer.Count -ne 1) { throw 'Expected one Xyce NSIS installer' }
    Wait-Installer $installer[0].FullName "/S /D=$dest"
    $exe = @(Get-ChildItem $dest -Recurse -Filter Xyce.exe)
} else {
    python .github/scripts/download-simulator.py ltspice _ci/installers/ltspice.msi
    if ($LASTEXITCODE) { throw 'LTspice download failed' }
    $msi = Join-Path $root '_ci/installers/ltspice.msi'
    Wait-Installer msiexec.exe "/a `"$msi`" /qn TARGETDIR=`"$dest`""
    $exe = @(Get-ChildItem $dest -Recurse -Filter LTspice.exe)
}
if ($exe.Count -ne 1) { throw "Expected one $Name executable" }
[IO.File]::WriteAllText((Join-Path $dest 'executable.txt'), [IO.Path]::GetRelativePath($dest, $exe[0].FullName))
