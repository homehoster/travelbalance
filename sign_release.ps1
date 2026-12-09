<#
  Baut die Release-APK und signiert sie mit dem Key aus android\key.properties.
  Aufruf:  powershell -ExecutionPolicy Bypass -File .\sign_release.ps1
#>
param(
  [string]$Props = "android\key.properties"
)
$ErrorActionPreference = "Stop"

# Projektstamm finden: ab dem Skriptordner nach oben suchen, bis pubspec.yaml liegt
$root = $PSScriptRoot
while ($root -and -not (Test-Path (Join-Path $root "pubspec.yaml"))) {
  $root = Split-Path $root -Parent
}
if (-not $root) { throw "pubspec.yaml nicht gefunden. Skript muss im Flutter-Projekt liegen." }
Set-Location $root
Write-Host "Projektstamm: $root"

# ── key.properties einlesen ────────────────────────────────────────────────
if (-not (Test-Path $Props)) { throw "Datei nicht gefunden: $Props" }

$p = @{}
Get-Content $Props | ForEach-Object {
  if ($_ -match '^\s*([^#=\s][^=]*)=(.*)$') {
    # Java-Properties-Format: "\\" -> "\" (funktioniert auch bei einfachen Backslashes)
    $p[$Matches[1].Trim()] = $Matches[2].Trim().Replace('\\', '\')
  }
}
foreach ($k in 'storeFile', 'storePassword', 'keyPassword', 'keyAlias') {
  if (-not $p[$k]) { throw "'$k' fehlt in $Props" }
}
if (-not (Test-Path $p.storeFile)) { throw "Keystore nicht gefunden: $($p.storeFile)" }

# Passwörter nur als Umgebungsvariablen an apksigner übergeben
$env:STORE_PASSWORD = $p.storePassword
$env:KEY_PASSWORD   = $p.keyPassword

# ── apksigner finden ───────────────────────────────────────────────────────
function Find-ApkSigner {
  $sdks = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT)

  # SDK-Pfad, den Flutter selbst nutzt (flutter config --android-sdk)
  try {
    $cfg = flutter config --machine 2>$null | ConvertFrom-Json
    if ($cfg.'android-sdk') { $sdks += $cfg.'android-sdk' }
  } catch {}

  # SDK-Wurzel aus PATH ableiten (...\Android-SDK\platform-tools -> ...\Android-SDK)
  foreach ($entry in ($env:PATH -split ';')) {
    if ($entry -and (Split-Path $entry -Leaf) -eq 'platform-tools') {
      $sdks += (Split-Path $entry -Parent)
    }
  }

  # Standardpfad
  $sdks += "$env:LOCALAPPDATA\Android\Sdk"

  foreach ($sdk in ($sdks | Where-Object { $_ -and (Test-Path $_) } | Select-Object -Unique)) {
    $hit = Get-ChildItem "$sdk\build-tools\*\apksigner.bat" -ErrorAction SilentlyContinue |
      Where-Object { $_.Directory.Name -match '^\d+(\.\d+)*$' } |
      Sort-Object { [version]$_.Directory.Name } | Select-Object -Last 1
    if ($hit) { return $hit.FullName }
  }

  # Zuletzt: apksigner im PATH
  $cmd = Get-Command apksigner -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }

  throw "apksigner nicht gefunden. Installiere 'Android SDK Build-Tools' im SDK Manager."
}
$apksigner = Find-ApkSigner
Write-Host "apksigner: $apksigner"

# ── Bauen ──────────────────────────────────────────────────────────────────
flutter build apk --release
if ($LASTEXITCODE -ne 0) { throw "flutter build apk fehlgeschlagen" }

$in  = "build\app\outputs\flutter-apk\app-release.apk"
$out = "build\app\outputs\flutter-apk\TravelBalance-signed.apk"
if (-not (Test-Path $in)) { throw "APK nicht gefunden: $in" }
if (Test-Path $out) { Remove-Item $out }

# ── Signieren und prüfen ───────────────────────────────────────────────────
& $apksigner sign --ks $p.storeFile --ks-key-alias $p.keyAlias `
  --ks-pass env:STORE_PASSWORD --key-pass env:KEY_PASSWORD --out $out $in
if ($LASTEXITCODE -ne 0) { throw "apksigner sign fehlgeschlagen" }

& $apksigner verify --print-certs $out
if ($LASTEXITCODE -ne 0) { throw "apksigner verify fehlgeschlagen" }

Write-Host ""
Write-Host "Fertig: $out" -ForegroundColor Green