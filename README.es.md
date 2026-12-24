# lmstudio-rocm-gfx1030

[English](README.md)

Capa de compatibilidad no oficial para que los runtimes ROCm de LM Studio detecten GPUs **gfx1030** (RX 6800 / 6800 XT / 6900 XT) en Windows, usando las librerías de [TheRock](https://github.com/ROCm/TheRock).

Úsala si LM Studio muestra **"0 GPUs detected with ROCm"** o **"GPU survey unsuccessful"** con un runtime ROCm de llama.cpp que use el paquete `win-llama-rocm-vendor-v6` (del 2.86.1 en adelante, hasta ahora).

> Sin relación con AMD ni con LM Studio. Modifica archivos de LM Studio: úsala bajo tu responsabilidad. Este repo no contiene ninguna DLL.

## Probado en

Un solo PC:

| Componente | Detalles |
|---|---|
| GPU 1 | Radeon RX 6800 XT de 16 GB, PCIe 4.0 x16 |
| GPU 2 | Radeon RX 6800 de 16 GB, PCIe 4.0 x4 (límite de la ranura) |
| CPU | Ryzen 5 7600 |
| RAM | 32 GB (2 x 16 GB) DDR5-6000 |
| Placa base | ASRock X670E PG Lightning |
| Sistema | Windows 11 Pro (10.0.26300) |
| Drivers de pantalla | 32.0.21045.16010 (AMD Software 26.10.1), 32.0.21045.29003 y 32.0.21045.35002 |
| LM Studio | 0.4.30, 0.4.31, 0.4.32 |

| Runtime ROCm | TheRock 10.1.0 | TheRock 7.14.0 |
|---|---|---|
| 2.90.0 | ✅ Funciona | ✅ Funciona |
| 2.89.0 | ✅ Funciona | ✅ Funciona |
| 2.87.0 | ✅ Funciona | ✅ Funciona |
| 2.86.1 | ✅ Funciona | ✅ Funciona |

"Funciona" significa que se cargó y ejecutó un modelo, en la aplicación LM Studio o directamente con su motor.

Las RX 6900 XT y 6950 XT también son gfx1030, pero no se han probado. **Las RX 6700, 6600 y demás RDNA2 no están cubiertas**: el `ggml-hip.dll` de LM Studio no trae kernels para ellas.

## Velocidad

### ¿ROCm o Vulkan?

Runtime 2.90.0, con TheRock 10.1.0 en ROCm. **Decode** es la velocidad al escribir, en tokens/s. **TTFT** es lo que esperas hasta el primer token.

| Modelo | GPU | Decode, mensaje corto: ROCm | Vulkan | Decode, mensaje de 48k: ROCm | Vulkan | TTFT, mensaje de 48k: ROCm | Vulkan |
|---|---|---:|---:|---:|---:|---:|---:|
| gpt-oss-20b | RX 6800 XT | **132** | 114 | **98.2** | 77.6 | **36.6** s | 343 s |
| gpt-oss-20b | RX 6800 | **121** | 106 | **91.7** | 68.1 | **45.6** s | 589 s |
| Muse-Glimmer-1.5-30B | Las dos | 27.9 | 27.8 | 26.4 | 25.5 | **66.1** s | 519 s |
| Qwen3.6-35B-A3B | Las dos | **98.3** | 89.9 | **82.7** | 69.2 | **18.9** s | 254 s |
| Qwen4-35B-A3B | Las dos + CPU | **86.0** | 80.3 | **78.6** | 74.3 | **14.8** s | 29.2 s |
| Inkling-2-Mini | RX 6800 XT + CPU | **50.6** | 45.8 | **35.4** | 15.6 | **121** s | 397 s |

- **ROCm lee los mensajes largos mucho más rápido.** Con 48,000 tokens, gpt-oss-20b empieza a responder en 37 segundos con ROCm y en casi 6 minutos con Vulkan.
- **También escribe algo más rápido** en la mayoría de los modelos: hasta un 16 % con un mensaje corto. En Muse Glimmer empatan.
- **TheRock 10.1.0 y 7.14.0 rinden igual** cuando el modelo cabe en la VRAM.
- **El runtime 2.90.0 lee más rápido que el 2.89.0 en ROCm**: un 33 % más con Muse Glimmer. En Vulkan se volvió más lento con gpt-oss-20b, así que otras versiones de Vulkan pueden ir mejor con mensajes largos de lo que muestra esta tabla.
- **Dos tarjetas ayudan cuando el modelo no cabe en una.** gpt-oss-20b va más rápido en una sola, e Inkling 2 Mini baja de 51 a 5 tokens/s al repartirlo.

### MTP y DFlash

Decode sin y con decodificación especulativa, en las dos tarjetas:

| Modelo | Tipo | ROCm | Vulkan |
|---|---|---|---|
| Muse-Glimmer-1.5-30B | DFlash | 27.9 → 51.9 (+86 %) | 27.8 → 46.1 (+66 %) |
| Qwen3.6-35B-A3B | MTP | 98.3 → 137.9 (+40 %) | 89.9 → 113.5 (+26 %) |
| Qwen4-35B-A3B | DFlash | 86.0 → 101.2 (+18 %) | 80.3 → 78.2 (-3 %) |
| Qwen4-35B-A3B | MTP | 86.0 → 90.5 (+5 %) | 80.3 → 79.3 (-1 %) |

Necesitan VRAM libre. En una sola tarjeta, donde estos modelos no caben con los datos extra, la mayoría de las combinaciones fueron más lentas.

Las 264 pruebas, con 4 runtimes de ROCm y 4 de Vulkan, las dos versiones de TheRock y cada tarjeta por separado, están en [docs/measurements.md](docs/measurements.md).

### Pruebas anteriores en la aplicación LM Studio

Tokens/s al generar, medidos en LM Studio el 7 de diciembre de 2026 con un prompt corto (mediana de 3 ejecuciones; si se repitió, la última medición del día).

| Modelo | GPU | Vulkan 2.86.1 | ROCm 2.22.0, sin parche | ROCm 2.86.1, con parche |
|---|---|---|---|---|
| Qwen3.8-35B-A3B Distill (IQ4_XS) | Las dos | 107.5 | 102.1 | **135.2** |
| Qwen3.6-35B-A3B MTP (IQ4_XS) | Las dos | 104.8 | 101.8 | **130.0** |
| gpt-oss-20b | RX 6800 XT | 118.7 | 118.0 | **120.0** |
| Gemma 4 26B A4B QAT | Las dos | 83.5 | 88.6 | **93.5** |
| Qwen4-35B-A3B MTP (UD-Q4_K_XL) | Las dos | 73.3 | no carga | **78.3** |
| Qwen4-35B-A3B (Q4_K_M) | Las dos | **76.5** | no carga | 75.7 |
| Ternary Bonsai 2.5 27B MTP (Q2_0) | RX 6800 XT | **68.4** | no carga | 62.5 |
| Qwen3.8-27B GSQ-RCO MTP (IQ3_S) | RX 6800 XT | 34.4 | 24.2 | **47.9** |
| Qwen3.8-27B GSQ-RCO (IQ3_S) | RX 6800 XT | 30.1 | 26.2 | **31.2** |
| Devstral Small 2 24B (UD-Q4_K_XL) | Las dos | 28.6 | 25.8 | **29.2** |
| Gemma 4 31B QAT | Las dos | 21.4 | 22.1 | **22.2** |

- El runtime con parche usa TheRock 7.14.0. El ROCm 2.22.0 usa el paquete vendor anterior (v5), que detecta estas GPUs sin parche.
- ROCm no siempre es más rápido: Vulkan ganó con Bonsai y empató con Qwen4 sin MTP. Los resultados también varían entre sesiones: Qwen4 sin MTP dio 66.8 y 75.7 tokens/s con ROCm 2.86.1 el mismo día.
- Si un modelo cabe en una tarjeta, usar las dos puede ser más lento: gpt-oss-20b bajó de 120 a 104 tokens/s.

### Runtimes ROCm más nuevos

La misma prueba, todos con el parche de TheRock 7.14.0 (última medición con cada runtime):

| Modelo | GPU | Contexto | 2.86.1 | 2.87.0 | 2.89.0 |
|---|---|---|---|---|---|
| Qwen3.6-35B-A3B MTP (IQ4_XS) | Las dos | 256k | 130.8 | 134.9 | – |
| Qwen4-35B-A3B + DFlash (Q4_K_M) | Las dos | 128k | 85.9 | 87.5 | – |
| Inkling 2 Mini (Q4_K_M), 30 % de expertos en CPU | RX 6800 XT | 64k | 31.1 | – | 34.1 |
| Inkling 2 Mini GSQ-RCO (IQ3_S) | RX 6800 XT | 64k | – | – | 68.4 |
| Muse Glimmer 1.5 30B + DFlash (INT4 Q4_K) | Las dos | 256k | – | – | 32.2 |

Cuando el mismo modelo se midió en dos versiones, la más nueva no fue más lenta, pero las diferencias entran en la variación normal entre sesiones.

Las 467 mediciones de LM Studio, incluidos prompts largos y tiempo al primer token, están en [docs/benchmarks.csv](docs/benchmarks.csv).

### Mide tu propio PC

`Measure-Speed.ps1` prueba todos tus modelos, en cada tarjeta por separado y en todas juntas, con cada runtime parchado. En cada prueba mide el tiempo hasta el primer token (TTFT), la velocidad de prefill (leer), la de decode (escribir) y la VRAM de cada tarjeta. También registra modelo, publisher, cuantización, contexto, runtime, versión de TheRock, enlace PCIe, driver y PC, y escribe las tablas. Cierra antes LM Studio.

```powershell
.\scripts\Measure-Speed.ps1 -ListOnly    # ver qué mediría
.\scripts\Measure-Speed.ps1              # medir; si lo detienes, ejecútalo otra vez para continuar
```

Para comparar ROCm con Vulkan, o dos versiones de TheRock, añádelas al comando. La otra versión de TheRock se ejecuta desde enlaces temporales, así que LM Studio conserva la que tiene:

```powershell
.\scripts\Measure-Speed.ps1 -RuntimeVersion 2.90.0 -VulkanVersion 2.90.0 -TheRockPath .\therock, .\therock-7.14.0
```

Los modelos que no caben en una tarjeta solo se miden en todas juntas. Añade `-AllowCpu` para medirlos también en cada una, con el resto en la CPU.

Revisa el enlace PCIe en la salida de `-ListOnly`: Windows puede decir x16 con una tarjeta en una ranura x4. Corrígelo con `-Pcie @{ 'AMD Radeon RX 6800' = 'PCIe 4.0 x4' }`.

Por defecto usa un mensaje corto y un contexto de 8k. Para acercarte al uso real, prueba también mensajes largos y decodificación especulativa:

```powershell
.\scripts\Measure-Speed.ps1 -Context 65536 -PromptTokens 12000, 48000
.\scripts\Measure-Speed.ps1 -Speculative MTP, DFlash
```

Todas las pruebas envían el mismo texto al motor de LM Studio, con temperatura 0, una respuesta de largo fijo (400 tokens) y un calentamiento que no cuenta, y guardan la mediana de 3 mediciones. Las combinaciones muy lentas hacen una sola medición más corta. Los ajustes no son los mismos que en las tablas de arriba, así que no las compares.

## Requisitos

- Windows 10 u 11 con PowerShell 5.1 o posterior.
- LM Studio con un runtime ROCm de llama.cpp instalado. Si no lo tienes, mira [más abajo](#conseguir-el-runtime-rocm).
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

## Conseguir el runtime ROCm

1. En LM Studio, abre **Settings > Runtime** (Ctrl+Shift+R) y pulsa **Check for updates**.
2. Busca **ROCm llama.cpp (Windows)** e instálalo, o pulsa **Update** si ya lo tienes. Si no aparece, cambia el filtro **Compatible only**. Las versiones probadas aquí son del canal **Beta**, que se elige junto al botón de actualizar.
3. Desactiva **Auto-update selected Runtime Extension Packs**. Hay que parchar cada runtime nuevo antes de usarlo.

También se puede hacer desde una terminal, que además permite elegir una versión anterior:

```powershell
lms runtime ls                                 # runtimes instalados
lms runtime get llama.cpp --list               # runtimes que puedes descargar
lms runtime get "llama.cpp:rocm@2.90.0"        # descargar una versión
```

`lms` puede arrancar un servicio en segundo plano. Detenlo con `lms daemon down` antes de ejecutar los scripts de este repo. También puede decir "not installed" de un runtime que sí tienes: compruébalo con `Get-Diagnostics.ps1` antes de descargarlo otra vez, porque eso podría quitar el parche.

El runtime descarga también su paquete vendor (`win-llama-rocm-vendor-v6`). Para ver qué tienes, ejecuta `.\scripts\Get-Diagnostics.ps1`: tu runtime debe decir `True` en **Supported**.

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

## Actualizar el runtime

Un runtime nuevo se instala junto al anterior y no incluye el parche. Para actualizar sin perder la detección de GPUs:

1. En LM Studio, abre **Settings > Runtime** y actualiza **ROCm llama.cpp (Windows)**.
2. Cierra LM Studio desde la bandeja del sistema y ejecuta:

   ```powershell
   .\scripts\Get-Diagnostics.ps1
   .\scripts\Update-Runtime.ps1
   .\scripts\Test-Patch.ps1
   ```

3. Abre LM Studio, selecciona la versión nueva en **GGUF**, dentro de **Settings > Runtime**, y comprueba que **Settings > Hardware** muestre tus GPUs.

Si algo falla, vuelve a seleccionar la versión anterior: sigue instalada y parchada.

- **"The vendor package is not patched"**: la actualización lo reemplazó. Ejecuta otra vez `Install-Patch.ps1`.
- **El runtime nuevo dice `False` en Supported**: usa otro paquete vendor o ya no incluye gfx1030. Este parche no lo cubre, así que quédate con la versión anterior.

## Scripts

| Script | Qué hace | Modifica archivos |
|---|---|---|
| `Get-Diagnostics.ps1` | Informa GPUs, driver, runtimes y estado del parche | No |
| `Expand-TheRock.ps1` | Extrae del paquete los archivos necesarios | Solo en `therock\` |
| `Install-Patch.ps1` | Hace backup y parcha el vendor y los runtimes | Sí |
| `Update-Runtime.ps1` | Prepara los runtimes recién instalados | Sí |
| `Test-Patch.ps1` | Verifica hashes y lista las GPUs que ve el motor de LM Studio | No |
| `Measure-Speed.ps1` | Mide todos tus modelos, tarjetas y runtimes y escribe una tabla | Solo `docs\measurements.*` |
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
