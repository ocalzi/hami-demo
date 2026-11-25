# Storyline (20–25 min)

## Scene 1 — one card, ten slots (2 min)
HAMi registers each GPU as N slots (here 10) with its memory and compute:

```bash
kubectl get node <node> -o jsonpath='{.metadata.annotations.hami\.io/node-nvidia-register}'
kubectl get node <node> -o jsonpath='{.status.allocatable.nvidia\.com/gpu}'   # 10
```
Open the HAMi WebUI: the card is empty.

## Scene 2 — several pods share the card (5 min)
`base/scene-2-sharing`: three pods, 4 / 8 / 10 GiB, 20 / 30 / 50 % of compute.
Each pod prints `nvidia-smi` and `torch.cuda.mem_get_info()`: it **sees a card
the size of its limit**, not the physical card. WebUI: three slices, 2 GiB left.

## Scene 3 — memory isolation (3 min)
`base/scene-3-oom`: a 4 GiB slice allocates 1 GiB at a time towards 6 GiB and
fails with CUDA out of memory at the limit. The scene-2 pods keep running.
Run it **after scene 5**: a "24 GB" card registers less than 24,576 MiB (an
RTX 4090 reports 24,564), so 4 + 8 + 8 + 4 GiB does not fit — scene 3 only
starts once scene 5's pod is gone. Running order: 1, 2, 5, 3, 4, 6.

## Scene 4 — compute quotas (4 min)
`base/scene-4-compute`: the same fp16 matmul at 20 % and 80 %. TFLOPS printed
every 5 s show roughly 1:4. Stop the 80 % pod: the 20 % one **stays capped** — a
quota, not plain time-slicing.

The cap depends on HAMi's `gpuCorePolicy`:
- `default` (chart default): `gpucores` is enforced **only while other tasks
  share the GPU** — work-conserving, a pod alone uses the whole card;
- `force`: always enforced; `disable`: never.

The scene-4 pods set `GPU_CORE_UTILIZATION_POLICY=force` themselves so the cap
shows on any cluster. Talking point: `default` shares under contention and
wastes nothing when the card is idle; `force` gives predictable shares.

## Scene 5 — scheduling refuses what does not fit (3 min)
With scene 2 running (22 GiB given out), `base/scene-5-scheduling` asks for
8 GiB: Pending, with a clear `hami-scheduler` event. Delete `share-large`: it
starts. Without `schedulerName: hami-scheduler` (or with the webhook down) the
same pod would go to the default scheduler and stay Pending forever.

## Scene 6 — three models on one card, with numbers (5–7 min)
`base/scene-6-models` (card free first):

| Model | Role | `gpumem` | `gpucores` |
|---|---|---|---|
| Qwen/Qwen3-4B | chat / agent | 12 GiB | 60 |
| BAAI/bge-m3 | embeddings | 4 GiB | 20 |
| BAAI/bge-reranker-v2-m3 | reranker | 4 GiB | 20 |

Inside a pod vLLM sees a card of its `gpumem`; `--gpu-memory-utilization`
applies to that size. Measure with the `bench` CronJob template
(`MODE=chat|embed|rerank|all`, one Job per phase):
1. each model alone — the reference (with `gpuCorePolicy: default` a model
   alone uses the whole card; with `force` it is capped at its quota);
2. all three together — each drops towards its share, total throughput stays
   close to what the card can do;
3. priority by quota — chat at 80 %, the others at 10: chat latency improves
   under load.

Then show a RAG pipeline (embeddings → reranker → chat) served by the one card.
Limits to show or tell: the noisy neighbour (shared L2 and memory bandwidth)
and the shared failure domain (an Xid or reset stops every model on the card).

## Isolation: where HAMi-core sits

| | Time-slicing | **HAMi-core** | MPS | MIG |
|---|---|---|---|---|
| Memory limit | none | **yes, software** | yes, per client | yes, hardware |
| Compute limit | none | **yes, cap (throttling)** | yes (% of SMs) | yes, dedicated SMs |
| Kernels of two pods at once | no | no | yes | yes |
| Memory protection between pods | yes | yes | weaker (shared context) | full |
| Fatal GPU error | hits all | **hits all** | hits all clients | stays in its partition |
| L2 / bandwidth | shared | shared | shared | partitioned |
| Arbitrary sizes | n/a | **yes** | yes | fixed profiles |
| Consumer GPUs (e.g. RTX 4090) | yes | **yes** | yes | no |

## Conclusion — back to scene 1's ten slots
1. **The ten slots are accounting, not hardware partitions.** HAMi guarantees
   memory quotas (scene 3), compute caps (scenes 4, 6) and a scheduler that
   refuses what does not fit (scene 5).
2. **What it does not guarantee:** performance isolation (shared cache and
   bandwidth, scene 6's noisy neighbour) and fault isolation (one card, one
   failure domain).
3. **Next steps:**
   - stronger isolation → MIG-capable GPUs (H100, RTX PRO 6000 Blackwell…),
     which HAMi can also manage;
   - more robust scheduling → HAMi's DRA driver
     ([k8s-dra-driver](https://github.com/Project-HAMi/k8s-dra-driver)): no
     webhook nor second scheduler, the GPU's capacity visible to Kubernetes.
4. **Where it fits:** a single consumer GPU used to the full for dev, demos and
   internal models; production SLAs call for MIG, and DRA once it matures.
