# Muse-Glimmer-1.5-30B

By lmstudio-community. Quantization INT4-Q4_K, 14.6 GB.

[How to read the tables](../measurements.md#how-to-read-the-tables) - [All the models](../measurements.md#models)

## AMD Ryzen 5 7600 6-Core Processor, driver 32.0.21045.35002

### Short message (1.7k)

1701 tokens in the message, 8k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | 28.6 | 28.1 | 27.9 |
| 2.90.0 | ROCm, TheRock 7.14.0 | **28.7** | **28.2** | **28** |
| 2.90.0 | Vulkan | 14.5 | 28 | 27.8 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 28.6 | **28.2** | **28** |
| 2.89.0 | ROCm, TheRock 7.14.0 | **28.7** | 28.1 | **28** |
| 2.89.0 | Vulkan | 14.4 | 28 | 27.7 |
| 2.87.0 | ROCm, TheRock 10.1.0 | **28.9** | **28.2** | **28.1** |
| 2.87.0 | ROCm, TheRock 7.14.0 | 28.7 | 28 | 28 |
| 2.87.0 | Vulkan | 14.4 | 27.6 | 27.6 |
| 2.86.1 | ROCm, TheRock 10.1.0 | **28.7** | **28** | **27.8** |
| 2.86.1 | ROCm, TheRock 7.14.0 | **28.7** | 27.9 | **27.8** |
| 2.86.1 | Vulkan | 14.4 | 27.3 | 27.4 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **575.7** | 471.3 | **624.9** |
| 2.90.0 | ROCm, TheRock 7.14.0 | 574.4 | **471.8** | 624.6 |
| 2.90.0 | Vulkan | 177 | 218.1 | 294.7 |
| 2.89.0 | ROCm, TheRock 10.1.0 | **433** | 353.7 | 467.4 |
| 2.89.0 | ROCm, TheRock 7.14.0 | 432.7 | **354.2** | **467.7** |
| 2.89.0 | Vulkan | 184.5 | 199.9 | 265.5 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 432 | 353.1 | 465.9 |
| 2.87.0 | ROCm, TheRock 7.14.0 | **432.8** | **353.8** | **466.6** |
| 2.87.0 | Vulkan | 185.4 | 199.5 | 265.3 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 430.9 | 352.1 | 464.9 |
| 2.86.1 | ROCm, TheRock 7.14.0 | **432.2** | **353.5** | **465.5** |
| 2.86.1 | Vulkan | 188.7 | 199.2 | 264.8 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT | RX 6800 | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **2.96** | **3.61** | **2.72** |
| 2.90.0 | ROCm, TheRock 7.14.0 | **2.96** | **3.61** | 2.73 |
| 2.90.0 | Vulkan | 9.62 | 7.8 | 5.78 |
| 2.89.0 | ROCm, TheRock 10.1.0 | **3.93** | **4.81** | 3.65 |
| 2.89.0 | ROCm, TheRock 7.14.0 | 3.94 | **4.81** | **3.64** |
| 2.89.0 | Vulkan | 9.22 | 8.52 | 6.42 |
| 2.87.0 | ROCm, TheRock 10.1.0 | **3.94** | 4.82 | 3.66 |
| 2.87.0 | ROCm, TheRock 7.14.0 | **3.94** | **4.81** | **3.65** |
| 2.87.0 | Vulkan | 9.18 | 8.53 | 6.42 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 3.95 | 4.84 | **3.66** |
| 2.86.1 | ROCm, TheRock 7.14.0 | **3.94** | **4.82** | **3.66** |
| 2.86.1 | Vulkan | 9.02 | 8.54 | 6.43 |

**VRAM**

- RX 6800, ROCm: 14.5 GB, and 0.2 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.5 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.5 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 13.6 GB, and 1.1 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 7.4 + 7.6 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 7.4 + 7.6 GB, and 0.2 GB of shared memory (RAM)

### Short message (1.7k) with DFlash

1701 tokens in the message, 8k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **15** | **25.4** | **51.9** |
| 2.90.0 | Vulkan | 12.4 | 18.2 | 46.1 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **470.5** | **336.2** | **598.4** |
| 2.90.0 | Vulkan | 127 | 170.5 | 290 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **3.62** | **5.06** | **2.84** |
| 2.90.0 | Vulkan | 13.4 | 9.98 | 5.87 |

**VRAM**

- RX 6800, ROCm: 15.6 GB, and 0.3 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.5 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 13.6 GB, and 2.3 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 12.9 GB, and 1.8 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 8.8 + 9 GB, and 0.5 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 8.9 + 9.1 GB, and 0.3 GB of shared memory (RAM)

### Long message (12k)

11999 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **24.4** | **24.3** | **27.5** |
| 2.90.0 | Vulkan | 17.5 | 16.9 | 27.1 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **324.7** | **435.6** | **804.2** |
| 2.90.0 | Vulkan | 153.7 | 113.8 | 222 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **36.96** | **27.56** | **14.93** |
| 2.90.0 | Vulkan | 78.07 | 105.5 | 54.07 |

**VRAM**

- RX 6800, ROCm: 15.1 GB, and 0.2 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.3 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.8 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 14.3 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 7.7 + 8 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 7.9 + 8.2 GB, and 0.5 GB of shared memory (RAM)

### Long message (48k)

48004 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **23.8** | **23.7** | **26.4** |
| 2.90.0 | Vulkan | 14.5 | 14.2 | 25.5 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **301.9** | **384.9** | **726.8** |
| 2.90.0 | Vulkan | 78.6 | 48 | 92.5 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **159.08** | **124.78** | **66.09** |
| 2.90.0 | Vulkan | 610.46 | 1000.71 | 519.15 |

**VRAM**

- RX 6800, ROCm: 15.1 GB, and 0.2 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.3 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.8 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 14.3 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 7.7 + 8 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 8 + 8.3 GB, and 0.5 GB of shared memory (RAM)
