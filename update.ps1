# Pakai: powershell -ExecutionPolicy Bypass -File .\update.ps1 -Catatan "Isi perubahan"
param([string]$Catatan = "")
Set-Location $PSScriptRoot
if (-not (Test-Path pubspec.yaml)) { Write-Host "Taruh update.ps1 di folder proyek."; exit 1 }
$pubspec = Join-Path $PSScriptRoot "pubspec.yaml"
$fileCatatan = Join-Path $PSScriptRoot "CATATAN_UPDATE.txt"
function VersiSekarang { ((Select-String '^version:' pubspec.yaml).Line -split '[ +]')[1] }

# pasang hanya patch yang versinya lebih baru
$awal = VersiSekarang
$patch = @(Get-ChildItem "D:\dwonload\sakuserba-patch-v*.zip" -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match 'v(\d+\.\d+\.\d+)' -and [version]$Matches[1] -gt [version]$awal } |
  Sort-Object { $null = $_.Name -match 'v(\d+\.\d+\.\d+)'; [version]$Matches[1] })

if ($patch.Count -gt 0) {
  $cadangan = "D:\dwonload\cadangan\" + (Get-Date -Format "yyyyMMdd-HHmmss")
  New-Item -ItemType Directory -Force $cadangan | Out-Null
  Copy-Item lib, pubspec.yaml, CATATAN_UPDATE.txt $cadangan -Recurse -Force
  foreach ($p in $patch) {
    Write-Host "Memasang $($p.Name)"
    Expand-Archive -LiteralPath $p.FullName -DestinationPath $PSScriptRoot -Force -ErrorAction Stop
  }
} else {
  # tanpa patch: naikkan versi kalau versi ini sudah dirilis
  gh release view "v$awal" 2>$null | Out-Null
  if ($LASTEXITCODE -eq 0) {
    $isi = [IO.File]::ReadAllText($pubspec)
    $m = [regex]::Match($isi, '(?m)^version: (\d+)\.(\d+)\.(\d+)\+(\d+)')
    $baru = "version: {0}.{1}.{2}+{3}" -f $m.Groups[1].Value, $m.Groups[2].Value,
      ([int]$m.Groups[3].Value + 1), ([int]$m.Groups[4].Value + 1)
    [IO.File]::WriteAllText($pubspec, $isi.Replace($m.Value, $baru))
    if (-not $Catatan) { $Catatan = "Perbaikan kecil" }
  }
}
if ($Catatan) { [IO.File]::WriteAllText($fileCatatan, $Catatan) }

Write-Host "Merilis v$(VersiSekarang)"
powershell -ExecutionPolicy Bypass -File .\rilis.ps1
if ($LASTEXITCODE -ne 0) { Write-Host "Rilis gagal. Perbaiki, lalu jalankan update.ps1 lagi."; exit 1 }

if ($patch.Count -gt 0) {
  New-Item -ItemType Directory -Force D:\dwonload\terpasang | Out-Null
  $patch | Move-Item -Destination D:\dwonload\terpasang\ -Force
}
Write-Host "Update selesai."
