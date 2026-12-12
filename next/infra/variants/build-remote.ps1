[CmdletBinding()]
param(
  [ValidateSet('Probe','Web','Android','LightAndroid')]
  [string]$Action = 'Probe',
  [ValidateSet('Gaming','Desktop','Custom')]
  [string]$BuildHost = 'Gaming',
  [string]$CustomHost,
  [string]$Revision = 'HEAD',
  [string]$WslDistribution = 'Ubuntu-24.04',
  [string]$RemoteRoot = '/tmp/quiz-master-build',
  [switch]$IncludeWorkingTree,
  [switch]$KeepRemoteWorkspace
)

$ErrorActionPreference = 'Stop'
$repo = (git rev-parse --show-toplevel).Trim()
if (-not $repo.EndsWith('quiz_master')) { throw 'Run this from the Quiz Master repository.' }
if ($RemoteRoot -notmatch '^/tmp/[a-zA-Z0-9_-]+$' -or $WslDistribution -notmatch '^[a-zA-Z0-9._-]+$') {
  throw 'RemoteRoot must be a simple path inside /tmp.'
}

$target = switch ($BuildHost) {
  'Gaming' { 'llbuild-laptop' }
  'Desktop' { 'llbuild' }
  'Custom' { if ([string]::IsNullOrWhiteSpace($CustomHost)) { throw 'CustomHost is required.' }; $CustomHost }
}

if ($target -notmatch '^[a-zA-Z0-9][a-zA-Z0-9._-]*$') { throw 'Expected an SSH host alias.' }

function Invoke-Remote([string]$Command) {
  # A base64 payload avoids both command interpolation and Windows CRLF being
  # interpreted as part of a Bash command on the remote Linux shell.
  $payload = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($Command -replace "`r?`n", "`n")))
  & ssh -o BatchMode=yes -o ConnectTimeout=8 $target "wsl -d $WslDistribution -u root -- bash -lc `"printf %s $payload | base64 -d | bash -ls`""
  if ($LASTEXITCODE) { throw "Build host '$target' is not available or its WSL toolchain cannot be reached." }
}

function Start-Ssh([string]$RemoteCommand) {
  $info = [System.Diagnostics.ProcessStartInfo]::new()
  $info.FileName = 'ssh.exe'
  $info.UseShellExecute = $false
  $info.RedirectStandardInput = $true
  $info.RedirectStandardOutput = $true
  $info.RedirectStandardError = $true
  foreach ($argument in @('-o', 'BatchMode=yes', '-o', 'ConnectTimeout=8', $target, $RemoteCommand)) {
    [void]$info.ArgumentList.Add($argument)
  }
  $process = [System.Diagnostics.Process]::new()
  $process.StartInfo = $info
  [void]$process.Start()
  return $process
}

function Send-RemoteFile([string]$LocalPath, [string]$RemotePath) {
  $process = Start-Ssh "wsl -d $WslDistribution -u root -- bash -lc `"cat > '$RemotePath'`""
  $source = [IO.File]::OpenRead($LocalPath)
  try { $source.CopyTo($process.StandardInput.BaseStream) } finally { $source.Dispose(); $process.StandardInput.Close() }
  $process.WaitForExit()
  $error = $process.StandardError.ReadToEnd()
  if ($process.ExitCode) { throw "Archive transfer failed. $error" }
}

