# AGENTS.md

Notes for AI agents and people who maintain this repo. For what the project does and how to use it, read [README.md](README.md) and [docs/como-funciona.md](docs/como-funciona.md) (Spanish).

## Safety rules

- The scripts modify a real LM Studio installation. Diagnose first, show the plan, and wait for the user's approval before changing anything in `.lmstudio`.
- LM Studio must be fully closed, including the tray and any `llama-server` or `lms` service. Keep the `Assert-LMStudioClosed` check in every script that writes.
- Backups go outside `.lmstudio`. LM Studio could read or delete them there.
- Every script that changes LM Studio supports `-WhatIf`. Run it first.
- Never overwrite a DLL whose hash is not in `config/files.json`: LM Studio may have started to ship its own.
- Never commit DLLs, `.kpack` files, archives or backups. They belong to AMD or LM Studio and have their own licenses.
- Do not modify `ggml-hip.dll` or `backend-manifest.json`. Adding a GPU to the manifest does not help, because the engine has no kernels for it.

## Code

- The scripts must run on Windows PowerShell 5.1: no `??`, `?:`, `-AsHashtable` or three-argument `Join-Path`.
- `.ps1` files are ASCII only, with CRLF line endings. PowerShell 5.1 misreads UTF-8 without a BOM.
- Variable names are not case-sensitive: a local `$pcie` overwrites the parameter `$Pcie`.
- Shared code goes in `scripts/Common.ps1`. File names and hashes go in `config/files.json`, not in the scripts.
- Write numbers to CSV and Markdown with the invariant culture.
- Windows loads DLLs from the folder of the program before `PATH`. To test another TheRock version, run a copy of the runtime without `amdhip64_7.dll`, `amd_comgr.dll` and `rocm_kpack.dll`. `Measure-Speed.ps1` does this with hard links.

Checks that change nothing in LM Studio:

```powershell
.\scripts\Get-Diagnostics.ps1
.\scripts\Test-Patch.ps1
.\scripts\Update-Runtime.ps1 -WhatIf
.\scripts\Measure-Speed.ps1 -ListOnly
```

## When LM Studio releases a runtime

1. Read its `backend-manifest.json`: `vendor_lib_package_names` must include `win-llama-rocm-vendor-v6` and `gpu.targets` must include `gfx1030`.
2. If both match, run `Update-Runtime.ps1` and `Test-Patch.ps1`.
3. Check in LM Studio that Hardware shows the GPUs, and load a model. `Test-Patch.ps1` uses `llama-server`, not the GPU survey of the app, so it is not enough.
4. Add the runtime to the compatibility table of both READMEs.

If the vendor package has changed, stop. First check if the patch is still needed: a newer vendor package or a driver that installs `amdhip64_7.dll` may have fixed the problem.

## When AMD releases a TheRock version

1. Compare the imports and exports of its DLLs with what `ggml-hip.dll`, `lmstudiocore.dll` and the other DLLs need. New dependencies appear: 10.1.0 added `origami.dll`.
2. Add it to `versions` in `config/files.json`, with the hash of each DLL. Two names change: `hipblas.dll` becomes `libhipblas.dll`, and `amd_comgr.dll` is needed with that name and as `amd_comgr_3.dll`. The `hiprtc` DLLs have the version in their name.
3. Test it with `Measure-Speed.ps1 -TheRockPath` before installing it, then in the LM Studio app.
4. Keep the previous version in `files.json`. The scripts need its hashes to recognise and replace its files.

## Known traps

- **GPU numbers change** between sessions, and they include the integrated GPU. Read them from `--list-devices` each time.
- **`invalid kernel file`**: the most likely cause is running on the integrated GPU. Hide it with `HIP_VISIBLE_DEVICES`.
- **Exit code 3221225781 (0xC0000135)**: a DLL is missing.
- **Only one GPU in use**: a model can have its own `load.gpuSplitConfig` with an old GPU number. See `Repair-GpuSplit.ps1`.
- **PCIe**: Windows may report x16 for a card in an x4 slot. Trust the motherboard manual and use `-Pcie`.
- **`lms runtime get --list`** may say "not installed" for an installed runtime. Downloading it again could remove the patch.

## Measurements

- `docs/measurements.md` and `docs/measurements/` are generated from `docs/measurements.csv`. Do not edit them: change `Measure-Speed.ps1` and run it with `-TableOnly`.
- `docs/benchmarks.*` are older tests made in the LM Studio app, with other settings. Do not mix them with the new ones.
- The tables of the READMEs are written by hand from the CSV. Update them when the CSV changes.
- Differences below 5 % can be normal variation. Do not present them as an improvement.

## Documentation

- `README.md` (English) and `README.es.md` (Spanish) have the same content. Change both together.
- Write in plain words and explain technical terms the first time.
- Only say that something works if it was tested, and say how. Do not extend results to other GPUs, drivers or versions.
- Do not include user names, personal paths or e-mail addresses.
