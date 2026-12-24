# gpt-oss-20b

By lmstudio-community. Quantization MXFP4, 11.3 GB.

[How to read the tables](../measurements.md#how-to-read-the-tables) - [All the models](../measurements.md#models)

## AMD Ryzen 5 7600 6-Core Processor, driver 32.0.21045.35002

### Short message (1.7k)

1700 tokens in the message, 8k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **131.6** | **120.9** | **115.9** |
| 2.90.0 | ROCm, TheRock 7.14.0 | 125.8 | 120.5 | 115.3 |
| 2.90.0 | Vulkan | 113.5 | 106.1 | 103.3 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 131 | 120 | **115.7** |
| 2.89.0 | ROCm, TheRock 7.14.0 | **131.1** | **120.2** | 115.3 |
| 2.89.0 | Vulkan | 112.3 | 104.5 | 103.1 |
| 2.87.0 | ROCm, TheRock 10.1.0 | **131.8** | 120.8 | **116** |
| 2.87.0 | ROCm, TheRock 7.14.0 | 131.5 | **121.1** | 115.9 |
| 2.87.0 | Vulkan | 114.8 | 107.6 | 104.7 |
| 2.86.1 | ROCm, TheRock 10.1.0 | **127.5** | 116.9 | 112 |
| 2.86.1 | ROCm, TheRock 7.14.0 | 127.2 | **117.2** | **112.3** |
| 2.86.1 | Vulkan | 118.1 | 110.8 | 108.6 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | 2677.2 | 2192 | 2861.5 |
| 2.90.0 | ROCm, TheRock 7.14.0 | **2689.9** | **2206.9** | **2892.1** |
| 2.90.0 | Vulkan | 1397.1 | 1128.8 | 1523.5 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 2573.9 | 2112.5 | 2762.2 |
| 2.89.0 | ROCm, TheRock 7.14.0 | **2594.1** | **2136.5** | **2790.6** |
| 2.89.0 | Vulkan | 1842.1 | 1496.6 | 2073.2 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 2567.9 | 2114.3 | 2759.5 |
| 2.87.0 | ROCm, TheRock 7.14.0 | **2602.3** | **2135.7** | **2782.5** |
| 2.87.0 | Vulkan | 1833.5 | 1494 | 2072.9 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 2585.3 | 2115 | 2898.9 |
| 2.86.1 | ROCm, TheRock 7.14.0 | **2593.7** | **2130.6** | **2906.7** |
| 2.86.1 | Vulkan | 1832.1 | 1493.5 | 2074 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | 0.64 | 0.78 | 0.6 |
| 2.90.0 | ROCm, TheRock 7.14.0 | **0.63** | **0.77** | **0.59** |
| 2.90.0 | Vulkan | 1.22 | 1.51 | 1.12 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 0.67 | 0.81 | **0.62** |
| 2.89.0 | ROCm, TheRock 7.14.0 | **0.66** | **0.8** | **0.62** |
| 2.89.0 | Vulkan | 0.93 | 1.14 | 0.83 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 0.67 | 0.81 | **0.62** |
| 2.87.0 | ROCm, TheRock 7.14.0 | **0.66** | **0.8** | **0.62** |
| 2.87.0 | Vulkan | 0.93 | 1.14 | 0.83 |
| 2.86.1 | ROCm, TheRock 10.1.0 | **0.66** | 0.81 | **0.59** |
| 2.86.1 | ROCm, TheRock 7.14.0 | **0.66** | **0.8** | **0.59** |
| 2.86.1 | Vulkan | 0.93 | 1.15 | 0.83 |

**VRAM**

- RX 6800, ROCm: 11.3 GB, and 0.1 GB of shared memory (RAM)
- RX 6800, Vulkan: 11.1 GB, and 0 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 11.3 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 11.1 GB, and 0 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 6 + 5.7 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 5.8 + 5.5 GB, and 0.1 GB of shared memory (RAM)

### Long message (12k)

11998 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **121.6** | **112.4** | **108.3** |
| 2.90.0 | Vulkan | 103.4 | 94.6 | 93.5 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **2358** | **1909.3** | **3274** |
| 2.90.0 | Vulkan | 480.8 | 312.3 | 583.6 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **5.11** | **6.3** | **3.68** |
| 2.90.0 | Vulkan | 24.97 | 38.44 | 20.57 |

**VRAM**

- RX 6800, ROCm: 12.7 GB, and 0.2 GB of shared memory (RAM)
- RX 6800, Vulkan: 12.6 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 12.7 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 12.6 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 6.7 + 6.4 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 6.8 + 6.5 GB, and 0.3 GB of shared memory (RAM)

### Long message (48k)

48003 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **98.2** | **91.7** | **89.3** |
| 2.90.0 | Vulkan | 77.6 | 68.1 | 69.3 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **1312.6** | **1053** | **1852.2** |
| 2.90.0 | Vulkan | 139.9 | 81.5 | 159.2 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **36.62** | **45.64** | **25.96** |
| 2.90.0 | Vulkan | 343.17 | 588.8 | 301.53 |

**VRAM**

- RX 6800, ROCm: 12.7 GB, and 0.2 GB of shared memory (RAM)
- RX 6800, Vulkan: 12.7 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 12.7 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 12.7 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 6.7 + 6.4 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 6.9 + 6.7 GB, and 0.3 GB of shared memory (RAM)
