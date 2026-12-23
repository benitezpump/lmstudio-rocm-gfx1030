<#
.SYNOPSIS
Restores the vendor package from a backup. If the backup is the original one, it also removes the DLLs added to the runtimes;
if it holds an earlier TheRock version, it puts that version back in the runtimes.
.EXAMPLE
.\scripts\Restore-Backup.ps1 -Backup "$HOME\lmstudio-rocm-backups\20261223-120000" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    # A backup folder created by Install-Patch.ps1.
    [Parameter(Mandatory)][string]$Backup,
    [string]$LMStudioHome = (Join-Path $HOME '.lmstudio')
)
. (Join-Path $PSScriptRoot 'Common.ps1')

$backends = Get-Backends $LMStudioHome
$vendor = Join-Path $backends "vendor/$($Config.vendorPackage)"
$copy = Join-Path (Get-FullPath $Backup) $Config.vendorPackage
if (-not (Test-Path -LiteralPath (Join-Path $copy 'bin/amdhip64_7.dll'))) { throw "Not a valid backup: $Backup" }
$version = Get-TheRockVersion (Join-Path $copy 'bin')
if ($version) { Write-Warning "This backup holds TheRock $version, not the original files." }
if (-not $WhatIfPreference) { Assert-LMStudioClosed $LMStudioHome }

# Put every backed-up file back.
$kept = @{}
foreach ($f in Get-ChildItem -LiteralPath $copy -File -Recurse -Force) {
    $rel = $f.FullName.Substring($copy.Length + 1)
    $kept[$rel] = $true
    $dest = Join-Path $vendor $rel
    if ((Get-Sha256 $f.FullName) -eq (Get-Sha256 $dest)) { continue }
    if ($PSCmdlet.ShouldProcess($dest, 'Restore')) {
        $null = New-Item -ItemType Directory -Path (Split-Path $dest) -Force
        Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
        if ((Get-Sha256 $f.FullName) -ne (Get-Sha256 $dest)) { throw "Hash check failed: $dest" }
    }
}
# Remove what is not in the backup.
foreach ($f in @(Get-ChildItem -LiteralPath $vendor -File -Recurse -Force)) {
    if (-not $kept.ContainsKey($f.FullName.Substring($vendor.Length + 1))) {
        if ($PSCmdlet.ShouldProcess($f.FullName, 'Remove')) { Remove-Item -LiteralPath $f.FullName -Force }
    }
}
foreach ($r in Get-RocmRuntime $backends) {
    if ($version) {
        if ($r.Supported) { Set-RuntimeDll $r (Join-Path $copy 'bin') $version $PSCmdlet }
        continue
    }
    foreach ($name in $Config.runtime) {
        $file = Join-Path $r.Path $name
        $hash = Get-Sha256 $file
        if ($hash -and (Test-IsKnownDll $name $hash) -and $PSCmdlet.ShouldProcess($file, 'Remove')) {
            Remove-Item -LiteralPath $file -Force
        }
    }
}
Write-Host $(if ($WhatIfPreference) { 'WhatIf: nothing was changed.' } else { 'Restored.' })
