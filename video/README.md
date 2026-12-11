# Recording the demo (VHS)

One [VHS](https://github.com/charmbracelet/vhs) tape per scene, played in the
tested order 1, 2, 5, 3, 4, 6 against a real cluster. Long waits (image pulls,
vLLM start-up, benches) run hidden, so the clips only show commands and results.

The recorded result is [hami-demo.mp4](hami-demo.mp4) (113 s, devbe example).
`record.sh` writes to `video/out/` (ignored); copy `video/out/hami-demo.mp4`
here to update it.

## Requirements
`vhs` (≥ 0.12), `ttyd`, `ffmpeg`, `jq`, `kubectl` logged in to the cluster.
Ubuntu 24.04:

    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://repo.charm.sh/apt/gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/charm.gpg
    echo "deb [signed-by=/etc/apt/keyrings/charm.gpg] https://repo.charm.sh/apt/ * *" | sudo tee /etc/apt/sources.list.d/charm.list
    sudo apt update && sudo apt install -y vhs ttyd ffmpeg jq

On WSL, VHS's headless Chromium may also need: `libnss3 libatk1.0-0t64
libatk-bridge2.0-0t64 libcups2t64 libxkbcommon0 libxcomposite1 libxdamage1
libxrandr2 libgbm1 libpango-1.0-0 libcairo2 libasound2t64`.

## Record

    HAMI_KUBECONFIG=~/.kube/config ./video/record.sh        # all scenes → video/out/hami-demo.mp4
    ./video/record.sh scene-4                                # one scene → video/out/scene-4.mp4

- `HAMI_KUBECONFIG` (default `~/.kube/alldkub01-oidc.yaml`) and `HAMI_NODE`
  (default: first node) are read by `helpers.sh`; the path is never shown.
- The tapes use the `overlays/devbe` manifests; change the paths for another
  cluster. The GPU must be free; scene 1 deletes the demo's Deployments/Jobs.
- Real duration ~30 min (model downloads excluded: pre-pull the images and
  run scene 6 once to fill the `hf-cache` PVC); the video is a few minutes.
- `helpers.sh` defines `slices` (pods and their HAMi slice) and `bench <mode>`
  (scene 6 benchmark Job).

## Side by side with Grafana
Record the dashboard while the tapes run (OBS, or any screen recorder), then:

    ffmpeg -i video/out/hami-demo.mp4 -i grafana.mp4 -filter_complex "[0:v]scale=-2:900[a];[1:v]scale=-2:900[b];[a][b]hstack" side-by-side.mp4
