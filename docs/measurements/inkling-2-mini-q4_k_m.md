# Inkling-2-Mini

By lmstudio-community. Quantization Q4_K_M, 16.3 GB.

[How to read the tables](../measurements.md#how-to-read-the-tables) - [All the models](../measurements.md#models)

## AMD Ryzen 5 7600 6-Core Processor, driver 32.0.21045.35002

### Short message (1.7k)

1878 tokens in the message, 8k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **50.6** | **51** | 5 |
| 2.90.0 | ROCm, TheRock 7.14.0 | 50 | 48.8 | 5 |
| 2.90.0 | Vulkan | 45.8 | 42.7 | **6** |
| 2.89.0 | ROCm, TheRock 10.1.0 | **50.1** | **50.7** | 4.9 |
| 2.89.0 | ROCm, TheRock 7.14.0 | 50 | 49.9 | 5.1 |
| 2.89.0 | Vulkan | 44.1 | 41.1 | **6.5** |
| 2.87.0 | ROCm, TheRock 10.1.0 | 49 | **50.5** | 4.8 |
| 2.87.0 | ROCm, TheRock 7.14.0 | **49.3** | 47.4 | 5.1 |
| 2.87.0 | Vulkan | 41.6 | 38.8 | **6.1** |
| 2.86.1 | ROCm, TheRock 10.1.0 | 48.6 | 48.7 | 3.6 |
| 2.86.1 | ROCm, TheRock 7.14.0 | **48.7** | **48.8** | 3.6 |
| 2.86.1 | Vulkan | 40.8 | 38.1 | **6.7** |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | 269.5 | **648** | 147.8 |
| 2.90.0 | ROCm, TheRock 7.14.0 | 270.5 | 646.1 | **149.4** |
| 2.90.0 | Vulkan | **405** | 291.9 | 108.6 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 260.4 | **590.8** | 146.3 |
| 2.89.0 | ROCm, TheRock 7.14.0 | 261.7 | 584.5 | **147.2** |
| 2.89.0 | Vulkan | **363.6** | 265.1 | 105 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 253.4 | **587.2** | 146.4 |
| 2.87.0 | ROCm, TheRock 7.14.0 | 259.3 | 587 | **148.6** |
| 2.87.0 | Vulkan | **355.9** | 259.9 | 102 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 239.8 | **476.8** | 78.5 |
| 2.86.1 | ROCm, TheRock 7.14.0 | 241.8 | 475.8 | 79.3 |
| 2.86.1 | Vulkan | **361.7** | 232 | **231.2** |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | 6.97 | **2.9** | 12.71 |
| 2.90.0 | ROCm, TheRock 7.14.0 | 6.94 | 2.91 | **12.58** |
| 2.90.0 | Vulkan | **4.64** | 6.44 | 17.29 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 7.22 | **3.18** | 12.84 |
| 2.89.0 | ROCm, TheRock 7.14.0 | 7.18 | 3.22 | **12.76** |
| 2.89.0 | Vulkan | **5.17** | 7.09 | 17.9 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 7.42 | **3.21** | 12.83 |
| 2.87.0 | ROCm, TheRock 7.14.0 | 7.25 | **3.21** | **12.65** |
| 2.87.0 | Vulkan | **5.28** | 7.23 | 18.41 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 7.84 | **3.94** | 23.93 |
| 2.86.1 | ROCm, TheRock 7.14.0 | 7.77 | 3.95 | 23.7 |
| 2.86.1 | Vulkan | **5.2** | 8.1 | **8.13** |

**VRAM**

- RX 6800, ROCm: 15.1 GB, and 0.1 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.1 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.7 GB, and 0.6 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 14.1 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 15 + 1.3 GB, and 3 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 14.6 + 1 GB, and 3.1 GB of shared memory (RAM)

### Long message (12k)

13260 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **39.6** | **37.4** | 4.8 |
| 2.90.0 | Vulkan | 28.1 | 32.1 | **5.4** |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **745.5** | **452.8** | **113.1** |
| 2.90.0 | Vulkan | 100.7 | 180.1 | 96 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **17.8** | **29.3** | **117.3** |
| 2.90.0 | Vulkan | 131.72 | 73.63 | 138.19 |

**VRAM**

- RX 6800, ROCm: 14.8 GB, and 0.3 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.4 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.8 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 13.6 GB, and 1.1 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 14.9 + 2 GB, and 3.2 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 14 + 11.2 GB, and 9.9 GB of shared memory (RAM)

### Long message (48k)

53055 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **35.4** | **33.4** | 3.9 |
| 2.90.0 | Vulkan | 15.6 | 29.1 | **5** |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **438** | **295.6** | 46.2 |
| 2.90.0 | Vulkan | 133.8 | 84.7 | **61.9** |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **121.2** | **179.55** | 1148.7 |
| 2.90.0 | Vulkan | 396.74 | 626.37 | **857.79** |

**VRAM**

- RX 6800, ROCm: 14.8 GB, and 0.3 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.5 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.8 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 13.5 GB, and 1.4 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 14.9 + 2 GB, and 3.2 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 13.9 + 11.8 GB, and 10.6 GB of shared memory (RAM)
