<#
.SYNOPSIS
Backs up LM Studio's ROCm vendor package, then patches it and the installed runtimes with TheRock libraries.
.DESCRIPTION
Accepts any TheRock version listed in config\files.json and can also switch from one to another.
Run it with -WhatIf first: it shows every change without making any.
.EXAMPLE
.\scripts\Install-Patch.ps1 -TheRockPath .\therock -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    # Folder that contains bin\ and .kpack\ (see Expand-TheRock.ps1).
    [Parameter(Mandatory)][string]$TheRockPath,
    [string]$LMStudioHome = (Join-Path $HOME '.lmstudio'),
    [string]$BackupRoot = (Join-Path $HOME 'lmstudio-rocm-backups')
)
. (Join-Path $PSScriptRoot 'Common.ps1')

$backends = Get-Backends $LMStudioHome
$TheRockPath = Get-FullPath $TheRockPath
$BackupRoot = Get-FullPath $BackupRoot
Assert-OutsideLMStudio $BackupRoot $LMStudioHome
$runtimes = @(Select-Runtime $backends)
$vendor = Join-Path $backends "vendor/$($Config.vendorPackage)"
if (-not (Test-Path -LiteralPath $vendor)) { throw "Vendor package not found: $vendor" }

# 1. Check the source before touching anything.
$srcBin = Join-Path $TheRockPath 'bin'
$version = Get-TheRockVersion $srcBin
if (-not $version) { throw "No tested TheRock version found in $srcBin. Tested: $($Config.versions.PSObject.Properties.Name -join ', ')" }
$rock = $Config.versions.$version
Write-Host "Source: TheRock $version"
foreach ($p in $rock.sha256.PSObject.Properties) {
    $hash = Get-Sha256 (Join-Path $srcBin $p.Name)
    if (-not $hash) { throw "Missing in TheRock folder: bin\$($p.Name)" }
    if ($hash -ne $p.Value) { throw "bin\$($p.Name) does not match $($rock.package)." }
}
$kernels = @(Get-ChildItem -LiteralPath (Join-Path $srcBin 'rocblas/library') -File | Where-Object { $_.Name -like "*$($Config.target)*" })
$kpacks = @(Get-ChildItem -LiteralPath (Join-Path $TheRockPath '.kpack') -File -Force | Where-Object { $_.Name -like "*$($Config.target)*" })
if (-not $kernels -or -not $kpacks) { throw "No $($Config.target) kernels found in $TheRockPath" }

# 2. Work out what differs.
$plan = @(
    foreach ($f in $rock.vendorBin) {
        [pscustomobject]@{ Source = Join-Path $srcBin $f.source; Dest = Join-Path $vendor "bin/$($f.dest)" }
    }
    foreach ($f in $kernels) {
        [pscustomobject]@{ Source = $f.FullName; Dest = Join-Path $vendor "bin/rocblas/library/$($f.Name)" }
    }
    foreach ($f in $kpacks) {
        [pscustomobject]@{ Source = $f.FullName; Dest = Join-Path $vendor ".kpack/$($f.Name)" }
    }
)
$changes = @($plan | Where-Object { (Get-Sha256 $_.Source) -ne (Get-Sha256 $_.Dest) })
# Leftovers from another TheRock version.
$planned = @($plan.Dest | ForEach-Object { Get-FullPath $_ })
$stale = @(
    foreach ($v in $Config.versions.PSObject.Properties.Value) {
        foreach ($f in $v.vendorBin) {
            $path = Join-Path $vendor "bin/$($f.dest)"
            if ($planned -notcontains (Get-FullPath $path) -and (Get-Sha256 $path) -eq $v.sha256.($f.source)) { $path }
        }
    }
    foreach ($dir in 'bin/rocblas/library', '.kpack') {
        $path = Join-Path $vendor $dir
        if (Test-Path -LiteralPath $path) {
            Get-ChildItem -LiteralPath $path -File -Force |
                Where-Object { $_.Name -like "*$($Config.target)*" -and $planned -notcontains $_.FullName } | ForEach-Object { $_.FullName }
        }
    }
)
Write-Host "Vendor $($Config.vendorPackage): $($changes.Count) of $($plan.Count) files to copy, $($stale.Count) to remove."

if (-not $WhatIfPreference) { Assert-LMStudioClosed $LMStudioHome }

# 3. Back up the whole vendor package, verify the copy, then patch.
if ($changes -or $stale) {
    $old = Get-TheRockVersion (Join-Path $vendor 'bin')
    if ($old) {
        Write-Warning "The vendor package already has TheRock $old, so this backup will hold that version, NOT the original files."
    }
    $backup = Join-Path $BackupRoot (Get-Date -Format 'yyyyMMdd-HHmmss')
    if ($PSCmdlet.ShouldProcess($backup, 'Back up vendor package')) {
        $null = New-Item -ItemType Directory -Path $backup -Force
        Copy-Item -LiteralPath $vendor -Destination $backup -Recurse -Force
        $copy = Join-Path $backup $Config.vendorPackage
        foreach ($f in Get-ChildItem -LiteralPath $vendor -File -Recurse -Force) {
            $twin = Join-Path $copy $f.FullName.Substring($vendor.Length + 1)
            if ((Get-Sha256 $f.FullName) -ne (Get-Sha256 $twin)) { throw "Backup check failed: $twin. LM Studio was not modified." }
        }
        Write-Host "Backup:  $backup"
    }
    foreach ($c in $changes) {
        if ($PSCmdlet.ShouldProcess($c.Dest, 'Copy from TheRock')) {
            $null = New-Item -ItemType Directory -Path (Split-Path $c.Dest) -Force
            Copy-Item -LiteralPath $c.Source -Destination $c.Dest -Force
            if ((Get-Sha256 $c.Source) -ne (Get-Sha256 $c.Dest)) { throw "Hash check failed after copying $($c.Dest). Run Restore-Backup.ps1." }
        }
    }
    foreach ($s in $stale) {
        if ($PSCmdlet.ShouldProcess($s, 'Remove leftover')) { Remove-Item -LiteralPath $s -Force }
    }
}

# 4. LM Studio's GPU survey looks for HIP 7 in the runtime folder.
Write-Host 'Runtimes:'
foreach ($r in $runtimes) { Set-RuntimeDll $r $srcBin $version $PSCmdlet }

if ($WhatIfPreference) { Write-Host 'WhatIf: nothing was changed.' }
else { Write-Host 'Done. Run .\scripts\Test-Patch.ps1, then open LM Studio and check Settings > Hardware.' }
