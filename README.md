# HAMi demo — share one NVIDIA GPU between pods

A live demo of [HAMi](https://github.com/Project-HAMi/HAMi) in six scenes: one
GPU split into memory/compute slices, enforced in software (HAMi-core), from a
`nvidia-smi` per pod to three models (chat, embeddings, reranker) serving a RAG
pipeline from a single card.

- **Storyline, isolation comparison and conclusion:** [docs/storyline.md](docs/storyline.md)
- **Measured results:** [results/](results/)
- **Recording (≈2 min, scenes 1, 2, 5, 3, 4, 6):** [video/hami-demo.mp4](video/hami-demo.mp4)

## Layout

```
base/                 generic manifests (namespace hami-demo)
  common/             namespace + demo scripts (ConfigMap) — apply first
  scene-2-sharing/    3 pods, 4/8/10 GiB, 20/30/50 % of compute
  scene-3-oom/        a 4 GiB slice tries to allocate 6 GiB
  scene-4-compute/    the same matmul at 20 % and 80 % of compute
  scene-5-scheduling/ an 8 GiB pod that does not fit (Pending)
  scene-6-models/     vLLM: Qwen3-4B (12 GiB/60 %), bge-m3, bge-reranker-v2-m3 (4 GiB/20 %) + bench
overlays/devbe/       example: k3s + gpu-operator, RTX 4090 24 GB, NVIDIA runtime as a RuntimeClass
argocd/               one manual-sync Argo CD Application per scene (how the demo was run)
platform/hami/        HAMi Helm values (gpuCorePolicy force) and its Argo CD Application
platform/monitoring/  scrape jobs: DCGM, HAMi scheduler/device plugin, vLLM
platform/grafana/     dashboard "HAMi — GPU sharing"
video/                VHS tapes to record the demo, and the recording hami-demo.mp4
```

## Prerequisites

- A Kubernetes cluster with HAMi installed (device plugin, scheduler, webhook),
  one NVIDIA GPU with **≥ 24 GB** for the sizes used here (adapt `gpumem` otherwise).
- Scene order: 1, 2, 5, 3, 4, 6 (see the storyline: a 24 GB card registers a
  little less than 24,576 MiB).
- Pods set `schedulerName: hami-scheduler` explicitly: a pod requesting
  `nvidia.com/gpumem` that lands on the default scheduler can never be placed.
- If the NVIDIA runtime is not the default runtime, add `runtimeClassName`
  (see `overlays/devbe`).
- Scene 6: a default StorageClass (or patch `hf-cache`), internet access to
  Hugging Face (~10 GB of models, cached in the PVC).

## Run

```bash
kubectl apply -k base/common                 # or overlays/<cluster>/common
kubectl apply -k base/scene-2-sharing        # one scene at a time, see docs/storyline.md
kubectl -n hami-demo logs deploy/share-small
kubectl delete -k base/scene-2-sharing
```

The demo can also be driven by Argo CD with one manual-sync Application per
scene, which is how it ran on the `devbe` example: see [argocd/README.md](argocd/README.md).

Scenes 2–5 use `pytorch/pytorch:2.5.1-cuda12.4-cudnn9-runtime`; scene 6 uses
`vllm/vllm-openai:v0.23.0`. Pre-pull both before a live demo.
