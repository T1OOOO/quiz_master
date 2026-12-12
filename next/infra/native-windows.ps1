[CmdletBinding()]
param(
  [string]$ApiBaseUrl = 'https://quiz.kotopedia.org',
  [string]$Variant = 'native-windows',
  [string]$BuildId = ''
)

$ErrorActionPreference = 'Stop'
$app = Join-Path $PSScriptRoot '..\apps\quiz_app'
$app = [IO.Path]::GetFullPath($app)

Push-Location $app
try {
  if (!$BuildId) {
    $revision = git rev-parse --short=12 HEAD
    if ($LASTEXITCODE) { throw 'Cannot determine build revision.' }
    $BuildId = "quiz-native-windows-$revision"
  }
  flutter pub get --enforce-lockfile
  if ($LASTEXITCODE) { exit $LASTEXITCODE }
  flutter build windows --no-pub --release `
    --dart-define="QM_API_BASE_URL=$ApiBaseUrl" `
    --dart-define="QM_VARIANT=$Variant" `
    --dart-define="QM_BUILD_ID=$BuildId"
  if ($LASTEXITCODE) { exit $LASTEXITCODE }

  $exe = Join-Path $app 'build\windows\x64\runner\Release\quiz_app.exe'
  if (!(Test-Path -LiteralPath $exe)) {
    throw "Windows release executable was not created: $exe"
  }
  $version = (Get-Item -LiteralPath $exe).VersionInfo
  if ($version.ProductName -ne 'Quiz Master') {
    throw "Unexpected Windows product name: $($version.ProductName)"
  }
  foreach ($plugin in 'audioplayers_windows_plugin.dll', 'url_launcher_windows_plugin.dll', 'flutter_windows.dll') {
    if (!(Test-Path -LiteralPath (Join-Path (Split-Path -Parent $exe) $plugin))) { throw "Missing runtime file $plugin" }
  }
  Write-Output "Windows release ready at $exe"
} finally {
  Pop-Location
}
