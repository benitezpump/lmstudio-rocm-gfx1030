# Qwen3.6-35B-A3B

By unsloth. Quantization UD-IQ4_XS, 17 GB.

[How to read the tables](../measurements.md#how-to-read-the-tables) - [All the models](../measurements.md#models)

## AMD Ryzen 5 7600 6-Core Processor, driver 32.0.21045.35002

### Short message (1.7k)

1700 tokens in the message, 8k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **75.9** | **72.6** | 98.3 |
| 2.90.0 | ROCm, TheRock 7.14.0 | 74.5 | 65.7 | **99.5** |
| 2.90.0 | Vulkan | 41.9 | 54.3 | 89.9 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 75.5 | 71.9 | 99.3 |
| 2.89.0 | ROCm, TheRock 7.14.0 | **75.6** | **74.2** | **99.5** |
| 2.89.0 | Vulkan | 40.4 | 59.1 | 88.8 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 72.8 | 72.5 | 94.7 |
| 2.87.0 | ROCm, TheRock 7.14.0 | **75.9** | **73.4** | **95.6** |
| 2.87.0 | Vulkan | 51.5 | 59.7 | 83.6 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 73.2 | **69.1** | 93.9 |
| 2.86.1 | ROCm, TheRock 7.14.0 | **73.6** | 63.9 | **94.3** |
| 2.86.1 | Vulkan | 64.4 | 61 | 85.2 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **740.7** | **1088.1** | 2616.6 |
| 2.90.0 | ROCm, TheRock 7.14.0 | 739.4 | 1085 | **2657.9** |
| 2.90.0 | Vulkan | 569.8 | 644.1 | 1469.3 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 669.5 | 1021 | 2469.1 |
| 2.89.0 | ROCm, TheRock 7.14.0 | **672.9** | **1052.9** | **2476.7** |
| 2.89.0 | Vulkan | 565.9 | 630.3 | 1466.4 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 648 | 1048.5 | **2462.1** |
| 2.87.0 | ROCm, TheRock 7.14.0 | **666.7** | **1056** | 2457.7 |
| 2.87.0 | Vulkan | 578.8 | 657 | 1454.5 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 646.5 | **1078.2** | **2662.3** |
| 2.86.1 | ROCm, TheRock 7.14.0 | 647 | 1074 | 2659.3 |
| 2.86.1 | Vulkan | **940** | 656.6 | 1471.7 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **2.3** | **1.56** | 0.65 |
| 2.90.0 | ROCm, TheRock 7.14.0 | **2.3** | 1.57 | **0.64** |
| 2.90.0 | Vulkan | 2.99 | 2.64 | 1.16 |
| 2.89.0 | ROCm, TheRock 10.1.0 | 2.54 | 1.67 | **0.69** |
| 2.89.0 | ROCm, TheRock 7.14.0 | **2.53** | **1.62** | **0.69** |
| 2.89.0 | Vulkan | 3.01 | 2.7 | 1.16 |
| 2.87.0 | ROCm, TheRock 10.1.0 | 2.63 | 1.62 | **0.69** |
| 2.87.0 | ROCm, TheRock 7.14.0 | **2.55** | **1.61** | **0.69** |
| 2.87.0 | Vulkan | 2.94 | 2.59 | 1.17 |
| 2.86.1 | ROCm, TheRock 10.1.0 | 2.63 | **1.58** | **0.64** |
| 2.86.1 | ROCm, TheRock 7.14.0 | 2.63 | **1.58** | **0.64** |
| 2.86.1 | Vulkan | **1.81** | 2.59 | 1.16 |

**VRAM**

- RX 6800, ROCm: 15.1 GB, and 0.1 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.4 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.9 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 14.4 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 8.6 + 8.5 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 8.5 + 8.4 GB, and 0.1 GB of shared memory (RAM)

### Short message (1.7k) with MTP

1700 tokens in the message, 8k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **55.1** | **91.1** | **137.9** |
| 2.90.0 | Vulkan | 47.2 | 67.8 | 113.5 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **585.9** | **834.8** | **2600** |
| 2.90.0 | Vulkan | 224.7 | 523 | 1353.1 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **2.9** | **2.04** | **0.66** |
| 2.90.0 | Vulkan | 7.57 | 3.25 | 1.26 |

**VRAM**

- RX 6800, ROCm: 15.5 GB, and 0.2 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.4 GB, and 0.1 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 13.6 GB, and 2 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 13 GB, and 1.5 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 8.6 + 9 GB, and 0.3 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 8.5 + 9 GB, and 0.2 GB of shared memory (RAM)

### Long message (12k)

11998 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **61.4** | **59.7** | **94.8** |
| 2.90.0 | Vulkan | 38.5 | 48.9 | 84.5 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **639.2** | **851.8** | **3540** |
| 2.90.0 | Vulkan | 405.3 | 281.9 | 673.2 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **18.78** | **14.09** | **3.39** |
| 2.90.0 | Vulkan | 29.63 | 42.59 | 17.85 |

**VRAM**

- RX 6800, ROCm: 15.1 GB, and 0.2 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.4 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.7 GB, and 0.5 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 13.4 GB, and 1.2 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 9.2 + 9.1 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 9.3 + 9.2 GB, and 0.4 GB of shared memory (RAM)

### Long message (48k)

48003 tokens in the message, 64k context.

**Decode, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **55.9** | **54.5** | **82.7** |
| 2.90.0 | Vulkan | 19.6 | 44.2 | 69.2 |

**Prefill, tokens/s (higher is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **577.7** | **748.9** | **2550.6** |
| 2.90.0 | Vulkan | 155 | 90.7 | 189.2 |

**TTFT, seconds (lower is better)**

| Runtime | Engine | RX 6800 XT + CPU | RX 6800 + CPU | RX 6800 XT + RX 6800 |
|---|---|---:|---:|---:|
| 2.90.0 | ROCm, TheRock 10.1.0 | **83.18** | **64.13** | **18.85** |
| 2.90.0 | Vulkan | 309.68 | 529.41 | 253.82 |

**VRAM**

- RX 6800, ROCm: 15.1 GB, and 0.2 GB of shared memory (RAM)
- RX 6800, Vulkan: 14.5 GB, and 0.2 GB of shared memory (RAM)
- RX 6800 XT, ROCm: 14.7 GB, and 0.5 GB of shared memory (RAM)
- RX 6800 XT, Vulkan: 13.5 GB, and 1.2 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, ROCm: 9.2 + 9.1 GB, and 0.4 GB of shared memory (RAM)
- RX 6800 XT + RX 6800, Vulkan: 9.4 + 9.3 GB, and 0.4 GB of shared memory (RAM)
