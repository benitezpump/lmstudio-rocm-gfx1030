# Qwen4-35B-A3B

By lmstudio-community. Quantization Q4_K_M, 33.6 GB.

[How to read the tables](../measurements.md#how-to-read-the-tables) - [All the models](../measurements.md#models)

## AMD Ryzen 5 7600 6-Core Processor, driver 32.0.21045.35002

### Short message (1.7k)

1700 tokens in the message, 8k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | 49.1 | **48.5** | 86 |
| 2.90.0 | ROCm, TheRock 7.14.0 | **50.3** | 44 | **86.1** |
| 2.90.0 | Vulkan | 44.4 | 47.5 | 80.3 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 50.7 | **48.5** | **85.9** |
| 2.89.0 | ROCm, TheRock 7.14.0 | **51.4** | 48.4 | **85.9** |
| 2.89.0 | Vulkan | 42.9 | 45.7 | 81.3 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 50.6 | 47.8 | 85.9 |
| 2.87.0 | ROCm, TheRock 7.14.0 | **51.4** | **49.2** | **86.3** |
| 2.87.0 | Vulkan | 41.3 | 43.9 | 76 |
| 2.86.1 | ROCm, TheRock 10.1.0 | **49.1** | **47.5** | 79.4 |
| 2.86.1 | ROCm, TheRock 7.14.0 | 48.6 | 42.3 | **79.5** |
| 2.86.1 | Vulkan | 47.5 | 44.4 | 76.7 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | 375.6 | 535.8 | **2097.2** |
| 2.90.0 | ROCm, TheRock 7.14.0 | 384.7 | **538** | 2089.1 |
| 2.90.0 | Vulkan | **572.3** | 447.4 | 1542 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 347.6 | 507.7 | **1821.9** |
| 2.89.0 | ROCm, TheRock 7.14.0 | 350.1 | **515.1** | 1806.1 |
| 2.89.0 | Vulkan | **571** | 445.7 | 1551.9 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 346.7 | 502.3 | 1797.5 |
| 2.87.0 | ROCm, TheRock 7.14.0 | 348.4 | **511** | **1806.2** |
| 2.87.0 | Vulkan | **550.3** | 430.3 | 1359.1 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 335.1 | 503 | **1850.6** |
| 2.86.1 | ROCm, TheRock 7.14.0 | 335.6 | **519.4** | 1824.1 |
| 2.86.1 | Vulkan | **636.6** | 434.5 | 1337.4 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | 4.53 | 3.17 | **0.81** |
| 2.90.0 | ROCm, TheRock 7.14.0 | 4.42 | **3.16** | **0.81** |
| 2.90.0 | Vulkan | **2.97** | 3.8 | 1.1 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 4.89 | 3.35 | **0.93** |
| 2.89.0 | ROCm, TheRock 7.14.0 | 4.86 | **3.3** | 0.94 |
| 2.89.0 | Vulkan | **2.98** | 3.82 | 1.1 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 4.9 | 3.39 | 0.95 |
| 2.87.0 | ROCm, TheRock 7.14.0 | 4.88 | **3.33** | **0.94** |
| 2.87.0 | Vulkan | **3.09** | 3.95 | 1.25 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 5.07 | 3.38 | **0.92** |
| 2.86.1 | ROCm, TheRock 7.14.0 | 5.07 | **3.27** | 0.93 |
| 2.86.1 | Vulkan | **2.67** | 3.91 | 1.27 |

**VRAM**

- RX 6800, ROCm: 15.1 GB, and 0.1 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.5 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.8 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 14.4 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 10.7 + 10.1 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 10.6 + 10.1 GB, and 0.1 GB of shared memory (RAM)

### Short message (1.7k) with DFlash

1700 tokens in the message, 8k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **36** | 47.2 | **101.2** |
| 2.90.0 | Vulkan | 30.2 | **62.9** | 78.2 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **348.7** | **497.4** | **2136.9** |
| 2.90.0 | Vulkan | 196.2 | 403.4 | 1493.1 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **4.88** | **3.42** | **0.8** |
| 2.90.0 | Vulkan | 8.67 | 4.21 | 1.14 |

**VRAM**

- RX 6800, ROCm: 15.4 GB, and 0.2 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.5 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 13.9 GB, and 1.7 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 13.5 GB, and 1 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 11 + 10.9 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 10.9 + 11 GB, and 0.2 GB of shared memory (RAM)

### Short message (1.7k) with MTP

1700 tokens in the message, 8k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | 34 | **41.5** | **90.5** |
| 2.90.0 | Vulkan | **37.3** | 33.8 | 79.3 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **330.1** | 113.2 | **1933.2** |
| 2.90.0 | Vulkan | 180.7 | **208.8** | 1427.9 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **5.15** | 15.01 | **0.88** |
| 2.90.0 | Vulkan | 9.41 | **8.14** | 1.19 |

**VRAM**

- RX 6800, ROCm: 15.8 GB, and 0.8 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.6 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 13.8 GB, and 2.9 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 13.3 GB, and 1.5 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 10.7 + 10.8 GB, and 0.5 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 10.6 + 10.9 GB, and 0.3 GB of shared memory (RAM)

### Long message (12k)

11998 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **48.6** | **45.2** | **82.9** |
| 2.90.0 | Vulkan | 24.6 | 44.2 | 79.6 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **827.7** | **556.7** | **3080.9** |
| 2.90.0 | Vulkan | 430.8 | 441.2 | 1903.1 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **14.5** | **21.55** | **3.9** |
| 2.90.0 | Vulkan | 27.85 | 27.19 | 6.31 |

**VRAM**

- RX 6800, ROCm: 15.1 GB, and 0.1 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.5 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 15 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 12.6 GB, and 2.1 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 11.4 + 10.9 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 11.4 + 10.9 GB, and 0.2 GB of shared memory (RAM)

### Long message (48k)

48003 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **47.4** | 36.5 | **78.6** |
| 2.90.0 | Vulkan | 23 | **41.6** | 74.3 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **811.1** | **531.7** | **3251.8** |
| 2.90.0 | Vulkan | 314.1 | 394.8 | 1646.8 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 + CPU |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **59.19** | **90.31** | **14.77** |
| 2.90.0 | Vulkan | 152.85 | 121.64 | 29.16 |

**VRAM**

- RX 6800, ROCm: 15.1 GB, and 0.1 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.6 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 15 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 12.6 GB, and 2.1 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 11.4 + 10.9 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 11.4 + 11 GB, and 0.2 GB of shared memory (RAM)
