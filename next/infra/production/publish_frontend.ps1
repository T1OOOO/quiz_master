param(
    [Parameter(Mandatory)] [string] $Web,
    [Parameter(Mandatory)] [string] $PreviousWeb,
    [Parameter(Mandatory)] [string] $Commit,
    [Parameter(Mandatory)] [string] $MapLibre,
    [Parameter(Mandatory)] [string] $Output,
    [Parameter(Mandatory)] [string] $SshKey,
    [string] $SigningCertificate,
    [string] $PreviousLightBuild,
    [switch] $UpdateLightApk,
    [switch] $InitializeAndroidChannel
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../../..").Path
$webPath = (Resolve-Path $Web).Path
$baseWebPath = (Resolve-Path $PreviousWeb).Path
$maplibrePath = (Resolve-Path $MapLibre).Path
$key = (Resolve-Path $SshKey).Path
if ($Commit -notmatch '^[0-9a-f]{40}$') { throw 'Pass the full Git commit of the verified Web build.' }
if (Test-Path $Output) { throw 'Choose a new release output directory.' }
$out = (New-Item -ItemType Directory -Path $Output).FullName
$tag = "quiz-$($Commit.Substring(0, 12))"
$site = 'https://quiz.kotopedia.org'
$server = 'root@192.236.188.33'
$remote = '/opt/quiz-master/atlas-20261119'
$opts = @('-i', $key, '-o', 'BatchMode=yes', '-o', 'IdentitiesOnly=yes',
    '-o', 'ServerAliveInterval=15', '-o', 'ConnectTimeout=10')

function Assert-CommandSuccess($name) {
    if ($LASTEXITCODE -ne 0) { throw "$name failed (exit $LASTEXITCODE)." }
}

$lightPaths = @(
    'next/apps/android_shell/app/src/main',
    'next/apps/android_shell/app/build.gradle.kts',
    'next/apps/android_shell/settings.gradle.kts',
    'next/apps/android_shell/gradle.properties',
    'next/apps/android_shell/gradle/wrapper'
)
function Get-LightSource($ref) {
    $entries = git -C $root ls-tree -r --full-tree $ref -- @lightPaths
    Assert-CommandSuccess 'Read Light native source'
    if (-not $entries) { throw 'Light native source tree is missing.' }
    $bytes = [Text.Encoding]::UTF8.GetBytes($entries -join "`n")
    return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes)).ToLowerInvariant()
}

$base = Invoke-RestMethod "$site/version.json" -TimeoutSec 15
if ($base.build_id -notmatch '^[A-Za-z0-9][A-Za-z0-9_-]{0,79}$' -or
    $base.js_sha256 -notmatch '^[0-9a-f]{64}$' -or $base.api_sha256 -notmatch '^[0-9a-f]{64}$' -or
    $base.build_id -eq $tag) { throw 'Unexpected production version.' }
$baseJs = (Get-FileHash "$baseWebPath/main.dart.js").Hash.ToLowerInvariant()
if ($baseJs -ne $base.js_sha256) { throw 'Previous Web directory does not match production.' }
$history = ssh @opts $server 'KUBECONFIG=/etc/rancher/k3s/k3s.yaml helm history quiz-master -n quiz-master --max 1 -o json'
Assert-CommandSuccess 'Production Helm history'
$current = @(($history -join [Environment]::NewLine) | ConvertFrom-Json)[0]
if ($current.status -ne 'deployed' -or $current.revision -lt 1) { throw 'Production is not ready.' }
$generation = [int]$current.revision + 1
$deployment = ssh @opts $server 'KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubectl get deploy quiz-master -n quiz-master -o json'
Assert-CommandSuccess 'Production image check'
$images = @((($deployment -join [Environment]::NewLine) | ConvertFrom-Json).spec.template.spec.containers.image | Sort-Object -Unique)
if ($images.Count -ne 1 -or $images[0] -notmatch '^docker\.io/library/quiz-master@(sha256:[0-9a-f]{64})$') {
    throw 'The running deployment is outside the Quizipedia release chain.'
}
$digest = $Matches[1]

