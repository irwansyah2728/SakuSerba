# Build, push ke GitHub, lalu buat rilis. Jalankan: powershell -ExecutionPolicy Bypass -File .\rilis.ps1
function Cek { if ($LASTEXITCODE -ne 0) { Write-Host "Gagal, lihat pesan di atas."; exit 1 } }

$v = ((Select-String '^version:' pubspec.yaml).Line -split '[ +]')[1]
$apk = "SakuSerba-v$v.apk"
if (Test-Path $apk) { Remove-Item $apk }
powershell -ExecutionPolicy Bypass -File .\build.ps1
Cek

foreach ($baris in "*.apk", "laporan.txt", "*.jks", "key.properties") {
  if (-not (Select-String -Path .gitignore -SimpleMatch $baris -Quiet)) { Add-Content .gitignore "`n$baris" }
}
if (-not (Test-Path .git)) { git init -b main; Cek }
git add -A
git commit -m "Rilis v$v"
git remote get-url origin | Out-Null
if ($LASTEXITCODE -ne 0) {
  gh repo create irwansyah2728/SakuSerba --public --source . --remote origin
  Cek
}
git push -u origin HEAD
Cek
Copy-Item $apk SakuSerba.apk -Force
gh release create "v$v" $apk SakuSerba.apk --title "v$v" --notes-file CATATAN_UPDATE.txt
Cek
Write-Host "Rilis v$v selesai."
