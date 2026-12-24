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

This table shows which runtimes work with each version of the TheRock libraries that this patch installs:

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

Both engines come with LM Studio. These tables compare them on the same PC, with the same models and the same text (runtime 2.90.0, and TheRock 10.1.0 on ROCm). The vision module of the models was not loaded: LM Studio does load it, and it takes up to 1.7 GB of VRAM.

**How to read the tables**

- **Prefill** is how fast the model reads your message before it answers, in tokens per second (t/s). A token is about three quarters of a word. **Higher is better.**
- **Decode** is how fast it writes the answer, in tokens per second. **Higher is better.**
- **TTFT** (time to first token) is how long you wait from sending the message until the answer starts. Almost all of it is prefill. **Lower is better.**
- **GPU** says which card ran the model. *Both* means it was split between the two, and *+ CPU* that it did not fit in the cards and part of it ran on the processor, which is slower.
- **Bold** marks the faster engine. There is no bold when the difference is below 5 %, because it can change from one run to another.

**Short message** (1,700 tokens, about two pages). This is like asking a question in a new chat:

| Model | GPU | Prefill ROCm (t/s) | Prefill Vulkan (t/s) | Decode ROCm (t/s) | Decode Vulkan (t/s) | TTFT ROCm | TTFT Vulkan |
|---|---|---:|---:|---:|---:|---:|---:|
| gpt-oss-20b | RX 6800 XT | **2,677** | 1,397 | **132** | 114 | **0.6 s** | 1.2 s |
| gpt-oss-20b | RX 6800 | **2,192** | 1,129 | **121** | 106 | **0.8 s** | 1.5 s |
| Muse-Glimmer-1.5-30B | Both | **625** | 295 | 27.9 | 27.8 | **2.7 s** | 5.8 s |
| Qwen3.6-35B-A3B | Both | **2,617** | 1,469 | **98.3** | 89.9 | **0.7 s** | 1.2 s |
| Qwen4-35B-A3B | Both + CPU | **2,097** | 1,542 | **86.0** | 80.3 | **0.8 s** | 1.1 s |
| Inkling-2-Mini | RX 6800 XT + CPU | 270 | **405** | **50.6** | 45.8 | 7.0 s | **4.6 s** |

**Long message** (48,000 tokens, about the length of a short novel). This is like attaching a big document or continuing a very long chat:

| Model | GPU | Prefill ROCm (t/s) | Prefill Vulkan (t/s) | Decode ROCm (t/s) | Decode Vulkan (t/s) | TTFT ROCm | TTFT Vulkan |
|---|---|---:|---:|---:|---:|---:|---:|
| gpt-oss-20b | RX 6800 XT | **1,313** | 140 | **98.2** | 77.6 | **36.6 s** | 343 s |
| gpt-oss-20b | RX 6800 | **1,053** | 81.5 | **91.7** | 68.1 | **45.6 s** | 589 s |
| Muse-Glimmer-1.5-30B | Both | **727** | 92.5 | 26.4 | 25.5 | **66.1 s** | 519 s |
| Qwen3.6-35B-A3B | Both | **2,551** | 189 | **82.7** | 69.2 | **18.9 s** | 254 s |
| Qwen4-35B-A3B | Both + CPU | **3,252** | 1,647 | **78.6** | 74.3 | **14.8 s** | 29.2 s |
| Inkling-2-Mini | RX 6800 XT + CPU | **438** | 134 | **35.4** | 15.6 | **121 s** | 397 s |

For example, in the first row of the second table, gpt-oss-20b reads 1,313 tokens per second on ROCm and 140 on Vulkan. That is why it starts to answer after 37 seconds on ROCm and after almost 6 minutes on Vulkan. Then it writes 98 tokens per second on ROCm and 78 on Vulkan.

**What they show**

- **ROCm reads long prompts much faster.** With the long message, the wait is between 2 and 13 times shorter than on Vulkan. With the short one it is shorter too, except with Inkling 2 Mini.
- **It also writes a little faster** in most models: up to 16 % with a short prompt. Muse Glimmer ties.
- **TheRock 10.1.0 and 7.14.0 perform the same** when the model fits in VRAM.
- **Runtime 2.90.0 reads faster than 2.89.0 on ROCm**: 33 % more with Muse Glimmer. On Vulkan it got slower with gpt-oss-20b, so other Vulkan versions may do better with long prompts than this table shows.
- **Two cards help when the model does not fit in one.** gpt-oss-20b is faster on one, and Inkling 2 Mini drops from 51 to 5 tokens/s when it is split.

### MTP and DFlash

They are two ways to write faster. A small, quick helper guesses several tokens ahead and the model checks them all at once: when the guess is right, it saves time. With **MTP** the helper is inside the model; with **DFlash** it is a separate file.

Each cell shows the decode speed without it → with it, and the change. Higher is better. Short message, on both cards:

| Model | Type | ROCm (t/s) | Vulkan (t/s) |
|---|---|---|---|
| Muse-Glimmer-1.5-30B | DFlash | 27.9 → 51.9 (+86 %) | 27.8 → 46.1 (+66 %) |
| Qwen3.6-35B-A3B | MTP | 98.3 → 137.9 (+40 %) | 89.9 → 113.5 (+26 %) |
| Qwen4-35B-A3B | DFlash | 86.0 → 101.2 (+18 %) | 80.3 → 78.2 (-3 %) |
| Qwen4-35B-A3B | MTP | 86.0 → 90.5 (+5 %) | 80.3 → 79.3 (-1 %) |

They need free VRAM. On a single card, where these models do not fit with the extra data, most combinations were slower.

The 264 tests, with 4 ROCm and 4 Vulkan runtimes, both TheRock versions and each card alone, are in [docs/measurements.md](docs/measurements.md), with a page for each model.

ROCm runtime 2.22.0, which does not need the patch, could not load Qwen4. That test and others with more models, made in the LM Studio app, are in [docs/benchmarks.md](docs/benchmarks.md).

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

Every test sends the same text to LM Studio's engine, with temperature 0, a fixed answer length (400 tokens) and a warm-up that does not count, and keeps the median of 3 runs. Very slow combinations get one shorter run.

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
| `Measure-Speed.ps1` | Measures all your models, cards and runtimes and writes a table | Only `docs\measurements*` |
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
