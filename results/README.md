# Results

Measured on the `devbe` example (RTX 4090 24 GB, HAMi 2.x, vLLM v0.23.0).
To be filled in from the dry run:

| Check | Expected | Measured |
|---|---|---|
| Scene 2: `nvidia-smi` in each pod | 4 / 8 / 10 GiB | |
| Scene 3: OOM | fails at 4 GiB | |
| Scene 4: TFLOPS 20 % vs 80 % | ~1:4 | |
| Scene 5: Pending reason | insufficient gpumem | |
| Scene 6: models fit their slices | 12 / 4 / 4 GiB | |
| Scene 6: chat tokens/s alone vs all | | |
| Scene 6: embeddings items/s alone vs all | | |
| Scene 6: reranker items/s alone vs all | | |
