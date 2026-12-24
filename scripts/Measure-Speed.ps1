<#
.SYNOPSIS
Measures every model on each GPU alone and on all of them together, with every patched runtime, and saves a table.
.DESCRIPTION
Runs LM Studio's own engine directly, so it does not change any file of LM Studio.
Results go to docs\measurements.csv (all the data), docs\measurements.md (the index) and docs\measurements\ (a page for each model).
Each result is saved as soon as it is ready. If you stop the script, run it again and it continues where it was.

For each test it saves the time to first token (TTFT), the prefill speed (reading the prompt), the decode speed
(writing the answer) and the VRAM of each card. Everything else uses the engine defaults, without vision.
.EXAMPLE
.\scripts\Measure-Speed.ps1 -ListOnly
.EXAMPLE
.\scripts\Measure-Speed.ps1 -Model "*gpt-oss*" -RuntimeVersion 2.90.0 -Context 8192, 65536
.EXAMPLE
.\scripts\Measure-Speed.ps1 -Context 65536 -PromptTokens 12000, 48000
.EXAMPLE
.\scripts\Measure-Speed.ps1 -Speculative MTP, DFlash
.EXAMPLE
.\scripts\Measure-Speed.ps1 -RuntimeVersion 2.90.0 -VulkanVersion 2.90.0 -TheRockPath .\therock, .\therock-7.14.0
#>
[CmdletBinding()]
param(
    # Wildcards matched against publisher/folder/file. Default: every model.
    [string[]]$Model = '*',
    # ROCm runtimes. Default: every patched one.
    [string[]]$RuntimeVersion,
    # Vulkan runtimes to compare with. Default: none.
    [string[]]$VulkanVersion,
    # TheRock folders to compare (they contain bin\ and .kpack\). Default: the version installed in LM Studio.
    # Other versions run from temporary links, so LM Studio is not modified.
    [string[]]$TheRockPath,
    [int[]]$Context = 8192,
    # Approximate length of the prompt.
    [int[]]$PromptTokens = 1700,
    # Speculative decoding: None, MTP (built into some models) or DFlash (needs its draft model in the models folder).
    [ValidateSet('None', 'MTP', 'DFlash')][string[]]$Speculative = 'None',
    # Corrects the PCIe link of a card when Windows reports it wrong: @{ 'AMD Radeon RX 6800' = 'PCIe 4.0 x4' }
    [hashtable]$Pcie = @{},
    [int]$Runs = 3,
    [int]$Tokens = 400,
    # Also measures on one card the models that do not fit in it. The engine leaves the rest on the CPU.
    [switch]$AllowCpu,
    # Shows what would be measured and stops.
    [switch]$ListOnly,
    # Only writes the tables again from the CSV.
    [switch]$TableOnly,
    # Measures again the tests that are already in the CSV.
    [switch]$Force,
    [int]$Port = 18099,
    [string]$Output = (Join-Path $PSScriptRoot '../docs/measurements.csv'),
    [string]$LMStudioHome = (Join-Path $HOME '.lmstudio'),
    [string]$ModelsFolder = (Join-Path $LMStudioHome 'models')
)
. (Join-Path $PSScriptRoot 'Common.ps1')
$invariant = [Globalization.CultureInfo]::InvariantCulture
$utf8 = New-Object Text.UTF8Encoding $false
$Output = Get-FullPath $Output
$url = "http://127.0.0.1:$Port"
$log = Join-Path ([IO.Path]::GetTempPath()) 'lmstudio-rocm-speed.log'
[Net.ServicePointManager]::Expect100Continue = $false   # it would add a delay to the time to first token

function Format-Number($Value, [int]$Digits = 1) { [math]::Round([double]$Value, $Digits).ToString($invariant) }
function Get-Median($Values) { $s = @($Values | Sort-Object); $s[[math]::Floor($s.Count / 2)] }

# --- What to measure -------------------------------------------------------

# "Qwen3.6-35B-A3B-UD-IQ4_XS" -> name and quantization.
function Split-ModelName([string]$Base) {
    if ($Base -match '(?i)^(.+?)[-_.]((?:UD-|INT4-|GSQ-RCO-)?(?:IQ|TQ|Q)\d\w*|MXFP4|BF16|F16|F32)(.*)$') { return ($Matches[1] + $Matches[3]), $Matches[2] }
    $Base, 'unknown'
}

