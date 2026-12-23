<#
.SYNOPSIS
Read-only check: file hashes, plus the devices llama-server can see. Exits with 1 if something is wrong.
#>
[CmdletBinding()]
param(
    [string[]]$RuntimeVersion,
    [string]$LMStudioHome = (Join-Path $HOME '.lmstudio'),
    [switch]$SkipDeviceTest
)
. (Join-Path $PSScriptRoot 'Common.ps1')

$backends = Get-Backends $LMStudioHome
$runtimes = @(Select-Runtime $backends $RuntimeVersion)
$vendor = Join-Path $backends "vendor/$($Config.vendorPackage)"
$script:failed = $false
function Show-Check([string]$Label, [bool]$Ok) {
    Write-Host ("  {0}  {1}" -f $(if ($Ok) { 'OK  ' } else { 'FAIL' }), $Label)
    if (-not $Ok) { $script:failed = $true }
}

$version = Get-TheRockVersion (Join-Path $vendor 'bin')
if (-not $version) { Write-Host 'The vendor package is not patched. Run Install-Patch.ps1.'; exit 1 }
$rock = $Config.versions.$version
Write-Host "Vendor $($Config.vendorPackage) with TheRock $version"
foreach ($f in $rock.vendorBin) {
    Show-Check $f.dest ((Get-Sha256 (Join-Path $vendor "bin/$($f.dest)")) -eq $rock.sha256.($f.source))
}
$kpackDir = Join-Path $vendor '.kpack'
$kpacks = @(if (Test-Path -LiteralPath $kpackDir) { Get-ChildItem -LiteralPath $kpackDir -File -Force | Where-Object { $_.Name -like "*$($Config.target)*" } })
Show-Check ".kpack ($($kpacks.Count) $($Config.target) files)" ($kpacks.Count -gt 0)

foreach ($r in $runtimes) {
    Write-Host "Runtime $($r.Version)"
    foreach ($name in $Config.runtime) { Show-Check $name ((Get-Sha256 (Join-Path $r.Path $name)) -eq $rock.sha256.$name) }
    if ($SkipDeviceTest) { continue }
    $oldPath = $env:PATH
    try {
        $env:PATH = (Join-Path $vendor 'bin') + [IO.Path]::PathSeparator + $oldPath
        $ErrorActionPreference = 'Continue'   # llama-server logs to stderr
        $out = @(& (Join-Path $r.Path 'llama-server.exe') --list-devices 2>&1 | ForEach-Object { "$_" })
    } finally { $env:PATH = $oldPath; $ErrorActionPreference = 'Stop' }
    $devices = @($out | Where-Object { $_ -match '^\s*ROCm\d+:' })
    $devices | ForEach-Object { Write-Host "       $($_.Trim())" }
    Show-Check "llama-server sees $($devices.Count) ROCm device(s)" ($devices.Count -gt 0)
    if (-not $devices) { $out | Select-Object -Last 10 | ForEach-Object { Write-Host "       $_" } }
}
if ($script:failed) { Write-Host 'Result: there are problems.'; exit 1 }
Write-Host 'Result: everything looks right.'
