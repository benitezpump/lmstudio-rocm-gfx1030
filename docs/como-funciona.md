# Cómo funciona

## El problema

Cada runtime ROCm de LM Studio indica en su `backend-manifest.json` un paquete "vendor" con las librerías ROCm que necesita. El 2.22.0 usa el v5 (HIP 6). Desde el 2.86.1 se usa el v6 (HIP 7).

En el equipo de prueba, con AMD Software 26.10.1, fallaban dos cosas:

1. El HIP 7 original del vendor v6 no veía ninguna GPU: `no ROCm-capable device is detected`.
2. La detección de GPUs de LM Studio necesita `amdhip64_7.dll`, pero el driver solo instala `amdhip64_6.dll` en System32.

## La solución

**En el vendor v6** se ponen las librerías de TheRock (10.1.0 o 7.14.0), que sí detectan las GPUs, junto con los kernels gfx1030 (`bin\rocblas\library` y `.kpack`). Algunas cambian de nombre, porque LM Studio espera otros:

| TheRock | Vendor de LM Studio |
|---|---|
| `hipblas.dll` | `libhipblas.dll` |
| `amd_comgr.dll` | `amd_comgr_3.dll` y `amd_comgr.dll` |

`amd_comgr.dll` hace falta con los dos nombres, porque el `amdhip64_7.dll` de TheRock lo busca con el suyo. `rocsolver.dll` es una dependencia de `hipblas.dll`. En la 10.1.0, `libhipblaslt.dll` también necesita `origami.dll`, y las `hiprtc0714` pasan a llamarse `hiprtc0716`.

**En la carpeta de cada runtime** se añaden `amdhip64_7.dll`, `amd_comgr.dll` y `rocm_kpack.dll`, para que la detección de GPUs los encuentre al abrir LM Studio normalmente.

No se modifican `ggml-hip.dll`, `backend-manifest.json` ni las preferencias de LM Studio. La lista de archivos y sus hashes está en [`config/files.json`](../config/files.json).

## Qué puede romperlo

- Una actualización que reemplace el vendor v6: vuelve a ejecutar `Install-Patch.ps1`.
- Un runtime nuevo: ejecuta `Update-Runtime.ps1`.
- Un vendor nuevo (v7, por ejemplo): los scripts se detienen y hay que revisar si el parche sigue haciendo falta.
- Un driver que ya incluya HIP 7: podría hacer innecesario el parche. Los tres drivers probados, hasta el 32.0.21045.35002, solo instalan HIP 6.
