# Everything CI's `verify` job checks before its smoke tests, as one command
# (`just verify`; agentic-instructions docs/desktop-app-standard.md, section 4).
#
# Scratch-safe by construction: it sets MODLIST_LAUNCHER_SCRATCH=1, the
# network offline, secrets in memory and a throwaway data folder in a fresh
# folder in the temp folder, and names no Steam (scratch then has none), so
# nothing it runs can reach the installed launcher's data, the real Steam or
# the network. -Fresh first clears any MODLIST_LAUNCHER_* variables this
# shell already had (`just verify-scratch`).
#
#   ./scripts/verify.ps1 [-Fresh]
param([switch]$Fresh)

$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

if ($Fresh) {
    Get-ChildItem Env: | Where-Object Name -like 'MODLIST_LAUNCHER_*' | ForEach-Object { Remove-Item "Env:$($_.Name)" }
}

$scratch = Join-Path ([IO.Path]::GetTempPath()) "modlist-verify-$PID"
$env:MODLIST_LAUNCHER_SCRATCH = '1'
$env:MODLIST_LAUNCHER_NETWORK = 'offline'
$env:MODLIST_LAUNCHER_SECRETS = 'memory'
if (-not $env:MODLIST_LAUNCHER_DATA_DIR) {
    $env:MODLIST_LAUNCHER_DATA_DIR = Join-Path $scratch 'data'
    New-Item -ItemType Directory -Force $env:MODLIST_LAUNCHER_DATA_DIR | Out-Null
}

function Step($name, [scriptblock]$run) {
    "== $name"
    & $run
    if ($LASTEXITCODE) { throw "$name failed (exit $LASTEXITCODE)" }
}

try {
    Step 'Format' { cargo fmt --all -- --check }
    Step 'Clippy' { cargo clippy --workspace --all-targets --locked -- -D warnings }
    Step 'Test' { cargo test --workspace --locked }
    Step 'Release check' { & (Join-Path $PSScriptRoot 'release-check.ps1') }
    Step 'Release build' { cargo build --release --locked -p modlist-launcher }
} finally {
    Remove-Item -Recurse -Force $scratch -ErrorAction SilentlyContinue
}
"verify passed"