# A Web-only deployment may leave a separate Light resource baseline.
if ($PreviousLightBuild -and $PreviousLightBuild -notmatch '^[A-Za-z0-9][A-Za-z0-9_-]{0,79}$') {
    throw 'Pass the exact previous Light resource build ID.'
}
$expectedLight = if ($PreviousLightBuild) { $PreviousLightBuild } else { $base.build_id }
$previousArgs = @()
$liveApk = $null
try { $previous = Invoke-RestMethod "$site/app-bundle/manifest.json" -TimeoutSec 12 }
catch {
    if (-not $InitializeAndroidChannel -or [int]$_.Exception.Response.StatusCode -ne 404) { throw }
    $previous = $null
}
if ($previous -is [string] -or $null -eq $previous) {
    if (-not $InitializeAndroidChannel -or $PreviousLightBuild) { throw 'The previous Android update manifest is unavailable.' }
} else {
    if ($previous.schema -ne 1 -or $previous.object_store -ne 1 -or
        $previous.build_id -ne $expectedLight -or $previous.generation -ge $generation) {
        throw 'Previous Android update channel does not match production.'
    }
    $previous | ConvertTo-Json -Depth 12 -Compress | Set-Content "$out/previous.json" -Encoding utf8NoBOM
    $previousArgs = @('--previous', "$out/previous.json")
    if ($PreviousLightBuild) { $previousArgs += @('--previous-light-build', $PreviousLightBuild) }
    $liveApk = Invoke-RestMethod "$site/app-bundle/android/latest.json" -TimeoutSec 12
    if ($liveApk.versionCode -lt 1 -or $liveApk.versionCode -ge $generation -or
        $liveApk.certificate_sha256 -notmatch '^[0-9a-f]{64}$') {
        throw 'The current Light APK does not match the production release chain.'
    }
}
$lightSource = Get-LightSource 'HEAD'
$previousLightSource = $liveApk.light_source
if ($liveApk.versionCode -eq 53 -and -not $previousLightSource) {
    # The first official Light APK predates source fingerprints in latest.json.
    $previousLightSource = Get-LightSource '325459b0'
}
if ($liveApk -and $previousLightSource -notmatch '^[0-9a-f]{64}$') {
    throw 'The published Light source fingerprint is missing.'
}
$buildLight = -not $liveApk -or $UpdateLightApk -or $lightSource -ne $previousLightSource
if ($buildLight) {
    $pending = git -C $root status --porcelain -- @lightPaths
    Assert-CommandSuccess 'Check Light release source'
    if ($pending) { throw 'Commit Light native changes before building a production APK.' }
}
$base | ConvertTo-Json -Depth 10 -Compress | Set-Content "$out/base.json" -Encoding utf8NoBOM
$version = Get-Content "$webPath/version.json" -Raw | ConvertFrom-Json -AsHashtable
$version.build_id = $tag
$version.commit = $Commit
$version.api_sha256 = $base.api_sha256
$version.js_sha256 = (Get-FileHash "$webPath/main.dart.js").Hash.ToLowerInvariant()
$version | ConvertTo-Json -Compress | Set-Content "$webPath/version.json" -Encoding utf8NoBOM

$channel = "$out/app-bundle"
$shell = "$root/next/apps/android_shell"
$seedArgs = if ($buildLight) { @('--seed', "$out/seed/web") } else { @() }
python "$shell/bundle.py" --web $webPath --maplibre $maplibrePath --channel $channel --build-id $tag --generation $generation @seedArgs
Assert-CommandSuccess 'Prepare Light web resources'

