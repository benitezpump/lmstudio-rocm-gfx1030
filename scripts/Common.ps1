# Shared helpers. Dot-sourced by the other scripts; does nothing on its own.
$ErrorActionPreference = 'Stop'

$Config = Get-Content (Join-Path $PSScriptRoot '../config/files.json') -Raw | ConvertFrom-Json

function Get-Sha256([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Get-FullPath([string]$Path) {
    $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path).TrimEnd('\', '/')
}

function Test-IsInside([string]$Child, [string]$Parent) {
    $sep = [IO.Path]::DirectorySeparatorChar
    ((Get-FullPath $Child) + $sep).StartsWith((Get-FullPath $Parent) + $sep, [StringComparison]::OrdinalIgnoreCase)
}

function Get-Backends([string]$LMStudioHome) {
    $path = Join-Path (Get-FullPath $LMStudioHome) 'extensions/backends'
    if (-not (Test-Path -LiteralPath $path)) { throw "LM Studio backends folder not found: $path" }
    $path
}

# Every installed ROCm runtime, newest first.
function Get-RocmRuntime([string]$Backends) {
    Get-ChildItem -LiteralPath $Backends -Directory -Filter 'llama.cpp-win-x86_64-amd-rocm-*' | ForEach-Object {
        $file = Join-Path $_.FullName 'backend-manifest.json'
        if (Test-Path -LiteralPath $file) {
            $m = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
            $vendors = @($m.vendor_lib_package_names)
            [pscustomobject]@{
                Version   = [string]$m.version
                Path      = $_.FullName
                Vendor    = $vendors -join ', '
                Supported = ($vendors -contains $Config.vendorPackage) -and (@($m.gpu.targets) -contains $Config.target)
            }
        }
    } | Sort-Object { [version]($_.Version -replace '[^\d.].*$') } -Descending
}

# The supported runtimes the user asked for (all of them when no version is given).
function Select-Runtime([string]$Backends, [string[]]$RuntimeVersion) {
    $all = @(Get-RocmRuntime $Backends)
    if (-not $all) { throw 'No ROCm llama.cpp runtime is installed. Install one from LM Studio > Runtime.' }
    if ($RuntimeVersion) {
        foreach ($v in $RuntimeVersion) {
            $r = $all | Where-Object { $_.Version -eq $v }
            if (-not $r) { throw "ROCm runtime $v is not installed. Installed: $($all.Version -join ', ')" }
            if (-not $r.Supported) { throw "Runtime $v uses vendor '$($r.Vendor)'. This patch only supports $($Config.vendorPackage) with $($Config.target)." }
            $r
        }
        return
    }
    $ok = @($all | Where-Object { $_.Supported })
    if (-not $ok) { throw "No installed runtime uses $($Config.vendorPackage) with $($Config.target). Nothing was changed." }
    $ok
}

function Assert-LMStudioClosed([string]$LMStudioHome) {
    $names = 'LM Studio', 'lms', 'llmster', 'llama-server'
    $running = @(Get-Process | Where-Object {
        ($names -contains $_.ProcessName) -or ($_.Path -and (Test-IsInside $_.Path $LMStudioHome))
    })
    if ($running) {
        $list = ($running | ForEach-Object { "$($_.ProcessName) ($($_.Id))" }) -join ', '
        throw "LM Studio is still running: $list. Quit it from the system tray and try again."
    }
}

function Assert-OutsideLMStudio([string]$Path, [string]$LMStudioHome) {
    if (Test-IsInside $Path $LMStudioHome) { throw "Backups must be stored outside $LMStudioHome. Choose another folder: $Path" }
}

# Which TheRock version a bin folder holds, judged by its HIP DLL. $null if it is not one we know.
function Get-TheRockVersion([string]$Bin) {
    $hash = Get-Sha256 (Join-Path $Bin 'amdhip64_7.dll')
    if (-not $hash) { return $null }
    foreach ($v in $Config.versions.PSObject.Properties) {
        if ($v.Value.sha256.'amdhip64_7.dll' -eq $hash) { return $v.Name }
    }
}

# True when the file is one of ours, from any known TheRock version.
function Test-IsKnownDll([string]$Name, [string]$Hash) {
    @($Config.versions.PSObject.Properties | Where-Object { $_.Value.sha256.$Name -eq $Hash }).Count -gt 0
}

# Puts the HIP 7 DLLs of one TheRock version in a runtime folder. $SourceBin must already be verified.
function Set-RuntimeDll($Runtime, [string]$SourceBin, [string]$Version, $Cmdlet) {
    $sha = $Config.versions.$Version.sha256
    foreach ($name in $Config.runtime) {
        $dest = Join-Path $Runtime.Path $name
        $current = Get-Sha256 $dest
        if ($current -eq $sha.$name) { Write-Host "  ok       $($Runtime.Version)  $name"; continue }
        if ($current -and -not (Test-IsKnownDll $name $current)) {
            throw "Runtime $($Runtime.Version) already has a different $name. LM Studio may now ship its own; not overwriting it."
        }
        if ($Cmdlet.ShouldProcess($dest, "Copy from TheRock $Version")) {
            Copy-Item -LiteralPath (Join-Path $SourceBin $name) -Destination $dest -Force
            if ((Get-Sha256 $dest) -ne $sha.$name) { throw "Hash check failed after copying $dest" }
            Write-Host "  copied   $($Runtime.Version)  $name"
        }
    }
}
