# Sourced (hidden) by every tape. Shell helpers so the recorded commands stay short.
NODE=${HAMI_NODE:-$(kubectl get nodes -o name | head -1 | cut -d/ -f2)}
K="kubectl -n hami-demo"

# Pods and their HAMi slice (GPU uuid stripped): memory MiB, compute %.
slices() {
  $K get pods -o custom-columns='POD:.metadata.name,STATUS:.status.phase,SLICE_MIB_CORES:.metadata.annotations.hami\.io/vgpu-devices-allocated' \
    | sed -E 's/GPU-[0-9a-f-]+,NVIDIA,//; s/:;//'
}

# Scene 6 bench phase: chat | embed | rerank | all. Creates the Job from the
# suspended CronJob template with MODE set, waits, prints the summary.
bench() {
  local m=$1
  $K delete job bench-$m --ignore-not-found >/dev/null
  $K create job bench-$m --from=cronjob/bench --dry-run=client -o json \
    | jq --arg m "$m" '.spec.template.spec.containers[0].env[0].value = $m' \
    | kubectl apply -f - >/dev/null
  $K wait --for=condition=complete job/bench-$m --timeout=300s >/dev/null
  $K logs job/bench-$m | grep -E '^(===|  [a-z])'
}

# Hidden steps: typed while the tape is hidden, they run silently and erase
# their own command line, so nothing of them shows when recording resumes.
_h() { "$@" >/dev/null 2>&1; printf '\e[1A\e[2K\r'; }
s1_reset()   { $K delete deploy,job --all --wait; sleep 15; }
s2_ready()   { $K wait --for=condition=Available deploy/share-small deploy/share-medium deploy/share-large --timeout=600s; sleep 10; }
s5_settle()  { sleep 20; }
s5_ready()   { $K wait --for=condition=Ready pod -l app=too-big --timeout=300s; }
s3_reset()   { $K scale deploy too-big --replicas=0; $K delete job oom-test --ignore-not-found; sleep 15; }
s3_done()    { $K wait --for=condition=Complete job/oom-test --timeout=300s; }
s4_reset()   { $K delete deploy share-small share-medium share-large too-big --ignore-not-found --wait; $K delete job oom-test --ignore-not-found; sleep 10; }
s4_ready()   { $K wait --for=condition=Available deploy/matmul-20 deploy/matmul-80 --timeout=600s; sleep 45; }
s4_alone()   { sleep 50; }
s6_reset()   { $K delete deploy matmul-20 matmul-80 --ignore-not-found --wait; sleep 10; }
s6_ready()   { $K wait --for=condition=Available deploy/vllm-chat deploy/vllm-embed deploy/vllm-rerank --timeout=900s; }

# Why is the current pod of app $1 not scheduled? Latest scheduler refusal of
# THIS pod only (events of older pods with the same app are ignored).
why() {
  local p; p=$($K get pod -l app=$1 -o jsonpath='{.items[0].metadata.name}')
  echo "pod $p:"
  $K get events --field-selector involvedObject.name=$p --sort-by=.lastTimestamp \
    -o custom-columns='REASON:.reason,MESSAGE:.message' --no-headers | grep -i insufficient | tail -1
}
