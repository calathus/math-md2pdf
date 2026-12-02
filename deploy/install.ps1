# Run on Windows after installing Python, Pandoc and MiKTeX or TeX Live.
$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$Venv = Join-Path $env:LOCALAPPDATA 'math-md2pdf\venv'
foreach ($tool in @('python', 'pandoc', 'xelatex')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { throw "Missing $tool. See README.md." }
}
python -m venv $Venv
if ($LASTEXITCODE -ne 0) { throw 'Virtual environment creation failed.' }
& (Join-Path $Venv 'Scripts\python.exe') -m pip install $Root
if ($LASTEXITCODE -ne 0) { throw 'Installation failed.' }
Write-Host "Installed at $Venv\Scripts"
Write-Host 'Add this folder to your user PATH, or invoke the executable using its full path.'
