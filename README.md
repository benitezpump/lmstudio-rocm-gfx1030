# lmstudio-rocm-gfx1030

[Español](README.es.md)

Unofficial compatibility layer that makes LM Studio's ROCm runtimes detect **gfx1030** GPUs (RX 6800 / 6800 XT / 6900 XT) on Windows, using [TheRock](https://github.com/ROCm/TheRock) libraries.

Use it if LM Studio shows **"0 GPUs detected with ROCm"** or **"GPU survey unsuccessful"** with a ROCm llama.cpp runtime that uses the `win-llama-rocm-vendor-v6` package (2.86.1 and later, so far).

> Not affiliated with AMD or LM Studio. It modifies files that belong to LM Studio, so use it at your own risk. This repo contains no DLLs.

## Tested on

One PC: RX 6800 XT + RX 6800, Windows, LM Studio 0.4.30, display drivers 32.0.21045.16010 (AMD Software 26.10.1), 32.0.21045.29003 and 32.0.21045.35002.

| ROCm runtime | TheRock 10.1.0 | TheRock 7.14.0 |
|---|---|---|
| 2.90.0 | Works in LM Studio | Works in LM Studio |
| 2.89.0 | Works with its `llama-server` | Works with its `llama-server`; GPUs detected in LM Studio |
| 2.87.0 | GPUs detected by its `llama-server` | Works in LM Studio |
| 2.86.1 | GPUs detected by its `llama-server` | Works in LM Studio |

The RX 6900 XT and 6950 XT are also gfx1030 but have not been tested. **RX 6700, 6600 and other RDNA2 cards are not covered**: LM Studio's `ggml-hip.dll` has no kernels for them.

## Requirements

- Windows 10 or 11 with PowerShell 5.1 or later.
- LM Studio with a ROCm llama.cpp runtime installed.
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

## After each runtime update

If the new runtime still uses `win-llama-rocm-vendor-v6`, quit LM Studio and run:

```powershell
.\scripts\Update-Runtime.ps1
```

If it uses another vendor package, the script stops without changing anything.

## Scripts

| Script | What it does | Changes files |
|---|---|---|
| `Get-Diagnostics.ps1` | Reports GPUs, driver, runtimes and patch state | No |
| `Expand-TheRock.ps1` | Extracts the files needed from the archive | Only in `therock\` |
| `Install-Patch.ps1` | Backs up and patches the vendor package and runtimes | Yes |
| `Update-Runtime.ps1` | Prepares newly installed runtimes | Yes |
| `Test-Patch.ps1` | Checks hashes and lists the GPUs llama-server sees | No |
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
