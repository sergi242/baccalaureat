<#
 Build the APK, connect the phone over Wi-Fi debugging, install and launch.
 Run from anywhere:   powershell -ExecutionPolicy Bypass -File tools\deploy-phone.ps1
 Options:  -Api https://api.umoja.click   -SkipPull   -SkipBuild   -Logs
#>
param(
  [string]$Api = "https://api.umoja.click",
  [switch]$SkipPull,
  [switch]$SkipBuild,
  [switch]$Logs
)
$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$appDir = Join-Path $repo "app"
$package = "com.petitbac.petit_bac"

# --- adb: one single copy (two versions fight each other otherwise) --------
$adb = @(
  "$env:ANDROID_HOME\platform-tools\adb.exe",
  "$env:ANDROID_SDK_ROOT\platform-tools\adb.exe",
  "C:\dev\android-sdk\platform-tools\adb.exe",
  "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $adb) { $adb = (Get-Command adb -ErrorAction SilentlyContinue).Source }
if (-not $adb) { throw "adb not found. Install Android SDK Platform-Tools." }
Write-Host "adb: $adb" -ForegroundColor DarkGray

# --- 1. code ----------------------------------------------------------------
if (-not $SkipPull) {
  Write-Host "`n== git pull" -ForegroundColor Cyan
  git -C $repo pull origin claude/cool-darwin-xtyb99
}

# --- 2. build ---------------------------------------------------------------
$apk = Join-Path $appDir "build\app\outputs\flutter-apk\app-release.apk"
if (-not $SkipBuild) {
  Write-Host "`n== flutter build apk" -ForegroundColor Cyan
  Push-Location $appDir
  try {
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed" }
    flutter build apk --release --dart-define=API_URL=$Api
    if ($LASTEXITCODE -ne 0) { throw "flutter build failed" }
  } finally { Pop-Location }
}
if (-not (Test-Path $apk)) { throw "APK not found: $apk" }

# --- 3. phone over Wi-Fi ------------------------------------------------------
function Get-Devices {
  # Serial numbers of the connected phones (the same phone can be listed twice).
  (& $adb devices) | Select-Object -Skip 1 |
    Where-Object { $_ -match "\sdevice$" } |
    ForEach-Object { ($_ -split "\s+")[0] }
}
Write-Host "`n== phone" -ForegroundColor Cyan
& $adb kill-server | Out-Null
& $adb start-server | Out-Null
if (-not (Get-Devices)) {
  Write-Host @"
Phone and PC on the same Wi-Fi. On the phone:
  Developer options > Wireless debugging (on)
"@
  $pair = Read-Host "Pairing: tap 'Pair device with pairing code', then type IP:PORT shown (Enter to skip if already paired)"
  if ($pair) {
    $code = Read-Host "6-digit pairing code"
    & $adb pair $pair $code
  }
  $conn = Read-Host "Connection: IP:PORT shown on the main Wireless debugging screen"
  & $adb connect $conn
}
if (-not (Get-Devices)) { throw "No phone connected. Check Wireless debugging and the Wi-Fi." }
# One phone only: prefer the IP:PORT entry, otherwise the first one.
$all = @(Get-Devices)
$serial = ($all | Where-Object { $_ -match "^\d+\.\d+\.\d+\.\d+:\d+$" } | Select-Object -First 1)
if (-not $serial) { $serial = $all[0] }
Write-Host "device: $serial" -ForegroundColor Green

# --- 4. install and launch ----------------------------------------------------
Write-Host "`n== install" -ForegroundColor Cyan
& $adb -s $serial install -r $apk
if ($LASTEXITCODE -ne 0) { throw "install failed" }
& $adb -s $serial shell monkey -p $package -c android.intent.category.LAUNCHER 1 | Out-Null
Write-Host "`nInstalled and launched." -ForegroundColor Green

if ($Logs) {
  Write-Host "`n== logs (Ctrl+C to stop)" -ForegroundColor Cyan
  & $adb -s $serial logcat -c
  & $adb -s $serial logcat -s flutter AndroidRuntime
}
