<#
.SYNOPSIS
Lists the models with their own GPU split setting and, with -Model, removes that setting so they use the global one.
.DESCRIPTION
GPU ids can change between sessions. A saved "disabled GPU" id may then point to a card you do want to use.
.EXAMPLE
.\scripts\Repair-GpuSplit.ps1
.EXAMPLE
.\scripts\Repair-GpuSplit.ps1 -Model "*qwen4-35b*" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    # Wildcards matched against the Model column. Without it the script only lists.
    [string[]]$Model,
    [string]$LMStudioHome = (Join-Path $HOME '.lmstudio'),
    [string]$BackupRoot = (Join-Path $HOME 'lmstudio-rocm-backups')
)
. (Join-Path $PSScriptRoot 'Common.ps1')
$key = 'load.gpuSplitConfig'

# Cuts the setting out of the text, leaving the rest of the file exactly as it was.
function Remove-Setting([string]$Text) {
    $at = $Text.IndexOf('"' + $key + '"')
    if ($at -lt 0) { return $Text }
    $stack = New-Object System.Collections.Stack
    $start = -1; $end = -1; $inString = $false
    for ($i = 0; $i -lt $Text.Length; $i++) {
        if ($i -eq $at) { $start = $stack.Peek() }
        $c = $Text[$i]
        if ($inString) {
            if ($c -eq '\') { $i++ } elseif ($c -eq '"') { $inString = $false }
        } elseif ($c -eq '"') { $inString = $true }
        elseif ($c -eq '{') { $stack.Push($i) }
        elseif ($c -eq '}') { if ($stack.Pop() -eq $start) { $end = $i + 1; break } }
    }
    if ($start -lt 0 -or $end -lt 0) { throw 'Unexpected JSON layout.' }
    $before = $Text.Substring(0, $start); $after = $Text.Substring($end)
    if ($after -match '^\s*,\s*') { return $before + $after.Substring($Matches[0].Length) }
    ($before -replace ',\s*$', '') + $after
}

$root = Join-Path (Get-FullPath $LMStudioHome) '.internal/user-concrete-model-default-config'
if (-not (Test-Path -LiteralPath $root)) { throw "Model settings folder not found: $root" }
$found = @(foreach ($f in Get-ChildItem -LiteralPath $root -File -Recurse -Filter '*.json') {
    $text = [IO.File]::ReadAllText($f.FullName)
    $entry = @(($text | ConvertFrom-Json).load.fields) | Where-Object { $_.key -eq $key }
    if ($entry) {
        [pscustomobject]@{
            Model        = $f.FullName.Substring($root.Length + 1) -replace '\.json$'
            Strategy     = $entry.value.strategy
            DisabledGpus = @($entry.value.disabledGpus) -join ','
            Priority     = @($entry.value.priority) -join ','
            File         = $f.FullName
        }
    }
})
if (-not $found) { Write-Host 'No model has its own GPU split setting.'; return }
if (-not $Model) {
    $found | Format-Table Model, Strategy, DisabledGpus, Priority -AutoSize | Out-String -Width 200 | Write-Host
    Write-Host 'To reset one: .\scripts\Repair-GpuSplit.ps1 -Model "*name*"'
    return
}

$selected = @($found | Where-Object { $m = $_.Model; @($Model | Where-Object { $m -like $_ }).Count -gt 0 })
if (-not $selected) { throw "No model with its own GPU split setting matches: $($Model -join ', ')" }
Assert-OutsideLMStudio $BackupRoot $LMStudioHome
if (-not $WhatIfPreference) { Assert-LMStudioClosed $LMStudioHome }
$backup = Join-Path (Get-FullPath $BackupRoot) ('model-config-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
foreach ($s in $selected) {
    if (-not $PSCmdlet.ShouldProcess($s.Model, "Remove $key")) { continue }
    $old = [IO.File]::ReadAllText($s.File)
    $new = Remove-Setting $old
    $count = { param($t) @(($t | ConvertFrom-Json).load.fields).Count }
    if ((& $count $new) -ne (& $count $old) - 1) { throw "Unexpected result for $($s.Model); file not changed." }
    $copy = Join-Path $backup ($s.Model + '.json')
    $null = New-Item -ItemType Directory -Path (Split-Path $copy) -Force
    Copy-Item -LiteralPath $s.File -Destination $copy
    [IO.File]::WriteAllText($s.File, $new, (New-Object Text.UTF8Encoding $false))
    Write-Host "Reset: $($s.Model)"
}
if (-not $WhatIfPreference) { Write-Host "Backup: $backup" }
