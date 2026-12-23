# Solución de problemas

Empieza por `.\scripts\Get-Diagnostics.ps1` y `.\scripts\Test-Patch.ps1`. Ninguno modifica nada.

## "0 GPUs detected with ROCm" o "GPU survey unsuccessful"

- Si acabas de actualizar el runtime, cierra LM Studio y ejecuta `Update-Runtime.ps1`.
- Si `Test-Patch.ps1` marca `FAIL` en el vendor, ejecuta `Install-Patch.ps1`.

## El modelo no carga: código 3221225781 (0xC0000135)

Windows no encontró una DLL. En las pruebas faltaba `rocsolver.dll` en el vendor. `Test-Patch.ps1` indica cuál falta.

## Solo se usa una GPU

Un modelo puede tener su propio ajuste de GPU, que tiene prioridad sobre el de la página Hardware. Además, los números de GPU pueden cambiar entre sesiones: un ajuste que desactivaba la gráfica integrada puede acabar desactivando la segunda tarjeta.

```powershell
.\scripts\Repair-GpuSplit.ps1                               # ver qué modelos tienen ajuste propio
.\scripts\Repair-GpuSplit.ps1 -Model "*nombre*" -WhatIf     # ver qué cambiaría
.\scripts\Repair-GpuSplit.ps1 -Model "*nombre*"             # restablecerlo
```

Si el modelo cabe en una GPU, puede que ese ajuste sea intencional: no hace falta tocarlo.

## `invalid kernel file` al usar llama-server directamente

La causa más probable es que se esté usando la gráfica integrada, que no es gfx1030 y no tiene kernels en `ggml-hip.dll`. Los números `ROCm0`, `ROCm1` y `ROCm2` pueden cambiar entre sesiones, así que compruébalos siempre antes:

```powershell
.\llama-server.exe --list-devices
$env:HIP_VISIBLE_DEVICES = "0,1"   # solo los números de tus RX
```

Al ocultar así la gráfica integrada, el error no apareció.

## No tengo backup

`Restore-Backup.ps1` necesita uno. Sin él, puedes cerrar LM Studio, mover fuera de `.lmstudio` la carpeta `win-llama-rocm-vendor-v6` y volver a instalar el runtime desde LM Studio para que descargue el paquete original. Esta vía no se ha probado.
