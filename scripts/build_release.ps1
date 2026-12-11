<#
.SYNOPSIS
  Builds a signed, obfuscated Android App Bundle (.aab) for Google Play.

.DESCRIPTION
  1. Checks that android/key.properties exists (release signing).
  2. flutter pub get -> analyze -> test (stops on the first failure).
  3. flutter build appbundle --release with Dart obfuscation.
     Symbol maps go to build/symbols - keep them to de-obfuscate crash traces.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/build_release.ps1
#>
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

function Invoke-Step([string]$Title, [scriptblock]$Command) {
    Write-Host "`n==> $Title" -ForegroundColor Cyan
    & $Command
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: $Title (exit $LASTEXITCODE)" -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

if (-not (Test-Path 'android/key.properties')) {
    Write-Host 'android/key.properties not found.' -ForegroundColor Red
    Write-Host 'Copy android/key.properties.example to android/key.properties and fill in your upload keystore.'
    exit 1
}

Invoke-Step 'Flutter version'  { flutter --version }
Invoke-Step 'Get packages'     { flutter pub get }
Invoke-Step 'Static analysis'  { flutter analyze }
Invoke-Step 'Unit & widget tests' { flutter test }
Invoke-Step 'Build App Bundle' {
    flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
}

Write-Host "`nDone." -ForegroundColor Green
Write-Host 'AAB:     build/app/outputs/bundle/release/app-release.aab'
Write-Host 'Symbols: build/symbols (upload/keep for crash de-obfuscation)'
