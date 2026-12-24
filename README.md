# lmstudio-rocm-gfx1030

[Español](README.es.md)

Unofficial compatibility layer that makes LM Studio's ROCm runtimes detect **gfx1030** GPUs (RX 6800 / 6800 XT / 6900 XT) on Windows, using [TheRock](https://github.com/ROCm/TheRock) libraries.

Use it if LM Studio shows **"0 GPUs detected with ROCm"** or **"GPU survey unsuccessful"** with a ROCm llama.cpp runtime that uses the `win-llama-rocm-vendor-v6` package (2.86.1 and later, so far).

> Not affiliated with AMD or LM Studio. It modifies files that belong to LM Studio, so use it at your own risk. This repo contains no DLLs.

## Tested on

One PC:

| Part | Details |
|---|---|
| GPU 1 | Radeon RX 6800 XT 16 GB, PCIe 4.0 x16 |
| GPU 2 | Radeon RX 6800 16 GB, PCIe 4.0 x4 (slot limit) |
| CPU | Ryzen 5 7600 |
| RAM | 32 GB (2 x 16 GB) DDR5-6000 |
| Motherboard | ASRock X670E PG Lightning |
| System | Windows 11 Pro (10.0.26300) |
| Display drivers | 32.0.21045.16010 (AMD Software 26.10.1), 32.0.21045.29003 and 32.0.21045.35002 |
| LM Studio | 0.4.30, 0.4.31, 0.4.32 |

| ROCm runtime | TheRock 10.1.0 | TheRock 7.14.0 |
|---|---|---|
| 2.90.0 | ✅ Works | ✅ Works |
| 2.89.0 | ✅ Works | ✅ Works |
| 2.87.0 | ✅ Works | ✅ Works |
| 2.86.1 | ✅ Works | ✅ Works |

"Works" means a model was loaded and ran, in the LM Studio app or directly on its engine.

The RX 6900 XT and 6950 XT are also gfx1030 but have not been tested. **RX 6700, 6600 and other RDNA2 cards are not covered**: LM Studio's `ggml-hip.dll` has no kernels for them.

## Speed

### ROCm or Vulkan?

Runtime 2.90.0, with TheRock 10.1.0 on ROCm. **Decode** is the speed while writing, in tokens/s. **TTFT** is how long you wait for the first token.

| Model | GPU | Decode, short prompt: ROCm | Vulkan | Decode, 48k prompt: ROCm | Vulkan | TTFT, 48k prompt: ROCm | Vulkan |
|---|---|---:|---:|---:|---:|---:|---:|
| gpt-oss-20b | RX 6800 XT | **132** | 114 | **98.2** | 77.6 | **36.6** s | 343 s |
| gpt-oss-20b | RX 6800 | **121** | 106 | **91.7** | 68.1 | **45.6** s | 589 s |
| Muse-Glimmer-1.5-30B | Both | 27.9 | 27.8 | 26.4 | 25.5 | **66.1** s | 519 s |
| Qwen3.6-35B-A3B | Both | **98.3** | 89.9 | **82.7** | 69.2 | **18.9** s | 254 s |
| Qwen4-35B-A3B | Both + CPU | **86.0** | 80.3 | **78.6** | 74.3 | **14.8** s | 29.2 s |
| Inkling-2-Mini | RX 6800 XT + CPU | **50.6** | 45.8 | **35.4** | 15.6 | **121** s | 397 s |

- **ROCm reads long prompts much faster.** With 48,000 tokens, gpt-oss-20b starts to answer in 37 seconds on ROCm and in almost 6 minutes on Vulkan.
- **It also writes a little faster** in most models: up to 16 % with a short prompt. Muse Glimmer ties.
- **TheRock 10.1.0 and 7.14.0 perform the same** when the model fits in VRAM.
- **Runtime 2.90.0 reads faster than 2.89.0 on ROCm**: 33 % more with Muse Glimmer. On Vulkan it got slower with gpt-oss-20b, so other Vulkan versions may do better with long prompts than this table shows.
- **Two cards help when the model does not fit in one.** gpt-oss-20b is faster on one, and Inkling 2 Mini drops from 51 to 5 tokens/s when it is split.

