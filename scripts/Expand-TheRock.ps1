<#
.SYNOPSIS
Extracts from the TheRock archive only the files this patch needs.
.EXAMPLE
.\scripts\Expand-TheRock.ps1 -Archive "$HOME\Downloads\therock-dist-windows-gfx103X-all-10.1.0.tar.gz"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Archive,
    [string]$Destination = (Join-Path $PSScriptRoot '../therock')
)
. (Join-Path $PSScriptRoot 'Common.ps1')

$Archive = Get-FullPath $Archive
$Destination = Get-FullPath $Destination
if (-not (Test-Path -LiteralPath $Archive)) { throw "Archive not found: $Archive" }
if ((Test-Path -LiteralPath $Destination) -and (Get-ChildItem -LiteralPath $Destination -Force)) {
    throw "Destination is not empty: $Destination"
}
$null = New-Item -ItemType Directory -Path $Destination -Force

Write-Host 'Reading the archive index (this takes a while)...'
$index = & tar -tf $Archive
if ($LASTEXITCODE) { throw 'tar could not read the archive.' }
$dlls = @($Config.versions.PSObject.Properties | ForEach-Object { $_.Value.vendorBin.source } | Select-Object -Unique)
$t = [regex]::Escape($Config.target)
$wanted = @($index | Where-Object {
    ($_ -match '^(\./)?([^/]+/)?bin/([^/]+)$' -and $dlls -contains $Matches[3]) -or
    $_ -match "^(\./)?([^/]+/)?bin/rocblas/library/[^/]*$t[^/]*$" -or
    $_ -match "^(\./)?([^/]+/)?\.kpack/[^/]*$t[^/]*$"
})
if (-not $wanted) { throw 'The archive does not contain the expected files.' }

$list = [IO.Path]::GetTempFileName()
try {
    [IO.File]::WriteAllText($list, ($wanted -join "`n") + "`n")
    Write-Host "Extracting $($wanted.Count) files..."
    & tar -xf $Archive -C $Destination -T $list
    if ($LASTEXITCODE) { throw 'tar could not extract the files.' }
    # Some archives wrap everything in one top folder; move its contents up.
    if (-not (Test-Path -LiteralPath (Join-Path $Destination 'bin'))) {
        $top = @(Get-ChildItem -LiteralPath $Destination -Directory -Force)[0].FullName
        Get-ChildItem -LiteralPath $top -Force | Move-Item -Destination $Destination
        Remove-Item -LiteralPath $top
    }
} finally { Remove-Item -LiteralPath $list }

Write-Host "Done: $Destination"
Write-Host "Next: .\scripts\Install-Patch.ps1 -TheRockPath `"$Destination`" -WhatIf"
