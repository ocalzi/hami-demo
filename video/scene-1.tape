# HAMi demo, scene 1: one card, ten slots. Run from the repo root: vhs video/scene-1.tape
Output video/out/scene-1.mp4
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
Type `k delete deploy,job --all --wait >/dev/null 2>&1; sleep 15; clear`
Enter
Wait
Show
Type "# Scene 1 — one RTX 4090, registered by HAMi as 10 slots"
Enter
Sleep 1.5s
Type `kubectl get node $NODE -o jsonpath='{.metadata.annotations.hami\.io/node-nvidia-register}' | jq '.[] | {type, count, devmem, devcore, mode}'`
Enter
Wait
Sleep 4s
Type `kubectl get node $NODE -o jsonpath='{.status.allocatable.nvidia\.com/gpu}{" vGPU slots allocatable\n"}'`
Enter
Wait
Sleep 4s
