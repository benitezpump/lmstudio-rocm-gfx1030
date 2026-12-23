# lmstudio-rocm-gfx1030

[English](README.md)

Capa de compatibilidad no oficial para que los runtimes ROCm de LM Studio detecten GPUs **gfx1030** (RX 6800 / 6800 XT / 6900 XT) en Windows, usando las librerías de [TheRock](https://github.com/ROCm/TheRock).

Úsala si LM Studio muestra **"0 GPUs detected with ROCm"** o **"GPU survey unsuccessful"** con un runtime ROCm de llama.cpp que use el paquete `win-llama-rocm-vendor-v6` (del 2.86.1 en adelante, hasta ahora).

> Sin relación con AMD ni con LM Studio. Modifica archivos de LM Studio: úsala bajo tu responsabilidad. Este repo no contiene ninguna DLL.

## Probado en

Un solo PC: RX 6800 XT + RX 6800, Windows, LM Studio 0.4.30, drivers de pantalla 32.0.21045.16010 (AMD Software 26.10.1), 32.0.21045.29003 y 32.0.21045.35002.

| Runtime ROCm | TheRock 10.1.0 | TheRock 7.14.0 |
|---|---|---|
| 2.90.0 | Funciona en LM Studio | Funciona en LM Studio |
| 2.89.0 | Funciona con su `llama-server` | Funciona con su `llama-server`; LM Studio detecta las GPUs |
| 2.87.0 | Su `llama-server` detecta las GPUs | Funciona en LM Studio |
| 2.86.1 | Su `llama-server` detecta las GPUs | Funciona en LM Studio |

Las RX 6900 XT y 6950 XT también son gfx1030, pero no se han probado. **Las RX 6700, 6600 y demás RDNA2 no están cubiertas**: el `ggml-hip.dll` de LM Studio no trae kernels para ellas.

## Requisitos

- Windows 10 u 11 con PowerShell 5.1 o posterior.
- LM Studio con un runtime ROCm de llama.cpp instalado.
- Un paquete de TheRock para Windows gfx103X, de los servidores oficiales de AMD:

| Versión | Descarga | SHA-256 |
|---|---|---|
| **10.1.0** (recomendada) | [1.9 GB](https://stable.repo.amd.com/rocm/core/tarball/therock-dist-windows-gfx103X-all-10.1.0.tar.gz) | `d8945ac33873bf3e443e9e5fc4f078ca03aa03bd75c8aec56850bdc95f6b067f` |
| 7.14.0 (alternativa) | [2.3 GB](https://repo.amd.com/rocm/tarball-multi-arch/therock-dist-windows-gfx103X-all-7.14.0.tar.gz) | `93f5244854cd1bec2ea29bb977e448a2b79c7ee77609d253ab075ea24404462c` |

Los scripts reconocen las dos versiones y rechazan cualquier otro build. La velocidad es la misma (tokens/s con el runtime 2.89.0, dos GPUs, mediana de 3 ejecuciones):

| Modelo | 10.1.0 | 7.14.0 |
|---|---|---|
| Qwen3.6-35B-A3B IQ4_XS | 99.0 | 97.0 |
| Muse-Glimmer-1.5-30B Q4_K | 27.9 | 28.0 |

## Instalación

Cierra LM Studio desde la bandeja del sistema. Después, en PowerShell, desde la carpeta del repo:

```powershell
Set-ExecutionPolicy -Scope Process Bypass

# 1. Extraer solo los archivos necesarios (unos 380 MB)
.\scripts\Expand-TheRock.ps1 -Archive "$HOME\Downloads\therock-dist-windows-gfx103X-all-10.1.0.tar.gz"

# 2. Ver qué cambiaría y luego aplicarlo
.\scripts\Install-Patch.ps1 -TheRockPath .\therock -WhatIf
.\scripts\Install-Patch.ps1 -TheRockPath .\therock

# 3. Comprobarlo
.\scripts\Test-Patch.ps1
```

Abre LM Studio, selecciona el runtime ROCm y revisa la página Hardware.

## Cambiar de versión de TheRock

Extrae el otro paquete en su propia carpeta con `-Destination` y vuelve a ejecutar `Install-Patch.ps1`. Hace un backup de los archivos actuales, los reemplaza y quita los que sobran.

```powershell
.\scripts\Expand-TheRock.ps1 -Archive "$HOME\Downloads\therock-dist-windows-gfx103X-all-7.14.0.tar.gz" -Destination .\therock-7.14.0
.\scripts\Install-Patch.ps1 -TheRockPath .\therock-7.14.0
```

## Después de cada actualización del runtime

Si el runtime nuevo sigue usando `win-llama-rocm-vendor-v6`, cierra LM Studio y ejecuta:

```powershell
.\scripts\Update-Runtime.ps1
```

Si usa otro paquete vendor, el script se detiene sin cambiar nada.

## Scripts

| Script | Qué hace | Modifica archivos |
|---|---|---|
| `Get-Diagnostics.ps1` | Informa GPUs, driver, runtimes y estado del parche | No |
| `Expand-TheRock.ps1` | Extrae del paquete los archivos necesarios | Solo en `therock\` |
| `Install-Patch.ps1` | Hace backup y parcha el vendor y los runtimes | Sí |
| `Update-Runtime.ps1` | Prepara los runtimes recién instalados | Sí |
| `Test-Patch.ps1` | Verifica hashes y lista las GPUs que ve llama-server | No |
| `Repair-GpuSplit.ps1` | Lista o restablece el ajuste de GPU por modelo (segunda GPU sin usar) | Con `-Model` |
| `Restore-Backup.ps1` | Deshace el parche | Sí |

Todos los que modifican LM Studio aceptan `-WhatIf` y no se ejecutan con LM Studio abierto.

## Deshacer

```powershell
.\scripts\Restore-Backup.ps1 -Backup "$HOME\lmstudio-rocm-backups\<fecha>"
```

El primer backup guarda los archivos originales de LM Studio: consérvalo. Los siguientes guardan la versión de TheRock que tuvieras en ese momento.

## Más información

[Cómo funciona](docs/como-funciona.md) · [Solución de problemas](docs/solucion-problemas.md)

## Licencia

[MIT](LICENSE), solo para los scripts y la documentación. LM Studio y las librerías ROCm tienen sus propias licencias.
