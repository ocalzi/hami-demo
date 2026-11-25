# Results

Test run on the `devbe` example: RTX 4090 (registers 24,564 MiB), HAMi 2.11.0,
vLLM v0.23.0, 2026-11-25.

| Check | Expected | Measured |
|---|---|---|
| Scene 2: `nvidia-smi` per pod | 4 / 8 / 10 GiB | 4096 / 8192 / 10240 MiB; CUDA context ~0.4 GiB of each quota |
| Scene 5: Pending reason | insufficient memory | `CardInsufficientMemory`; Running 32 s after a scene-2 pod was freed |
| Scene 3: OOM | fails at 4 GiB | `HAMI-core ERROR: Device 0 OOM 4699717632 / 4294967296`; other pods 0 restarts |
| Scene 4: 20 % vs 80 %, together | ~1:4 | ~26–28 vs ~120 TFLOPS (1:4.3–4.6) |
| Scene 4: 20 % alone, policy `default` | — | 150 TFLOPS (whole card, work-conserving) |
| Scene 4: 20 % alone, policy `force` | capped | ~34 TFLOPS (22.5 %) |
| Scene 6: slices | 12 / 4 / 4 GiB | 12288 MiB (10.8 used), 4096 (1.6), 4096 (1.6) |

## Scene 6 bench (policy `default`)

| Model | Quota | Alone | All three | Share of solo |
|---|---|---|---|---|
| chat (Qwen3-4B) | 60 % | 392.5 tok/s, p50 2.6 s | 256.0 tok/s, p50 4.1 s, p95 5.8 s | 65 % |
| embed (bge-m3) | 20 % | 563.7 items/s, p50 57 ms | 112.8 items/s, p50 220 ms, p95 601 ms | 20 % |
| rerank (bge-reranker-v2-m3) | 20 % | 550.9 items/s, p50 58 ms | 92.5 items/s, p50 262 ms, p95 789 ms | 17 % |

Under load each model drops to about its quota and the shares add up to ~100 %
of the card. Contention shows most in tail latency (embed/rerank p95 ×10).
With `force`, the "alone" numbers are capped at the quota as well.
