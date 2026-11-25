#!/bin/bash
# Record the whole demo, scene by scene in the tested order, then join the clips.
# Run from the repo root. The cluster must have HAMi and a free GPU.
#   HAMI_KUBECONFIG=~/.kube/config ./video/record.sh            # all scenes
#   ./video/record.sh scene-4                                    # one scene
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p video/out
scenes=${*:-scene-1 scene-2 scene-5 scene-3 scene-4 scene-6}
for s in $scenes; do echo "== recording $s"; vhs "video/$s.tape"; done
if [ $# -eq 0 ]; then
  for s in $scenes; do echo "file '$s.mp4'"; done > video/out/list.txt
  ffmpeg -loglevel error -y -f concat -safe 0 -i video/out/list.txt -c copy video/out/hami-demo.mp4
  echo "== video/out/hami-demo.mp4"
fi