$apkArgs = @()
if ($buildLight) {
    $envNames = @('QM_ANDROID_KEYSTORE', 'QM_ANDROID_STORE_PASSWORD', 'QM_ANDROID_KEY_ALIAS', 'QM_ANDROID_KEY_PASSWORD')
    $saved = @{}
    foreach ($name in $envNames) { $saved[$name] = [Environment]::GetEnvironmentVariable($name) }
    try {
        if (@($envNames | Where-Object { -not $saved[$_] }).Count -gt 0) {
            if (@($envNames | Where-Object { $saved[$_] }).Count -gt 0) { throw 'Android signing configuration is incomplete.' }
            $signing = "$env:LOCALAPPDATA/QuizipediaRelease"
            $credential = Import-Clixml "$signing/credential.xml"
            $env:QM_ANDROID_KEYSTORE = (Resolve-Path "$signing/quizipedia-release.p12").Path
            $env:QM_ANDROID_KEY_ALIAS = $credential.UserName
            $env:QM_ANDROID_STORE_PASSWORD = $credential.GetNetworkCredential().Password
            $env:QM_ANDROID_KEY_PASSWORD = $env:QM_ANDROID_STORE_PASSWORD
            if (-not $SigningCertificate) { $SigningCertificate = "$signing/certificate.der" }
        }
        if (-not $SigningCertificate) { throw 'Supply the expected Android signing certificate.' }
        $certificate = (Get-FileHash $SigningCertificate).Hash.ToLowerInvariant()
        if ($liveApk -and $liveApk.certificate_sha256 -ne $certificate) {
            throw 'The signing certificate differs from the installed Light release.'
        }
        & "$shell/gradlew.bat" -p $shell --no-daemon :app:testDebugUnitTest :app:assembleRelease "-PseedDir=$out/seed" "-PandroidVersionCode=$generation"
        Assert-CommandSuccess 'Build signed Android APK'
    } finally {
        foreach ($name in $envNames) { [Environment]::SetEnvironmentVariable($name, $saved[$name]) }
    }

    $sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { "$env:LOCALAPPDATA/Android/Sdk" }
    $buildTools = Get-ChildItem "$sdk/build-tools/*/aapt2.exe" |
        Where-Object { $_.Directory.Name -match '^\d+\.\d+\.\d+$' -and (Test-Path "$($_.DirectoryName)/apksigner.bat") } |
        Sort-Object { [version]$_.Directory.Name } -Descending | Select-Object -First 1
    if (-not $buildTools) { throw 'Android build-tools with AAPT2 and apksigner are required.' }
    python "$shell/apk_release.py" "$shell/app/build/outputs/apk/release/app-release.apk" --channel $channel --aapt $buildTools.FullName --apksigner "$($buildTools.DirectoryName)/apksigner.bat" --certificate $certificate --light-source $lightSource
    Assert-CommandSuccess 'Verify and prepare signed APK'
} else {
    $liveApk | ConvertTo-Json -Depth 6 -Compress | Set-Content "$out/existing-apk.json" -Encoding utf8NoBOM
    $apkArgs = @('--existing-apk', "$out/existing-apk.json")
    Write-Output "Reusing Light APK $($liveApk.versionCode)."
}
python "$PSScriptRoot/pack_frontend.py" --web $webPath --base-web $baseWebPath --base-version "$out/base.json" --channel $channel --nginx "$PSScriptRoot/nginx.conf" --output $out @previousArgs @apkArgs
Assert-CommandSuccess 'Package the joint Web and Android release'

$candidate = Get-Content "$out/candidate.json" -Raw | ConvertFrom-Json
$controller = "$PSScriptRoot/deploy_frontend.sh"
scp @opts "$out/$($candidate.archive)" "${server}:$remote/$($candidate.archive)"
Assert-CommandSuccess 'Upload release archive'
scp @opts $controller "${server}:$remote/$tag-release.sh"
Assert-CommandSuccess 'Upload release controller'
$controllerHash = (Get-FileHash $controller).Hash.ToLowerInvariant()
$remoteHash = ssh @opts $server "sha256sum $remote/$tag-release.sh"
Assert-CommandSuccess 'Verify release controller'
if (($remoteHash -split ' ')[0] -ne $controllerHash) { throw 'Release controller changed during upload.' }
$arguments = "$tag $($candidate.archive_sha256) $($version.js_sha256) $($version.api_sha256) $($current.revision) $($base.build_id) $digest $baseJs $($candidate.apk.versionCode) $($candidate.apk.sha256)"
foreach ($action in 'stage', 'rollout') {
    ssh @opts $server "bash $remote/$tag-release.sh $action $arguments" 2>&1 | Tee-Object "$out/$action.log"
    Assert-CommandSuccess "Production $action"
}