# The metadata at the start of the file says if the model has MTP layers.
function Test-Mtp([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    try { $bytes = New-Object byte[] 1048576; $n = $stream.Read($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
    $key = 'nextn_predict_layers'
    $at = [Text.Encoding]::GetEncoding(28591).GetString($bytes, 0, $n).IndexOf($key, [StringComparison]::Ordinal)
    $at -ge 0 -and $at + $key.Length + 8 -le $n -and [BitConverter]::ToUInt32($bytes, $at + $key.Length + 4) -gt 0
}

function Get-Model {
    $files = @(Get-ChildItem -LiteralPath $ModelsFolder -Recurse -File -Filter '*.gguf')
    $drafts = @($files | Where-Object { $_.Name -like 'dflash-*' })
    foreach ($f in $files) {
        # Vision parts, draft models and the second and later parts of split models are not models on their own.
        if ($f.Name -match '^(mmproj|dflash|dspark|mtp)-' -or ($f.Name -match '-(\d{5})-of-\d{5}\.gguf$' -and $Matches[1] -ne '00001')) { continue }
        $rel = $f.FullName.Substring((Get-FullPath $ModelsFolder).Length + 1).Replace('\', '/')
        if (@($Model | Where-Object { $rel -like $_ }).Count -eq 0) { continue }
        $size = $f.Length
        $base = $f.BaseName
        if ($base -match '^(.+)-00001-of-(\d{5})$') {
            $base = $Matches[1]
            $size = (Get-ChildItem -LiteralPath $f.DirectoryName -File | Where-Object { $_.Name -like "$base-*-of-*.gguf" } | Measure-Object Length -Sum).Sum
        }
        $name, $quant = Split-ModelName $base
        $draft = @($drafts | Where-Object { (Split-ModelName ($_.BaseName -replace '^dflash-'))[0] -eq $name })[0]
        [pscustomobject]@{
            Path = $f.FullName; File = $rel; Name = $name; Quant = $quant; SizeGB = $size / 1GB
            Publisher = if ($rel.Contains('/')) { $rel.Split('/')[0] } else { 'unknown' }
            Mtp = Test-Mtp $f.FullName; DFlash = if ($draft) { $draft.FullName }; DraftGB = if ($draft) { $draft.Length / 1GB } else { 0 }
        }
    }
}

# A second name for the same file; a copy when the temporary folder is on another drive.
function New-Link([string]$Source, [string]$Dest) {
    try { $null = New-Item -ItemType HardLink -Path $Dest -Value $Source } catch { Copy-Item -LiteralPath $Source -Destination $Dest }
}

# Every combination of runtime and TheRock version, ready to run.
function Get-Engine([string]$Backends, [string]$Stage) {
    $runtimes = @(Select-Runtime $Backends $RuntimeVersion)
    $vendor = Join-Path $Backends "vendor/$($Config.vendorPackage)"
    $installed = Get-TheRockVersion (Join-Path $vendor 'bin')
    $sources = if ($TheRockPath) { @($TheRockPath | ForEach-Object { Get-FullPath $_ }) } else { , $vendor }
    foreach ($source in $sources) {
        $bin = Join-Path $source 'bin'
        $version = Get-TheRockVersion $bin
        if (-not $version) {
            if ($TheRockPath) { throw "No tested TheRock version found in $bin" }
            throw 'The vendor package is not patched. Run Install-Patch.ps1 first, or use -TheRockPath.'
        }
        if ($version -eq $installed) {
            foreach ($r in $runtimes) {
                if ((Get-TheRockVersion $r.Path) -ne $version) { throw "Runtime $($r.Version) does not have TheRock $version. Run Update-Runtime.ps1 first." }
                [pscustomobject]@{ Backend = 'ROCm'; Version = $r.Version; TheRock = $version; Exe = Join-Path $r.Path 'llama-server.exe'; Libs = Join-Path $vendor 'bin' }
            }
            continue
        }
        $rock = $Config.versions.$version
        $libs = Join-Path $Stage "$version/bin"
        $null = New-Item -ItemType Directory -Force -Path (Join-Path $libs 'rocblas/library'), (Join-Path $Stage "$version/.kpack")
        foreach ($f in $rock.vendorBin) {
            $file = Join-Path $bin $f.source
            if ((Get-Sha256 $file) -ne $rock.sha256.($f.source)) { throw "$file does not match $($rock.package)" }
            New-Link $file (Join-Path $libs $f.dest)
        }
        foreach ($dir in 'bin/rocblas/library', '.kpack') {
            Get-ChildItem -LiteralPath (Join-Path $source $dir) -File -Force | Where-Object { $_.Name -like "*$($Config.target)*" } |
                ForEach-Object { New-Link $_.FullName (Join-Path $Stage "$version/$dir/$($_.Name)") }
        }
        foreach ($r in $runtimes) {
            # Windows looks for DLLs next to the program first, so the ones of the installed TheRock are left out.
            $copy = Join-Path $Stage "$version/runtime-$($r.Version)"
            $null = New-Item -ItemType Directory -Path $copy
            Get-ChildItem -LiteralPath $r.Path -File | Where-Object { $Config.runtime -notcontains $_.Name } | ForEach-Object { New-Link $_.FullName (Join-Path $copy $_.Name) }
            [pscustomobject]@{ Backend = 'ROCm'; Version = $r.Version; TheRock = $version; Exe = Join-Path $copy 'llama-server.exe'; Libs = $libs }
        }
    }
    foreach ($v in $VulkanVersion) {
        $path = Join-Path $Backends "llama.cpp-win-x86_64-vulkan-avx2-$v"
        if (-not (Test-Path -LiteralPath $path)) { throw "Vulkan runtime $v is not installed. Install it from LM Studio > Runtime." }
        $package = @((Get-Content -LiteralPath (Join-Path $path 'backend-manifest.json') -Raw | ConvertFrom-Json).vendor_lib_package_names)[0]
        [pscustomobject]@{ Backend = 'Vulkan'; Version = $v; TheRock = '-'; Exe = Join-Path $path 'llama-server.exe'; Libs = Join-Path $Backends "vendor/$package" }
    }
}

function Use-Engine($Engine) { $env:PATH = $Engine.Libs + [IO.Path]::PathSeparator + $oldPath }

# GPUs as the engine numbers them now. Integrated ones ("AMD Radeon(TM) Graphics") are left out.
function Get-EngineGpu($Engine) {
    Use-Engine $Engine
    $env:HIP_VISIBLE_DEVICES = $null
    $ErrorActionPreference = 'Continue'   # the engine logs to stderr
    & $Engine.Exe --list-devices 2>&1 | ForEach-Object {
        if ("$_" -match '^\s*(?:ROCm|Vulkan)(\d+): (.+?) \((\d+) MiB' -and $Matches[2] -notmatch 'Graphics$') {
            [pscustomobject]@{ Id = $Matches[1]; Name = $Matches[2]; VramGB = [int]$Matches[3] / 1024 }
        }
    }
}

# --- The PC ----------------------------------------------------------------

# Slowest PCIe link that Windows reports between the card and the CPU. The card itself always says x16, because of its
# internal bridge, and some PCs do not report the rest. Check it against the motherboard manual.
function Get-Pcie([string]$GpuName) {
    if ($Pcie[$GpuName]) { return $Pcie[$GpuName] }
    if (-not (Get-Command Get-PnpDeviceProperty -ErrorAction SilentlyContinue)) { return 'unknown' }
    $links = foreach ($d in Get-PnpDevice -Class Display -PresentOnly | Where-Object { $_.FriendlyName -eq $GpuName }) {
        $id = $d.InstanceId; $worst = $null
        while ($id -like 'PCI\*') {
            $p = @{}
            Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_PciDevice_CurrentLinkWidth', 'DEVPKEY_PciDevice_CurrentLinkSpeed', 'DEVPKEY_Device_Parent' -ErrorAction SilentlyContinue |
                ForEach-Object { $p[$_.KeyName] = $_.Data }
            $w = $p['DEVPKEY_PciDevice_CurrentLinkWidth']; $s = $p['DEVPKEY_PciDevice_CurrentLinkSpeed']
            if ($w -and $s) {
                $speed = [int]$w * [math]::Pow(2, [int]$s)
                if (-not $worst -or $speed -lt $worst.Speed) { $worst = @{ Speed = $speed; Text = "PCIe $s.0 x$w" } }
            }
            $id = $p['DEVPKEY_Device_Parent']
        }
        if ($worst) { $worst.Text }
    }
    if ($links) { @($links | Select-Object -Unique) -join ' / ' } else { 'unknown' }
}

function Get-PcInfo {
    $i = [ordered]@{ cpu = 'unknown'; ram = 'unknown'; motherboard = 'unknown'; os = 'unknown'; driver = 'unknown'; lmstudio = 'unknown' }
    if (Get-Command Get-CimInstance -ErrorAction SilentlyContinue) {
        $i.cpu = @(Get-CimInstance Win32_Processor)[0].Name.Trim()
        $mem = @(Get-CimInstance Win32_PhysicalMemory)
        $i.ram = '{0} GB ({1} x {2} GB) {3} MT/s' -f (($mem | Measure-Object Capacity -Sum).Sum / 1GB), $mem.Count, ($mem[0].Capacity / 1GB), $mem[0].ConfiguredClockSpeed
        $b = Get-CimInstance Win32_BaseBoard; $i.motherboard = "$($b.Manufacturer) $($b.Product)"
        $o = Get-CimInstance Win32_OperatingSystem; $i.os = "$($o.Caption) $($o.Version)"
        $i.driver = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name -like '*Radeon*' })[0].DriverVersion
        $app = Join-Path $env:LOCALAPPDATA 'Programs\LM Studio\LM Studio.exe'
        if (Test-Path -LiteralPath $app) { $i.lmstudio = (Get-Item -LiteralPath $app).VersionInfo.ProductVersion }
    }
    $i
}

# --- One test --------------------------------------------------------------

# About $Length tokens: a repeated sentence and a question.
function Get-Prompt([int]$Length) {
    ('The quick brown fox jumps over the lazy dog while the engineer reviews the design of the system. ' * [math]::Max(1, [math]::Round(($Length - 10) / 19))) + "`nWrite a detailed explanation of abstract classes:"
}

# Sends the prompt and reads the answer as it is written, to time the first token.
function Send-Prompt([string]$Prompt, [int]$Count) {
    $json = @{ prompt = $Prompt; n_predict = $Count; temperature = 0; ignore_eos = $true; cache_prompt = $false; stream = $true } | ConvertTo-Json
    $bytes = [Text.Encoding]::UTF8.GetBytes($json)
    $request = [Net.WebRequest]::Create("$url/completion")
    $request.Method = 'POST'; $request.ContentType = 'application/json'; $request.Proxy = $null
    $request.Timeout = 3600000; $request.ReadWriteTimeout = 3600000; $request.ContentLength = $bytes.Length
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $body = $request.GetRequestStream(); $body.Write($bytes, 0, $bytes.Length); $body.Close()
    $response = $request.GetResponse()
    try {
        $reader = New-Object IO.StreamReader($response.GetResponseStream(), [Text.Encoding]::UTF8)
        $ttft = $null; $last = $null
        while ($null -ne ($line = $reader.ReadLine())) {
            if (-not $line.StartsWith('data: {')) { continue }
            if ($null -eq $ttft -and $line -notmatch '"content":\s*""') { $ttft = $clock.Elapsed.TotalSeconds }
            $last = $line
        }
    } finally { $response.Close() }
    $timings = if ($last) { ($last.Substring(6) | ConvertFrom-Json).timings }
    if (-not $timings) { throw 'the engine stopped answering' }
    [pscustomobject]@{ Ttft = $ttft; Seconds = $clock.Elapsed.TotalSeconds; Timings = $timings }
}

# GB that the engine uses now on each card, and the part that overflowed to RAM ("shared"). From the Windows counters.
function Get-Vram([int]$Id, [string[]]$Names) {
    $none = @{ vram_gb = 'unknown'; shared_gb = 'unknown' }
    if (-not (Get-Command Get-CimInstance -ErrorAction SilentlyContinue)) { return $none }
    try {
        $rows = @(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUProcessMemory | Where-Object { $_.Name -like "pid_${Id}_*" })
        if (-not $rows) { return $none }
        # Card name of each adapter id. The registry keeps old entries, so the most recent one wins.
        $card = @{}
        Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\DirectX' | ForEach-Object { Get-ItemProperty -LiteralPath $_.PSPath } | Where-Object { $_.AdapterLuid } | Sort-Object LastSeen |
            ForEach-Object { $card['luid_0x{0:x8}_0x{1:x8}' -f ($_.AdapterLuid -shr 32), ($_.AdapterLuid -band 4294967295)] = $_.Description }
        $used = foreach ($n in $Names) {
            $sum = 0
            foreach ($x in $rows) { if ($x.Name -match '(?i)luid_0x\w{8}_0x\w{8}' -and $card[$Matches[0].ToLowerInvariant()] -eq $n) { $sum += $x.DedicatedUsage } }
            Format-Number ($sum / 1GB)
        }
        @{ vram_gb = $used -join ' + '; shared_gb = Format-Number (($rows | Measure-Object SharedUsage -Sum).Sum / 1GB) }
    } catch { $none }
}

function Stop-Engine($Process) {
    if (-not $Process.HasExited) { $Process.Kill() }
    $Process.WaitForExit()
    Start-Sleep -Seconds 3
}

function Start-Engine($Test, [bool]$AllOnGpu) {
    Use-Engine $Test.Engine
    if ($Test.Engine.Backend -eq 'ROCm') {
        $env:HIP_VISIBLE_DEVICES = $Test.Gpus.Id -join ','   # hides the integrated GPU; the rest are renumbered from 0
        $device = @(0..($Test.Gpus.Count - 1) | ForEach-Object { "ROCm$_" }) -join ','
    } else {
        $env:HIP_VISIBLE_DEVICES = $null
        $device = @($Test.Gpus | ForEach-Object { "Vulkan$($_.Id)" }) -join ','
    }
    $arguments = "-m `"$($Test.Model.Path)`" -c $($Test.Context) -np 1 --device $device --host 127.0.0.1 --port $Port"
    if ($AllOnGpu) { $arguments += ' -ngl 99' }   # without it the engine decides what fits and leaves the rest on the CPU
    if ($Test.Speculative -eq 'MTP') { $arguments += ' --spec-type draft-mtp' }
    if ($Test.Speculative -eq 'DFlash') { $arguments += " --spec-type draft-dflash2 --model-draft `"$($Test.Model.DFlash)`" --spec-draft-device $device" }
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $p = Start-Process -FilePath $Test.Engine.Exe -ArgumentList $arguments -NoNewWindow -PassThru -RedirectStandardError $log -RedirectStandardOutput "$log.out"
    $null = $p.Handle   # keeps ExitCode available in PowerShell 5.1
    $ready = $false
    try {
        while (-not $p.HasExited -and $clock.Elapsed.TotalMinutes -lt 10) {
            try { if ((Invoke-RestMethod "$url/health" -TimeoutSec 3).status -eq 'ok') { $ready = $true; break } } catch { Write-Verbose 'Loading...' }
            Start-Sleep -Milliseconds 500
        }
        if (-not $ready) {
            if ($p.HasExited) { throw "engine closed with code $($p.ExitCode)" } else { throw 'not loaded after 10 minutes' }
        }
        @{ Process = $p; Seconds = $clock.Elapsed.TotalSeconds }
    } finally { if (-not $ready) { Stop-Engine $p } }   # also when the user stops the script
}

function Measure-Test($Test) {
    $onGpu = $Test.Fits
    try { $engine = Start-Engine $Test $onGpu }
    catch {
        if (-not $onGpu) { throw }
        Write-Host '       It does not fit in VRAM; trying with part of it on the CPU.'
        $onGpu = $false
        $engine = Start-Engine $Test $false
    }
    try {
        $build = try { (Invoke-RestMethod "$url/props" -TimeoutSec 10).build_info } catch { 'unknown' }
        $warm = (Send-Prompt (Get-Prompt 200) 64).Timings
        # Very slow combinations get one shorter run, so they do not take hours.
        $slow = $warm.predicted_per_second -lt 15
        $n = if ($slow) { 1 } else { $Runs }
        $count = if ($slow) { [math]::Min(128, $Tokens) } else { $Tokens }
        $text = Get-Prompt $Test.PromptTokens
        $link = @($Test.Gpus | ForEach-Object { Get-Pcie $_.Name }) -join ' + '   # read now: idle cards lower their link speed
        $results = @()
        while ($results.Count -lt $n) {
            $results += Send-Prompt $text $count
            if ($results[0].Seconds -gt 90) { break }
        }
        $t = @($results | ForEach-Object { $_.Timings })
        $row = @{
            engine_build = "$build"; pcie = $link; load_seconds = Format-Number $engine.Seconds
            offload = if ($onGpu) { 'GPU' } else { 'GPU + CPU' }
            prompt_tokens = "$($t[0].prompt_n)"; generated_tokens = "$count"; runs = "$($results.Count)"
            ttft_seconds = Format-Number (Get-Median @($results | ForEach-Object { $_.Ttft })) 2
            prefill_tps = Format-Number (Get-Median $t.prompt_per_second)
            decode_tps = Format-Number (Get-Median $t.predicted_per_second)
            decode_min = Format-Number ($t.predicted_per_second | Measure-Object -Minimum).Minimum
            decode_max = Format-Number ($t.predicted_per_second | Measure-Object -Maximum).Maximum
        }
        $drafted = ($t | ForEach-Object { $_.draft_n } | Measure-Object -Sum).Sum
        if ($drafted) { $row.draft_accepted = (Format-Number (100 * ($t | ForEach-Object { $_.draft_n_accepted } | Measure-Object -Sum).Sum / $drafted) 0) + ' %' }
        $vram = Get-Vram $engine.Process.Id $Test.Gpus.Name
        foreach ($k in $vram.Keys) { $row[$k] = $vram[$k] }
        $row
    } finally { Stop-Engine $engine.Process }
}

# --- Results ---------------------------------------------------------------

$columns = 'date', 'status', 'model', 'publisher', 'quantization', 'size_gb', 'context', 'prompt_tokens', 'speculative',
    'backend', 'runtime', 'engine_build', 'therock', 'gpus', 'gpu_count', 'pcie', 'offload',
    'ttft_seconds', 'prefill_tps', 'decode_tps', 'decode_min', 'decode_max', 'draft_accepted', 'vram_gb', 'shared_gb', 'load_seconds',
    'generated_tokens', 'runs', 'driver', 'lmstudio', 'os', 'cpu', 'ram', 'motherboard', 'prompt_size', 'file'

function Get-Key($Row) { @($Row.backend, $Row.runtime, $Row.therock, $Row.driver, $Row.file, $Row.context, $Row.prompt_size, $Row.speculative, $Row.gpus) -join '|' }

function Save-Row($Values) {
    $row = [pscustomobject]$Values | Select-Object $columns
    $lines = @($row | ConvertTo-Csv -NoTypeInformation)
    if (-not (Test-Path -LiteralPath $Output)) {
        $null = New-Item -ItemType Directory -Path (Split-Path $Output) -Force
        [IO.File]::WriteAllText($Output, $lines[0] + "`n", $utf8)
    }
    [IO.File]::AppendAllText($Output, $lines[1] + "`n", $utf8)
}

function Read-Number([string]$Text) { [double]::Parse($Text, $invariant) }

# One table for one metric: a row per engine and a column per card or group of cards. The best of each runtime is in bold.
function Add-Metric($Lines, $Rows, [string]$Title, [string]$Column, [bool]$HighIsBetter) {
    $sets = @($Rows | Sort-Object @{ e = { [int]$_.gpu_count } }, @{ e = { $_.gpus }; Descending = $true } | ForEach-Object { $_.gpus } | Select-Object -Unique)
    $heads = foreach ($s in $sets) {
        $cpu = if (@($Rows | Where-Object { $_.gpus -eq $s -and $_.offload -eq 'GPU + CPU' }).Count) { ' + CPU' } else { '' }
        ($s -replace 'AMD Radeon ', '') + $cpu
    }
    $Lines.Add(''); $Lines.Add("**$Title**"); $Lines.Add('')
    $Lines.Add("| Runtime | Engine | $($heads -join ' | ') |")
    $Lines.Add('|---|---|' + ('---:|' * $sets.Count))
    foreach ($runtime in $Rows | Group-Object runtime | Sort-Object { [version]$_.Name } -Descending) {
        $best = @{}
        foreach ($s in $sets) {
            $values = @($runtime.Group | Where-Object { $_.gpus -eq $s -and $_.status -eq 'ok' } | ForEach-Object { Read-Number $_.$Column })
            if ($values.Count -gt 1) { $x = $values | Measure-Object -Maximum -Minimum; $best[$s] = if ($HighIsBetter) { $x.Maximum } else { $x.Minimum } }
        }
        $order = $runtime.Group | Sort-Object backend, @{ e = { $_.therock -replace '^-$', '0.0' -as [version] }; Descending = $true }
        foreach ($name in $order | ForEach-Object { "$($_.backend)|$($_.therock)" } | Select-Object -Unique) {
            $backend, $rock = $name.Split('|')
            $cells = foreach ($s in $sets) {
                $x = @($runtime.Group | Where-Object { $_.gpus -eq $s -and $_.backend -eq $backend -and $_.therock -eq $rock })[0]
                if (-not $x) { '' } elseif ($x.status -ne 'ok') { 'failed' }
                elseif ($best.ContainsKey($s) -and (Read-Number $x.$Column) -eq $best[$s]) { "**$($x.$Column)**" } else { $x.$Column }
            }
            $label = if ($backend -eq 'ROCm') { "ROCm, TheRock $rock" } else { $backend }
            $Lines.Add("| $($runtime.Name) | $label | $(@($cells) -join ' | ') |")
        }
    }
}

function Get-PcKey($Row) { @($Row.cpu, $Row.ram, $Row.motherboard, $Row.os, $Row.driver) -join '|' }

# "short message (1.7k)", "long message (48k)", "short message (1.7k) with MTP"
function Get-Kind($Row) {
    $size = [int]$Row.prompt_size
    $text = "$(if ($size -lt 8000) { 'short' } else { 'long' }) message ($([math]::Round($size / 1000, 1).ToString($invariant))k)"
    if ([int]$Row.context -ne $(if ($size -lt 8000) { 8192 } else { 65536 })) { $text += ", $([int]$Row.context / 1024)k context" }
    if ($Row.speculative -ne 'None') { $text += " with $($Row.speculative)" }
    $text
}

# The latest result of each test, as Markdown: an index and a page for each model.
function Write-Table {
    if (-not (Test-Path -LiteralPath $Output)) { return }
    $latest = [ordered]@{}
    foreach ($r in Import-Csv -LiteralPath $Output) { $latest[(Get-Key $r)] = $r }
    $leaf = Split-Path $Output -Leaf
    $md = New-Object Collections.Generic.List[string]
    foreach ($l in '# Measurements', '', "Generated by ``scripts/Measure-Speed.ps1``; do not edit. The full data of each test is in [$leaf]($leaf).", '',
        '## How to read the tables', '',
        'There is a page for each model, and each page has a section for each kind of message. For example, "long message (48k)" had about 48,000 tokens. The context is the room that the model had for the message and the answer. A token is about three quarters of a word.', '',
        'Each section has three tables, with the same rows and columns:', '',
        '| Table | What it measures | Better |', '|---|---|---|',
        '| **Decode** | How fast the model writes the answer, in tokens per second | Higher |',
        '| **Prefill** | How fast it reads your message, in tokens per second | Higher |',
        '| **TTFT** (time to first token) | How long you wait until the answer starts, in seconds. It is almost all prefill | Lower |', '',
        '- **Rows**: one for each engine. *Runtime* is the LM Studio version of the engine; *TheRock* is the version of the AMD libraries it used. Vulkan does not use them.',
        '- **Columns**: the card that ran the model. *A + B* means it was split between two cards. *+ CPU* means it did not fit in VRAM, at least with one engine, and part of it ran on the processor, which is slower.',
        '- **Bold**: the best engine of each runtime version. Differences below 5 % can be normal variation.',
        '- **VRAM**: the memory of each card in use during the test, in the same order as the cards. If the shared memory is above 1 GB, the model overflowed to the RAM and that result is slower than it could be.', '',
        'Every value is the median of 3 runs, or a single run in the slowest tests. The answer always has a fixed length: 400 tokens, or 128 in the slowest tests. The vision module of the models was not loaded.') { $md.Add($l) }
    $pages = [IO.Path]::ChangeExtension($Output, $null).TrimEnd('.')
    $null = New-Item -ItemType Directory -Path $pages -Force
    $folder = Split-Path $pages -Leaf
    $rowsByModel = $latest.Values | Sort-Object model, publisher, quantization, { [int]$_.context }, { [int]$_.prompt_size }, { $_.speculative -ne 'None' }, speculative
    $md.Add(''); $md.Add('## Models'); $md.Add('')
    $md.Add('| Model | Publisher | Quantization | Size | Messages measured | Tests |'); $md.Add('|---|---|---|---:|---|---:|')
    foreach ($file in $rowsByModel | ForEach-Object { $_.file } | Select-Object -Unique) {
        $all = @($rowsByModel | Where-Object { $_.file -eq $file })
        $x = $all[0]
        $name = ("$($x.model)-$($x.quantization)" -replace '[^\w.-]', '-').ToLowerInvariant() + '.md'
        $kinds = @($all | ForEach-Object { (Get-Kind $_) } | Select-Object -Unique)
        $md.Add("| [$($x.model)]($folder/$name) | $($x.publisher) | $($x.quantization) | $($x.size_gb) GB | $($kinds -join '; ') | $($all.Count) |")

        $page = New-Object Collections.Generic.List[string]
        $page.Add("# $($x.model)"); $page.Add('')
        $page.Add("By $($x.publisher). Quantization $($x.quantization), $($x.size_gb) GB."); $page.Add('')
        $page.Add("[How to read the tables](../$folder.md#how-to-read-the-tables) - [All the models](../$folder.md#models)")
        foreach ($pc in $all | Group-Object { Get-PcKey $_ }) {
            $f = @($pc.Group)[-1]
            $page.Add(''); $page.Add("## $($f.cpu), driver $($f.driver)")
            foreach ($kind in $pc.Group | ForEach-Object { (Get-Kind $_) } | Select-Object -Unique) {
                $rows = @($pc.Group | Where-Object { (Get-Kind $_) -eq $kind })
                $page.Add(''); $page.Add("### $($kind.Substring(0, 1).ToUpperInvariant() + $kind.Substring(1))"); $page.Add('')
                $page.Add("$($rows[0].prompt_tokens) tokens in the message, $([int]$rows[0].context / 1024)k context.")
                Add-Metric $page $rows 'Decode, tokens/s (higher is better)' 'decode_tps' $true
                Add-Metric $page $rows 'Prefill, tokens/s (higher is better)' 'prefill_tps' $true
                Add-Metric $page $rows 'TTFT, seconds (lower is better)' 'ttft_seconds' $false
                $memory = @($rows | Where-Object { $_.status -eq 'ok' -and $_.vram_gb -ne 'unknown' } | Group-Object gpus, backend | ForEach-Object {
                    $v = @($_.Group)[0]; "- $($v.gpus -replace 'AMD Radeon ', ''), $($v.backend): $($v.vram_gb) GB, and $($v.shared_gb) GB of shared memory (RAM)" })
                if ($memory) { $page.Add(''); $page.Add('**VRAM**'); $page.Add(''); foreach ($l in $memory) { $page.Add($l) } }
            }
        }
        [IO.File]::WriteAllText((Join-Path $pages $name), ($page -join "`n") + "`n", $utf8)
    }
    $md.Add(''); $md.Add('## PC')
    foreach ($pc in $latest.Values | Group-Object { Get-PcKey $_ }) {
        $f = @($pc.Group)[-1]
        $md.Add(''); $md.Add("- CPU: $($f.cpu)"); $md.Add("- RAM: $($f.ram)"); $md.Add("- Motherboard: $($f.motherboard)")
        foreach ($g in $pc.Group | Where-Object { $_.gpu_count -eq '1' -and $_.pcie } | Group-Object gpus) { $md.Add("- $($g.Name): $(@($g.Group)[-1].pcie)") }
        $md.Add("- Display driver: $($f.driver)"); $md.Add("- System: $($f.os), LM Studio $($f.lmstudio)")
    }
    [IO.File]::WriteAllText([IO.Path]::ChangeExtension($Output, '.md'), ($md -join "`n") + "`n", $utf8)
}

# --- Main ------------------------------------------------------------------

if ($TableOnly) { Write-Table; return }
$backends = Get-Backends $LMStudioHome
$models = @(Get-Model | Sort-Object SizeGB)
if (-not $models) { throw "No model matches: $($Model -join ', ')" }
if (-not $ListOnly) { Assert-LMStudioClosed $LMStudioHome }

# A CSV from an older version of this script has other columns: keep it apart.
if (Test-Path -LiteralPath $Output) {
    $header = @(Get-Content -LiteralPath $Output -TotalCount 1)[0] -replace '"', ''
    if ($header -ne ($columns -join ',')) {
        if ($ListOnly) { Write-Host 'The CSV has the columns of an older version. It will be kept apart when you measure.'; $Force = $true }
        else {
            $old = [IO.Path]::ChangeExtension($Output, "$(Get-Date -Format 'yyyyMMdd-HHmmss').old.csv")
            Move-Item -LiteralPath $Output -Destination $old
            Write-Host "The columns have changed. The previous results are now in $old"
        }
    }
}
$pc = Get-PcInfo
$done = @{}
if ((Test-Path -LiteralPath $Output) -and -not $Force) {
    foreach ($row in Import-Csv -LiteralPath $Output) { if ($row.status -eq 'ok') { $done[(Get-Key $row)] = $true } }
}
$oldPath = $env:PATH; $oldHip = $env:HIP_VISIBLE_DEVICES
$power = $null
$stage = Join-Path ([IO.Path]::GetTempPath()) "lmstudio-rocm-speed-$PID"
try {
    $tests = @(foreach ($e in @(Get-Engine $backends $stage)) {
        $gpus = @(Get-EngineGpu $e)
        if (-not $gpus) { Write-Warning "$($e.Backend) $($e.Version), TheRock $($e.TheRock): no GPUs found."; continue }
        foreach ($m in $models) {
            $gpus = @($gpus | Sort-Object Name -Descending)   # same order, and same names in the table, with every engine
            $sets = @(if ($gpus.Count -gt 1) { foreach ($g in $gpus) { , @($g) } }) + , $gpus
            foreach ($set in $sets) {
                foreach ($c in $Context) { foreach ($size in $PromptTokens) { foreach ($spec in $Speculative) {
                    if (($spec -eq 'MTP' -and -not $m.Mtp) -or ($spec -eq 'DFlash' -and -not $m.DFlash)) { continue }
                    if ($size + $Tokens + 200 -gt $c) { continue }
                    # A rough estimate of what the context needs. If it is wrong, Measure-Test tries again with the CPU.
                    $needs = $m.SizeGB + 1 + $c / 32768 + $(if ($spec -eq 'DFlash') { $m.DraftGB } else { 0 })
                    $fits = $needs -le ($set | Measure-Object VramGB -Sum).Sum
                    if (-not $fits -and -not $AllowCpu -and $set.Count -lt $gpus.Count) { continue }
                    $t = [pscustomobject]@{ Engine = $e; Model = $m; Gpus = @($set); Context = $c; PromptTokens = $size; Speculative = $spec; Fits = $fits; GpuNames = @($set.Name) -join ' + ' }
                    $key = Get-Key @{ backend = $e.Backend; runtime = $e.Version; therock = $e.TheRock; driver = $pc.driver; file = $m.File; context = $c; prompt_size = $size; speculative = $spec; gpus = $t.GpuNames }
                    if (-not $done[$key]) { $t }
                } } }
            }
        }
    })
    if ($ListOnly) {
        Write-Host (($pc.GetEnumerator() | ForEach-Object { "$($_.Key): $($_.Value)" }) -join "`n")
        $tests | ForEach-Object { $_.Gpus } | Sort-Object Name -Unique | ForEach-Object { Write-Host "$($_.Name): $(Get-Pcie $_.Name)" }
        $tests | Format-Table @{ n = 'Engine'; e = { "$($_.Engine.Backend) $($_.Engine.Version)" } }, @{ n = 'TheRock'; e = { $_.Engine.TheRock } }, @{ n = 'Model'; e = { $_.Model.Name } }, @{ n = 'Publisher'; e = { $_.Model.Publisher } }, @{ n = 'Quant'; e = { $_.Model.Quant } },
            @{ n = 'GB'; e = { Format-Number $_.Model.SizeGB } }, Context, PromptTokens, Speculative, @{ n = 'GPUs'; e = { $_.GpuNames -replace 'AMD Radeon ', '' } }, Fits -AutoSize | Out-String -Width 220 | Write-Host
        Write-Host "$($tests.Count) tests to run, $($done.Count) already done."
        return
    }
    if ($env:SystemRoot) {   # keep Windows awake while measuring
        $power = Add-Type -Name Power -Namespace LMStudioRocm -PassThru -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint flags);'
        $null = $power::SetThreadExecutionState([uint32]2147483649)
    }
    $i = 0
    foreach ($t in $tests) {
        $i++
        Write-Host "[$i/$($tests.Count)] $($t.Engine.Backend) $($t.Engine.Version) ($($t.Engine.TheRock))  $($t.Model.Name) $($t.Model.Quant)  $($t.Context)/$($t.PromptTokens)  $($t.Speculative)  $($t.GpuNames)"
        $row = @{
            date = (Get-Date).ToString('yyyy-MM-dd HH:mm', $invariant); status = 'ok'; backend = $t.Engine.Backend; runtime = $t.Engine.Version; therock = $t.Engine.TheRock
            model = $t.Model.Name; publisher = $t.Model.Publisher; quantization = $t.Model.Quant; size_gb = Format-Number $t.Model.SizeGB
            file = $t.Model.File; context = "$($t.Context)"; prompt_size = "$($t.PromptTokens)"; speculative = $t.Speculative; gpus = $t.GpuNames; gpu_count = "$($t.Gpus.Count)"
            offload = if ($t.Fits) { 'GPU' } else { 'GPU + CPU' }
        }
        foreach ($k in $pc.Keys) { $row[$k] = $pc[$k] }
        try {
            $m = Measure-Test $t
            foreach ($k in $m.Keys) { $row[$k] = $m[$k] }
            Write-Host "       TTFT $($row.ttft_seconds) s, prefill $($row.prefill_tps), decode $($row.decode_tps) tokens/s, VRAM $($row.vram_gb) GB"
        } catch {
            $row.status = "failed: $($_.Exception.Message -replace '\s+', ' ')"
            Write-Host "       $($row.status)"
            if (Test-Path -LiteralPath $log) { Get-Content -LiteralPath $log -Tail 5 | ForEach-Object { Write-Host "       $_" } }
        }
        Save-Row $row
        Write-Table
    }
    Write-Host "`nDone: $Output"
    Write-Host "Tables: $([IO.Path]::ChangeExtension($Output, '.md'))"
} finally {
    $env:PATH = $oldPath; $env:HIP_VISIBLE_DEVICES = $oldHip
    if ($power) { $null = $power::SetThreadExecutionState([uint32]2147483648) }
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }   # only the links, not the originals
}