### MTP and DFlash

Decode without and with speculative decoding, on both cards:

| Model | Type | ROCm | Vulkan |
|---|---|---|---|
| Muse-Glimmer-1.5-30B | DFlash | 27.9 → 51.9 (+86 %) | 27.8 → 46.1 (+66 %) |
| Qwen3.6-35B-A3B | MTP | 98.3 → 137.9 (+40 %) | 89.9 → 113.5 (+26 %) |
| Qwen4-35B-A3B | DFlash | 86.0 → 101.2 (+18 %) | 80.3 → 78.2 (-3 %) |
| Qwen4-35B-A3B | MTP | 86.0 → 90.5 (+5 %) | 80.3 → 79.3 (-1 %) |

They need free VRAM. On a single card, where these models do not fit with the extra data, most combinations were slower.

The 264 tests, with 4 ROCm and 4 Vulkan runtimes, both TheRock versions and each card alone, are in [docs/measurements.md](docs/measurements.md).

### Earlier tests in the LM Studio app

Tokens/s while generating, measured in LM Studio on 2026-12-07 with a short prompt (median of 3 runs; the last measurement of the day when repeated).

| Model | GPU | Vulkan 2.86.1 | ROCm 2.22.0, no patch | ROCm 2.86.1, patched |
|---|---|---|---|---|
| Qwen3.8-35B-A3B Distill (IQ4_XS) | Both | 107.5 | 102.1 | **135.2** |
| Qwen3.6-35B-A3B MTP (IQ4_XS) | Both | 104.8 | 101.8 | **130.0** |
| gpt-oss-20b | RX 6800 XT | 118.7 | 118.0 | **120.0** |
| Gemma 4 26B A4B QAT | Both | 83.5 | 88.6 | **93.5** |
| Qwen4-35B-A3B MTP (UD-Q4_K_XL) | Both | 73.3 | does not load | **78.3** |
| Qwen4-35B-A3B (Q4_K_M) | Both | **76.5** | does not load | 75.7 |
| Ternary Bonsai 2.5 27B MTP (Q2_0) | RX 6800 XT | **68.4** | does not load | 62.5 |
| Qwen3.8-27B GSQ-RCO MTP (IQ3_S) | RX 6800 XT | 34.4 | 24.2 | **47.9** |
| Qwen3.8-27B GSQ-RCO (IQ3_S) | RX 6800 XT | 30.1 | 26.2 | **31.2** |
| Devstral Small 2 24B (UD-Q4_K_XL) | Both | 28.6 | 25.8 | **29.2** |
| Gemma 4 31B QAT | Both | 21.4 | 22.1 | **22.2** |

- The patched runtime uses TheRock 7.14.0. ROCm 2.22.0 uses the older vendor package (v5), which detects these GPUs without a patch.
- ROCm is not always faster: Vulkan won with Bonsai and tied with Qwen4 without MTP. Results also vary between sessions: Qwen4 without MTP gave 66.8 and 75.7 tokens/s with ROCm 2.86.1 on the same day.
- If a model fits in one card, using both can be slower: gpt-oss-20b dropped from 120 to 104 tokens/s.

### Newer ROCm runtimes

Same test, all patched with TheRock 7.14.0 (last measurement with each runtime):

| Model | GPU | Context | 2.86.1 | 2.87.0 | 2.89.0 |
|---|---|---|---|---|---|
| Qwen3.6-35B-A3B MTP (IQ4_XS) | Both | 256k | 130.8 | 134.9 | – |
| Qwen4-35B-A3B + DFlash (Q4_K_M) | Both | 128k | 85.9 | 87.5 | – |
| Inkling 2 Mini (Q4_K_M), 30 % of experts on CPU | RX 6800 XT | 64k | 31.1 | – | 34.1 |
| Inkling 2 Mini GSQ-RCO (IQ3_S) | RX 6800 XT | 64k | – | – | 68.4 |
| Muse Glimmer 1.5 30B + DFlash (INT4 Q4_K) | Both | 256k | – | – | 32.2 |

