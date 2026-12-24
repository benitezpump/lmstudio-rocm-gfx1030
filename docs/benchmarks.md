# Earlier tests in the LM Studio app

Made in December 2026 with other models and settings, so do not compare them with [measurements.md](measurements.md).

## Vulkan and ROCm

Tokens/s while generating, measured in LM Studio on 2026-12-07 with a short prompt (median of 3 runs; the last measurement of the day when repeated).

| Model | GPU | Vulkan 2.86.1 | ROCm 2.22.0, no patch | ROCm 2.86.1, patched |
|---|---|---|---|---|
| Qwen3.8-35B-A3B Distill (IQ4_XS) | Both | 107.5 | 102.1 | **135.2** |
| Qwen3.6-35B-A3B MTP (IQ4_XS) | Both | 104.8 | 101.8 | **130.0** |
| gpt-oss-20b | RX 6800 XT | 118.7 | 118.0 | **120.0** |
| Gemma 4 26B A4B QAT | Both | 83.5 | 88.6 | **93.5** |
| Qwen4-35B-A3B MTP (UD-Q4_K_XL) | Both | 73.3 | does not load | **78.3** |
| Qwen4-35B-A3B (Q4_K_M) | Both | **76.5** | does not load | 75.7 |
| Ternary Bonsai 2.5 27B MTP (Q2_0) | RX 6800 XT | **68.4** | does not load | 62.5 |
| Qwen3.8-27B GSQ-RCO MTP (IQ3_S) | RX 6800 XT | 34.4 | 24.2 | **47.9** |
| Qwen3.8-27B GSQ-RCO (IQ3_S) | RX 6800 XT | 30.1 | 26.2 | **31.2** |
| Devstral Small 2 24B (UD-Q4_K_XL) | Both | 28.6 | 25.8 | **29.2** |
| Gemma 4 31B QAT | Both | 21.4 | 22.1 | **22.2** |

- The patched runtime uses TheRock 7.14.0. ROCm 2.22.0 uses the older vendor package (v5), which detects these GPUs without a patch.
- ROCm is not always faster: Vulkan won with Bonsai and tied with Qwen4 without MTP. Results also vary between sessions: Qwen4 without MTP gave 66.8 and 75.7 tokens/s with ROCm 2.86.1 on the same day.
- If a model fits in one card, using both can be slower: gpt-oss-20b dropped from 120 to 104 tokens/s.

## Newer ROCm runtimes

Same test, all patched with TheRock 7.14.0 (last measurement with each runtime):

| Model | GPU | Context | 2.86.1 | 2.87.0 | 2.89.0 |
|---|---|---|---|---|---|
| Qwen3.6-35B-A3B MTP (IQ4_XS) | Both | 256k | 130.8 | 134.9 | – |
| Qwen4-35B-A3B + DFlash (Q4_K_M) | Both | 128k | 85.9 | 87.5 | – |
| Inkling 2 Mini (Q4_K_M), 30 % of experts on CPU | RX 6800 XT | 64k | 31.1 | – | 34.1 |
| Inkling 2 Mini GSQ-RCO (IQ3_S) | RX 6800 XT | 64k | – | – | 68.4 |
| Muse Glimmer 1.5 30B + DFlash (INT4 Q4_K) | Both | 256k | – | – | 32.2 |

Where the same model was measured on two versions, the newer one was not slower, but the differences are within the usual variation between sessions.

All 467 LM Studio measurements, including long prompts and time to first token, are in [benchmarks.csv](benchmarks.csv).
