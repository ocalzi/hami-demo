# Running the demo with Argo CD

How the demo was run on the `devbe` example: HAMi installed by Argo CD, and **one
manual-sync Application per scene**, so each scene starts with one sync and the
scenes never fight over the GPU.

## 1. HAMi

`platform/hami/argocd-app.yaml` (chart `hami` 2.11.0, auto-sync) with the values in
`platform/hami/values.yaml`: NVIDIA runtime as a RuntimeClass, `gpuCorePolicy: force`,
kube-scheduler image matching the cluster version.

## 2. The scene apps

`argocd/apps/hami-demo-*.yaml`, destination the local cluster, path
`overlays/devbe/<scene>` (copy the overlay for another cluster). Replace `REPO_URL`
with this repository's URL, then:

    sed -i "s#REPO_URL#https://git.example.com/you/hami-demo.git#" argocd/apps/*.yaml platform/hami/argocd-app.yaml
    kubectl apply -f platform/hami/argocd-app.yaml -f argocd/apps/

No `syncPolicy.automated` on the scene apps: sync them by hand, in order.

| Order | App | Before syncing |
|---|---|---|
| 1 | — (scene 1 only reads the node) | GPU free |
| 2 | `hami-demo-common`, then `hami-demo-scene-2-sharing` | |
| 3 | `hami-demo-scene-5-scheduling` | scene 2 running |
| 4 | `hami-demo-scene-3-oom` | scale `too-big` to 0 (a 24 GB card registers ~24,564 MiB) |
| 5 | `hami-demo-scene-4-compute` | delete scenes 2, 3, 5 resources |
| 6 | `hami-demo-scene-6-models` | delete scene 4; first run downloads ~10 GB into `hf-cache` |

To trigger a sync from the CLI without `argocd`:

    kubectl -n argocd patch application hami-demo-scene-2-sharing --type merge \
      -p '{"operation":{"sync":{"revision":"main"}}}'

## 3. Metrics and dashboard

- `platform/monitoring/scrape-configs.yaml`: the scrape jobs (DCGM, HAMi scheduler and
  device plugin, vLLM) for Prometheus or vmagent; add an external label `cluster`.
- `platform/grafana/hami-dashboard.json`: dashboard "HAMi — GPU sharing" (card,
  slices per pod, scheduler refusals, vLLM). Import it, or load it with the Grafana
  sidecar (ConfigMap labelled `grafana_dashboard: "1"`).
- Scene markers: post Grafana annotations (`POST /api/annotations`, tag `hami-demo`)
  at each scene start to see the steps on the curves.

## 4. Clean up

Delete each scene app's resources (or the `hami-demo` namespace). The `hf-cache` PVC
holds the models; delete it when the demo will not run again soon.