Where the same model was measured on two versions, the newer one was not slower, but the differences are within the usual variation between sessions.

All 467 LM Studio measurements, including long prompts and time to first token, are in [docs/benchmarks.csv](docs/benchmarks.csv).

### Measure your own PC

`Measure-Speed.ps1` tests every model you have, on each card alone and on all of them, with every patched runtime. For each test it measures the time to first token (TTFT), the prefill speed (reading), the decode speed (writing) and the VRAM of each card. It also records the model, publisher, quantization, context, runtime, TheRock version, PCIe link, driver and PC, and writes the tables for you. Quit LM Studio first.

```powershell
.\scripts\Measure-Speed.ps1 -ListOnly    # see what it would measure
.\scripts\Measure-Speed.ps1              # measure; run it again to continue if you stop it
```

To compare ROCm with Vulkan, or two TheRock versions, add them to the command. The other TheRock version runs from temporary links, so LM Studio keeps the one it has:

```powershell
.\scripts\Measure-Speed.ps1 -RuntimeVersion 2.90.0 -VulkanVersion 2.90.0 -TheRockPath .\therock, .\therock-7.14.0
```

Models that do not fit in one card are only measured on all of them. Add `-AllowCpu` to measure them on each card too, with the rest on the CPU.

Check the PCIe link in the `-ListOnly` output: Windows may report x16 for a card in an x4 slot. Correct it with `-Pcie @{ 'AMD Radeon RX 6800' = 'PCIe 4.0 x4' }`.

The default is a short prompt with an 8k context. For real use, test long prompts and speculative decoding too:

```powershell
.\scripts\Measure-Speed.ps1 -Context 65536 -PromptTokens 12000, 48000
.\scripts\Measure-Speed.ps1 -Speculative MTP, DFlash
```

Every test sends the same text to LM Studio's engine, with temperature 0, a fixed answer length (400 tokens) and a warm-up that does not count, and keeps the median of 3 runs. Very slow combinations get one shorter run. The settings differ from the tables above, so do not compare them.

## Requirements