function Receive-RemoteFile([string]$RemotePath, [string]$LocalPath) {
  $process = Start-Ssh "wsl -d $WslDistribution -u root -- bash -lc `"cat '$RemotePath'`""
  $destination = [IO.File]::Open($LocalPath, [IO.FileMode]::Create, [IO.FileAccess]::Write)
  try { $process.StandardOutput.BaseStream.CopyTo($destination) } finally { $destination.Dispose() }
  $process.WaitForExit()
  $error = $process.StandardError.ReadToEnd()
  if ($process.ExitCode) { throw "Artifact download failed. $error" }
}

function Invoke-WindowsRemote([string]$Command) {
  $payload = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($Command))
  & ssh.exe -o BatchMode=yes -o ConnectTimeout=8 $target "powershell.exe -NoProfile -NonInteractive -EncodedCommand $payload"
  if ($LASTEXITCODE) { throw "Windows build command on '$target' failed." }
}

if ($Action -eq 'Probe') {
  Invoke-Remote 'command -v flutter; flutter --version --machine; command -v sha256sum; command -v tar'
  exit 0
}

$commit = (git rev-parse "$Revision^{commit}").Trim()
if ($LASTEXITCODE -or $commit -notmatch '^[a-f0-9]{40}$') { throw 'Invalid build revision.' }
$short = $commit.Substring(0, 12)
$variant = switch ($Action) {
  'Web' { 'web' }
  'Android' { 'native-android' }
  'LightAndroid' { 'light-android' }
}
$buildId = if ($Action -eq 'Web') { "quiz-$short" } else { "quiz-$variant-$short" }
$workspaceId = "qm-$([Guid]::NewGuid().ToString('N').Substring(0,16))"
$remote = "$RemoteRoot/$workspaceId"
$windowsStageName = "$workspaceId-source.tar.gz"
$windowsArtifactName = "$workspaceId.apk"
$usesWslWorkspace = $Action -eq 'Web'
$artifact = if ($Action -eq 'Web') { 'quiz-web.tar.gz' } elseif ($Action -eq 'Android') { 'quiz-android.apk' } else { 'quiz-light-android.apk' }
$output = Join-Path $repo "next/apps/quiz_app/build/remote/$buildId"
$stage = Join-Path $env:TEMP "$workspaceId.tar.gz"

New-Item -ItemType Directory -Force (Split-Path $output) | Out-Null
try {
  # Archive only the selected, committed tree. Local uncommitted work and
  # credentials cannot be sent to either build computer by this script.
  $archivePaths = @('next/apps/quiz_app')
  if ($Action -eq 'LightAndroid') {
    $archivePaths = @('next/infra/variants/light-android','next/apps/quiz_app/android/gradle','next/apps/quiz_app/android/gradlew.bat')
  }
  if ($IncludeWorkingTree) {
    if ($Action -ne 'LightAndroid') {
      throw 'IncludeWorkingTree is limited to the isolated Light Android shell.'
    }
    # The shell is new and may be awaiting its integration commit. Only its
    # owned source and the existing Flutter-generated Gradle wrapper are sent.
    & tar.exe -C $repo -czf $stage next/infra/variants/light-android next/apps/quiz_app/android/gradle next/apps/quiz_app/android/gradlew.bat
  } else {
    & git archive --format=tar.gz --output=$stage $commit -- $archivePaths
  }
  if ($LASTEXITCODE) { throw 'git archive failed.' }
  $localHash = (Get-FileHash $stage -Algorithm SHA256).Hash.ToLowerInvariant()

  if ($Action -in @('LightAndroid', 'Android')) {
    # Android's Java/Gradle toolchain is installed on the Windows side of the
    # gaming/desktop hosts. The main Flutter builds remain in their WSL.
    & scp.exe -q -o BatchMode=yes $stage "${target}:$windowsStageName"
    if ($LASTEXITCODE) { throw 'Android source transfer failed.' }
    $windowsBuild = if ($Action -eq 'LightAndroid') { @"
`$source = Join-Path `$env:USERPROFILE '$windowsStageName'
if ((Get-FileHash `$source -Algorithm SHA256).Hash.ToLower() -ne '$localHash') { throw 'Source hash mismatch' }
`$work = Join-Path `$env:TEMP '$workspaceId'
New-Item -ItemType Directory -Force `$work | Out-Null
tar.exe -xzf `$source -C `$work
if (`$LASTEXITCODE) { throw 'Source extraction failed' }
`$shell = Join-Path `$work 'next/infra/variants/light-android'
Copy-Item -Recurse -Force (Join-Path `$work 'next/apps/quiz_app/android/gradle') (Join-Path `$shell 'gradle')
Copy-Item -Force (Join-Path `$work 'next/apps/quiz_app/android/gradlew.bat') (Join-Path `$shell 'gradlew.bat')
Push-Location `$shell
try { & .\gradlew.bat :app:assembleRelease --no-daemon; if (`$LASTEXITCODE) { throw 'Gradle assembleRelease failed' } }
finally { Pop-Location }
Copy-Item -Force (Join-Path `$shell 'app/build/outputs/apk/release/app-release.apk') (Join-Path `$env:USERPROFILE '$windowsArtifactName')
"@ } else { @"
`$source = Join-Path `$env:USERPROFILE '$windowsStageName'
if ((Get-FileHash `$source -Algorithm SHA256).Hash.ToLower() -ne '$localHash') { throw 'Source hash mismatch' }
`$work = Join-Path `$env:TEMP '$workspaceId'
New-Item -ItemType Directory -Force `$work | Out-Null
tar.exe -xzf `$source -C `$work
if (`$LASTEXITCODE) { throw 'Source extraction failed' }
`$app = Join-Path `$work 'next/apps/quiz_app'
# MapLibre compiles with Java 21. Limit this override to this build.
`$jdk = Join-Path `$env:LOCALAPPDATA 'QuizMaster/jdk-21'
if (Test-Path -LiteralPath (Join-Path `$jdk 'bin/javac.exe')) {
  `$env:GRADLE_OPTS = (`$env:GRADLE_OPTS + ' "-Dorg.gradle.java.home=' + `$jdk + '"').Trim()
}
Push-Location `$app
try {
  & flutter.bat pub get
  if (`$LASTEXITCODE) { throw 'flutter pub get failed' }
  & flutter.bat build apk --release --dart-define=QM_VARIANT=$variant --dart-define=QM_BUILD_ID=$buildId --dart-define=QM_API_BASE_URL=https://quiz.kotopedia.org
  if (`$LASTEXITCODE) { throw 'flutter build apk failed' }
} finally { Pop-Location }
Copy-Item -Force (Join-Path `$app 'build/app/outputs/flutter-apk/app-release.apk') (Join-Path `$env:USERPROFILE '$windowsArtifactName')
"@ }
    Invoke-WindowsRemote $windowsBuild
    $expectedHash = Invoke-WindowsRemote "(Get-FileHash -Algorithm SHA256 (Join-Path `$env:USERPROFILE '$windowsArtifactName')).Hash"
    New-Item -ItemType Directory -Force $output | Out-Null
    & scp.exe -q -o BatchMode=yes "${target}:$windowsArtifactName" (Join-Path $output $artifact)
    if ($LASTEXITCODE) { throw 'Android artifact download failed.' }
  } else {

    Invoke-Remote "mkdir -p '$remote' && command -v flutter >/dev/null && flutter --version --machine >/dev/null && printf READY"
    Send-RemoteFile $stage "$remote/source.tar.gz"

    $build = "cd '$remote' && test `$(sha256sum source.tar.gz | cut -d' ' -f1) = '$localHash' && tar -xzf source.tar.gz && cd next/apps/quiz_app && flutter pub get && flutter build web --release --dart-define=QM_VARIANT=$variant --dart-define=QM_BUILD_ID=$buildId && tar -C build/web -czf '$remote/$artifact' ."
    Invoke-Remote $build

    New-Item -ItemType Directory -Force $output | Out-Null
    $expectedHash = Invoke-Remote "sha256sum '$remote/$artifact' | cut -d' ' -f1"
    Receive-RemoteFile "$remote/$artifact"  (Join-Path $output $artifact)
  }
  $hash = (Get-FileHash (Join-Path $output $artifact) -Algorithm SHA256).Hash.ToLowerInvariant()
  if ($hash -ne ($expectedHash | Select-Object -Last 1).Trim()) { throw 'Downloaded artifact hash mismatch.' }
  [pscustomobject]@{ build_id=$buildId; variant=$variant; commit=$commit; source=if($IncludeWorkingTree){'working-tree-light-shell'}else{'commit'}; artifact=$artifact; sha256=$hash } |
    ConvertTo-Json | Set-Content -NoNewline (Join-Path $output 'receipt.json')
  Get-Content (Join-Path $output 'receipt.json')
}
finally {
  if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Force }
  if (-not $KeepRemoteWorkspace -and $Action -ne 'Probe' -and $usesWslWorkspace) {
    # This only removes the explicit temporary workspace created above.
    try { Invoke-Remote "rm -rf -- '$remote'" } catch { Write-Warning 'Remote temporary workspace was retained for inspection.' }
  }
  if (-not $KeepRemoteWorkspace -and $Action -in @('LightAndroid', 'Android')) {
    $cleanup = @"
`$ErrorActionPreference = 'Stop'
`$temp = [IO.Path]::GetFullPath(`$env:TEMP).TrimEnd('\')
`$work = [IO.Path]::GetFullPath((Join-Path `$temp '$workspaceId'))
if ((Split-Path -Parent `$work) -ne `$temp -or (Split-Path -Leaf `$work) -ne '$workspaceId') { throw 'Unexpected cleanup path' }
if (Test-Path -LiteralPath `$work) { Remove-Item -LiteralPath `$work -Recurse -Force }
foreach (`$file in @('$windowsStageName', '$windowsArtifactName')) {
  `$path = Join-Path `$env:USERPROFILE `$file
  if (Test-Path -LiteralPath `$path -PathType Leaf) { Remove-Item -LiteralPath `$path -Force }
}
"@
    try { Invoke-WindowsRemote $cleanup } catch { Write-Warning 'Windows temporary workspace was retained for inspection.' }
  }
}
