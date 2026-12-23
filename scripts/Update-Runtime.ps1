<#
.SYNOPSIS
Prepares a newly installed ROCm runtime. Use it after each runtime update, once the vendor package is patched.
.EXAMPLE
.\scripts\Update-Runtime.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string[]]$RuntimeVersion,
    [string]$LMStudioHome = (Join-Path $HOME '.lmstudio')
)
. (Join-Path $PSScriptRoot 'Common.ps1')

$backends = Get-Backends $LMStudioHome
$runtimes = @(Select-Runtime $backends $RuntimeVersion)
$vendorBin = Join-Path $backends "vendor/$($Config.vendorPackage)/bin"

# The patched vendor package is the source, so it has to be intact.
$version = Get-TheRockVersion $vendorBin
if (-not $version) { throw 'The vendor package is not patched. Run Install-Patch.ps1 first.' }
foreach ($f in $Config.versions.$version.vendorBin) {
    if ((Get-Sha256 (Join-Path $vendorBin $f.dest)) -ne $Config.versions.$version.sha256.($f.source)) {
        throw "The vendor package is incomplete ($($f.dest)). Run Install-Patch.ps1 first."
    }
}
if (-not $WhatIfPreference) { Assert-LMStudioClosed $LMStudioHome }
Write-Host "TheRock $version"
foreach ($r in $runtimes) { Set-RuntimeDll $r $vendorBin $version $PSCmdlet }
Write-Host $(if ($WhatIfPreference) { 'WhatIf: nothing was changed.' } else { 'Now select the runtime in LM Studio > Runtime.' })
