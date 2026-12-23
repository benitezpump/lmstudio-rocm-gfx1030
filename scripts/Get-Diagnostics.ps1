<#
.SYNOPSIS
Read-only report: GPUs, driver, ROCm runtimes and patch state. Your user folder is masked, so it can be shared.
#>
[CmdletBinding()]
param([string]$LMStudioHome = (Join-Path $HOME '.lmstudio'))
. (Join-Path $PSScriptRoot 'Common.ps1')

$report = & {
    if (Get-Command Get-CimInstance -ErrorAction SilentlyContinue) {
        '== GPUs'
        Get-CimInstance Win32_VideoController | Format-Table Name, DriverVersion, @{ n = 'Device'; e = { if ($_.PNPDeviceID -match 'DEV_\w{4}') { $Matches[0] } } } -AutoSize
    }
    if ($env:SystemRoot) {
        '== HIP libraries installed by the driver'
        Get-ChildItem (Join-Path $env:SystemRoot 'System32') -Filter 'amdhip64*.dll' | Format-Table Name, @{ n = 'Version'; e = { $_.VersionInfo.FileVersion } } -AutoSize
    }
    '== Environment variables'
    $vars = @(Get-ChildItem env: | Where-Object { $_.Name -match '^(HIP|ROCM|HSA|ROCR)_' })
    if ($vars) { $vars | Format-Table Name, Value -AutoSize } else { 'none' }

    $backends = Get-Backends $LMStudioHome
    '== ROCm runtimes'
    Get-RocmRuntime $backends | Format-Table Version, Vendor, Supported, @{ n = 'TheRock'; e = { $v = Get-TheRockVersion $_.Path; if ($v) { $v } else { 'none' } } } -AutoSize
    '== Vendor package'
    $bin = Join-Path $backends "vendor/$($Config.vendorPackage)/bin"
    $version = Get-TheRockVersion $bin
    if ($version) {
        $rock = $Config.versions.$version
        $ok = @($rock.vendorBin | Where-Object { (Get-Sha256 (Join-Path $bin $_.dest)) -eq $rock.sha256.($_.source) }).Count
        "$($Config.vendorPackage): TheRock $version, $ok of $(@($rock.vendorBin).Count) DLLs"
    } else { "$($Config.vendorPackage): not patched" }
    $prefs = Join-Path (Get-FullPath $LMStudioHome) '.internal/backend-preferences-v2.json'
    if (Test-Path -LiteralPath $prefs) { '== Selected runtimes'; Get-Content -LiteralPath $prefs -Raw }
}
($report | Out-String -Width 200).Replace($HOME, '%USERPROFILE%')
