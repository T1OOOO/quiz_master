[CmdletBinding()]
param(
  [string]$InstallPath = (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Quiz Master Light.lnk'),
  [string]$Url = 'https://quiz.kotopedia.org/'
)

$ErrorActionPreference = 'Stop'
$uri = [Uri]$Url
if ($uri.Scheme -ne 'https' -or $uri.Host -ne 'quiz.kotopedia.org') {
  throw 'Quiz Master Light can only point at https://quiz.kotopedia.org/.'
}

$edgeCandidates = @(@(
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path -LiteralPath $_ })
if ($edgeCandidates.Count -eq 0) { throw 'Microsoft Edge was not found.' }

$parent = Split-Path -Parent $InstallPath
if (-not (Test-Path -LiteralPath $parent)) { throw 'The requested shortcut folder does not exist.' }
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($InstallPath)
$shortcut.TargetPath = $edgeCandidates[0]
$shortcut.Arguments = "--app=$($uri.AbsoluteUri)"
$shortcut.Description = 'Quiz Master Light'
$shortcut.IconLocation = "$($edgeCandidates[0]),0"
$shortcut.Save()
Get-Item -LiteralPath $InstallPath | Select-Object FullName, Length, LastWriteTime
