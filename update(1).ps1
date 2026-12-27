# Pasang patch dari D:\dwonload lalu rilis.
# Jalankan: powershell -ExecutionPolicy Bypass -File .\update.ps1
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
if (-not (Test-Path pubspec.yaml)) { Write-Host "Taruh update.ps1 di folder proyek."; exit 1 }

$patch = @(Get-ChildItem "D:\dwonload\sakuserba-patch*.zip" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime)
if ($patch.Count -eq 0) { Write-Host "Tidak ada sakuserba-patch*.zip di D:\dwonload"; exit 1 }

# cadangan kode sebelum ditimpa
$cadangan = "D:\dwonload\cadangan\" + (Get-Date -Format "yyyyMMdd-HHmmss")
New-Item -ItemType Directory -Force $cadangan | Out-Null
Copy-Item lib, pubspec.yaml, CATATAN_UPDATE.txt $cadangan -Recurse -Force

foreach ($p in $patch) {
  Write-Host "Memasang $($p.Name)"
  Expand-Archive -LiteralPath $p.FullName -DestinationPath $PSScriptRoot -Force
}

$ErrorActionPreference = "Continue"
powershell -ExecutionPolicy Bypass -File .\rilis.ps1
if ($LASTEXITCODE -ne 0) { Write-Host "Rilis gagal. Patch tidak dipindah. Cadangan: $cadangan"; exit 1 }

New-Item -ItemType Directory -Force D:\dwonload\terpasang | Out-Null
$patch | Move-Item -Destination D:\dwonload\terpasang\ -Force
Write-Host "Update selesai."
