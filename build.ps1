# Jalankan di folder ini: powershell -ExecutionPolicy Bypass -File .\build.ps1
function Cek { if ($LASTEXITCODE -ne 0) { Write-Host "Gagal, lihat pesan di atas atau laporan.txt."; exit 1 } }

$v = ((Select-String '^version:' pubspec.yaml).Line -split '[ +]')[1]
$font = "assets\fonts\PlusJakartaSans.ttf"
if (-not (Test-Path $font)) {
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $url = "https://raw.githubusercontent.com/google/fonts/main/ofl/plusjakartasans/PlusJakartaSans%5Bwght%5D.ttf"
  try { Invoke-WebRequest -Uri $url -OutFile $font -UseBasicParsing -ErrorAction Stop }
  catch { Write-Host "Font gagal diunduh. Cek internet, lalu ulangi."; exit 1 }
}

flutter create --project-name saku_serba --platforms android .
Cek

# fitur yang sudah dihapus
Remove-Item lib\fitur\skor.dart, lib\fitur\tod.dart, lib\widget_bersama.dart, lib\fitur\semua_fitur.dart -ErrorAction SilentlyContinue

$g = "android\gradle.properties"
if (-not (Select-String -Path $g -Pattern "kotlin.incremental" -Quiet)) {
  Add-Content $g "`nkotlin.incremental=false"
}
$m = "android\app\src\main\AndroidManifest.xml"
(Get-Content $m) -replace 'android:label="saku_serba"','android:label="SakuSerba"' | Set-Content $m
if (-not (Select-String -Path $m -Pattern "android.permission.INTERNET" -Quiet)) {
  (Get-Content $m) -replace '<application', "<uses-permission android:name=`"android.permission.INTERNET`"/>`n    <application" | Set-Content $m
}
if (-not (Select-String -Path $m -Pattern "REQUEST_INSTALL_PACKAGES" -Quiet)) {
  (Get-Content $m) -replace '<application', "<uses-permission android:name=`"android.permission.REQUEST_INSTALL_PACKAGES`"/>`n    <application" | Set-Content $m
}
if (-not (Select-String -Path $m -Pattern "REQUEST_INSTALL_PACKAGES" -Quiet)) { Write-Host "Izin instal gagal ditambahkan."; exit 1 }
if (-not (Select-String -Path $m -Pattern "android.permission.CAMERA" -Quiet)) {
  (Get-Content $m) -replace '<application', "<uses-permission android:name=`"android.permission.CAMERA`"/>`n    <application" | Set-Content $m
}

# desugaring, dibutuhkan paket notifikasi
$gk = "android\app\build.gradle.kts"
if (-not (Test-Path $gk)) { Write-Host "File $gk tidak ditemukan."; exit 1 }
if (-not (Select-String -Path $gk -Pattern "desugar_jdk_libs" -Quiet)) {
  Add-Content $gk @"

android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
"@
}
if (-not (Select-String -Path $m -Pattern "RECORD_AUDIO" -Quiet)) {
  (Get-Content $m) -replace '<application', "<uses-permission android:name=`"android.permission.RECORD_AUDIO`"/>`n    <application" | Set-Content $m
}
if (-not (Select-String -Path $m -Pattern "RECEIVE_BOOT_COMPLETED" -Quiet)) {
  (Get-Content $m) -replace '<application', "<uses-permission android:name=`"android.permission.POST_NOTIFICATIONS`"/>`n    <uses-permission android:name=`"android.permission.RECEIVE_BOOT_COMPLETED`"/>`n    <application" | Set-Content $m
}
if (-not (Select-String -Path $m -Pattern "ScheduledNotificationReceiver" -Quiet)) {
  $r = @"
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
    </application>
"@
  (Get-Content $m) -replace '</application>', $r | Set-Content $m
}
if (-not (Select-String -Path $m -Pattern "android.speech.RecognitionService" -Quiet)) {
  (Get-Content $m) -replace '</manifest>', "    <queries><intent><action android:name=`"android.speech.RecognitionService`"/></intent></queries>`n</manifest>" | Set-Content $m
}

# alarm: izin jam tepat dan tombol Matikan
foreach ($izin in 'android.permission.USE_EXACT_ALARM"', 'android.permission.SCHEDULE_EXACT_ALARM" android:maxSdkVersion="32"', 'android.permission.VIBRATE"') {
  $nama = $izin.Split('"')[0]
  if (-not (Select-String -Path $m -SimpleMatch "$nama`"" -Quiet)) {
    (Get-Content $m) -replace '<application', "<uses-permission android:name=`"$izin/>`n    <application" | Set-Content $m
  }
}
if (-not (Select-String -Path $m -Pattern "ActionBroadcastReceiver" -Quiet)) {
  (Get-Content $m) -replace '</application>', "    <receiver android:exported=`"false`" android:name=`"com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver`" />`n    </application>" | Set-Content $m
}

"Laporan pengujian SakuSerba v$v" | Out-File laporan.txt
flutter pub get | Tee-Object -FilePath laporan.txt -Append
Cek
flutter pub add dev:flutter_lints | Tee-Object -FilePath laporan.txt -Append
Cek
flutter analyze --no-fatal-infos | Tee-Object -FilePath laporan.txt -Append
Cek
flutter test | Tee-Object -FilePath laporan.txt -Append
Cek
flutter build apk --release | Tee-Object -FilePath laporan.txt -Append
Cek
Copy-Item build\app\outputs\flutter-apk\app-release.apk "SakuSerba-v$v.apk" -Force
Write-Host "Selesai: SakuSerba-v$v.apk"