- Windows 10 or 11 with PowerShell 5.1 or later.
- LM Studio with a ROCm llama.cpp runtime installed. If you do not have one, see [below](#get-the-rocm-runtime).
- One TheRock package for Windows gfx103X, from AMD's official servers:

| Version | Download | SHA-256 |
|---|---|---|
| **10.1.0** (recommended) | [1.9 GB](https://stable.repo.amd.com/rocm/core/tarball/therock-dist-windows-gfx103X-all-10.1.0.tar.gz) | `d8945ac33873bf3e443e9e5fc4f078ca03aa03bd75c8aec56850bdc95f6b067f` |
| 7.14.0 (alternative) | [2.3 GB](https://repo.amd.com/rocm/tarball-multi-arch/therock-dist-windows-gfx103X-all-7.14.0.tar.gz) | `93f5244854cd1bec2ea29bb977e448a2b79c7ee77609d253ab075ea24404462c` |

The scripts recognise both versions and reject any other build. Speed is the same (tokens/s with runtime 2.89.0, two GPUs, median of 3 runs):

| Model | 10.1.0 | 7.14.0 |
|---|---|---|
| Qwen3.6-35B-A3B IQ4_XS | 99.0 | 97.0 |
| Muse-Glimmer-1.5-30B Q4_K | 27.9 | 28.0 |

## Get the ROCm runtime

1. In LM Studio, open **Settings > Runtime** (Ctrl+Shift+R) and click **Check for updates**.
2. Find **ROCm llama.cpp (Windows)** and install it, or click **Update** if you already have it. If it is not listed, change the **Compatible only** filter. The versions tested here came from the **Beta** channel, which you choose next to the update button.
3. Turn off **Auto-update selected Runtime Extension Packs**. Each new runtime has to be patched before you use it.

You can also do it from a terminal, which lets you pick an older version:

```powershell
lms runtime ls                                 # installed runtimes
lms runtime get llama.cpp --list               # runtimes you can download
lms runtime get "llama.cpp:rocm@2.90.0"        # download one version
```

`lms` may start a background service. Stop it with `lms daemon down` before you run the scripts of this repo. It may also list an installed runtime as "not installed": check with `Get-Diagnostics.ps1` before you download it again, because that could remove the patch.

The runtime downloads its vendor package (`win-llama-rocm-vendor-v6`) too. To check what you have, run `.\scripts\Get-Diagnostics.ps1`: your runtime must say `True` under **Supported**.

## Install

Quit LM Studio from the system tray. Then, in PowerShell, from the repo folder:

```powershell
Set-ExecutionPolicy -Scope Process Bypass

# 1. Extract only the files needed (about 380 MB)
.\scripts\Expand-TheRock.ps1 -Archive "$HOME\Downloads\therock-dist-windows-gfx103X-all-10.1.0.tar.gz"

# 2. See what would change, then apply it
.\scripts\Install-Patch.ps1 -TheRockPath .\therock -WhatIf
.\scripts\Install-Patch.ps1 -TheRockPath .\therock

# 3. Check it
.\scripts\Test-Patch.ps1
```

Open LM Studio, select the ROCm runtime and check the Hardware page.

## Switching TheRock version

Extract the other package to its own folder with `-Destination` and run `Install-Patch.ps1` again. It backs up the current files, replaces them and removes the leftovers.

```powershell
.\scripts\Expand-TheRock.ps1 -Archive "$HOME\Downloads\therock-dist-windows-gfx103X-all-7.14.0.tar.gz" -Destination .\therock-7.14.0
.\scripts\Install-Patch.ps1 -TheRockPath .\therock-7.14.0
```

## Update the runtime

A new runtime is installed next to the old one and does not include the patch. To update without losing GPU detection:

1. In LM Studio, open **Settings > Runtime** and update **ROCm llama.cpp (Windows)**.
2. Quit LM Studio from the system tray and run:

   ```powershell
   .\scripts\Get-Diagnostics.ps1
   .\scripts\Update-Runtime.ps1
   .\scripts\Test-Patch.ps1
   ```

3. Open LM Studio, select the new version under **GGUF** in **Settings > Runtime**, and check that **Settings > Hardware** shows your GPUs.

If something fails, select the previous version again: it stays installed and patched.

- **"The vendor package is not patched"**: the update replaced it. Run `Install-Patch.ps1` again.
- **The new runtime says `False` under Supported**: it uses another vendor package or no longer includes gfx1030. This patch does not cover it, so keep the previous version.

## Scripts

| Script | What it does | Changes files |
|---|---|---|
| `Get-Diagnostics.ps1` | Reports GPUs, driver, runtimes and patch state | No |
| `Expand-TheRock.ps1` | Extracts the files needed from the archive | Only in `therock\` |
| `Install-Patch.ps1` | Backs up and patches the vendor package and runtimes | Yes |
| `Update-Runtime.ps1` | Prepares newly installed runtimes | Yes |
| `Test-Patch.ps1` | Checks hashes and lists the GPUs LM Studio's engine sees | No |
| `Measure-Speed.ps1` | Measures all your models, cards and runtimes and writes a table | Only `docs\measurements.*` |
| `Repair-GpuSplit.ps1` | Lists or resets per-model GPU settings (second GPU not used) | With `-Model` |
| `Restore-Backup.ps1` | Undoes the patch | Yes |

Every script that changes LM Studio supports `-WhatIf` and refuses to run while LM Studio is open.

## Undo

```powershell
.\scripts\Restore-Backup.ps1 -Backup "$HOME\lmstudio-rocm-backups\<date>"
```

The first backup holds LM Studio's original files, so keep it. Later ones hold the TheRock version you had at that point.

## More

In Spanish: [how it works](docs/como-funciona.md) · [troubleshooting](docs/solucion-problemas.md)

## License

[MIT](LICENSE), for the scripts and documentation only. LM Studio and the ROCm libraries have their own licenses.
