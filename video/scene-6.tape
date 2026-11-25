# HAMi demo, scene 6: three models on one card. Run from the repo root: vhs video/scene-6.tape
Output video/out/scene-6.mp4
Set Shell bash
Set FontSize 20
Set Width 1600
Set Height 900
Set Padding 30
Set Theme "Catppuccin Mocha"
Set TypingSpeed 35ms
Set WaitTimeout 600s

# Hidden setup: kubeconfig, short prompt, helpers. Nothing of it is recorded.
Hide
Type "export KUBECONFIG=${HAMI_KUBECONFIG:-$HOME/.kube/alldkub01-oidc.yaml}; export PS1='> '; alias k='kubectl -n hami-demo'; source video/helpers.sh; clear"
Enter
Wait
Show
Hide
Type "_h s6_reset"
Enter
Wait
Show
Type "# Scene 6 — Qwen3-4B (12 GiB, 60 %), bge-m3 and a reranker (4 GiB, 20 % each)"
Enter
Sleep 1.5s
Type `k apply -k overlays/devbe/scene-6-models`
Enter
Wait
Sleep 2s
Hide
Type "_h s6_ready"
Enter
Wait
Show
Type `slices`
Enter
Wait
Sleep 3s
Type `k exec deploy/vllm-chat -- nvidia-smi --query-gpu=name,memory.total,memory.used --format=csv,noheader 2>/dev/null | grep -v HAMI`
Enter
Wait
Sleep 4s
Type "# Load the chat model alone, then all three together (60 s each)"
Enter
Sleep 1.5s
Type "bench chat"
Enter
Hide
Wait
Show
Sleep 4s
Type "bench all"
Enter
Hide
Wait
Show
Sleep 6s
Type "# One card, three models: under load each slows down, and p95 latency shows the contention"
Enter
Sleep 1.5s
