# Sourced (hidden) by every tape. Shell helpers so the recorded commands stay short.
NODE=${HAMI_NODE:-$(kubectl get nodes -o name | head -1 | cut -d/ -f2)}

# Pods and their HAMi slice (GPU uuid stripped): memory MiB, compute %.
slices() {
  kubectl -n hami-demo get pods -o custom-columns='POD:.metadata.name,STATUS:.status.phase,SLICE (MiB,cores%):.metadata.annotations.hami\.io/vgpu-devices-allocated' \
    | sed -E 's/GPU-[0-9a-f-]+,NVIDIA,//; s/:;//'
}

# Scene 6 bench phase: chat | embed | rerank | all. Creates the Job from the
# suspended CronJob template with MODE set, waits, prints the summary.
bench() {
  local m=$1
  kubectl -n hami-demo delete job bench-$m --ignore-not-found >/dev/null
  kubectl -n hami-demo create job bench-$m --from=cronjob/bench --dry-run=client -o json \
    | jq --arg m "$m" '.spec.template.spec.containers[0].env[0].value = $m' \
    | kubectl apply -f - >/dev/null
  kubectl -n hami-demo wait --for=condition=complete job/bench-$m --timeout=300s >/dev/null
  kubectl -n hami-demo logs job/bench-$m | grep -E '^(===|  [a-z])'
}
