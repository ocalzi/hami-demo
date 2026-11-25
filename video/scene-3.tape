# HAMi demo, scene 3: memory isolation. Run from the repo root: vhs video/scene-3.tape
Output video/out/scene-3.mp4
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
Type "# Scene 3 — a 4 GiB slice tries to allocate 6 GiB, 1 GiB at a time"
Enter
Sleep 1.5s
Hide
Type `k scale deploy too-big --replicas=0 >/dev/null; k delete job oom-test --ignore-not-found >/dev/null; sleep 15`
Enter
Wait
Show
Type `k apply -k overlays/devbe/scene-3-oom`
Enter
Wait
Sleep 1s
Hide
Type `k wait --for=condition=Complete job/oom-test --timeout=300s >/dev/null`
Enter
Wait
Show
Type `k logs job/oom-test | grep -E 'allocated|FAILED|OOM' | cut -c1-110`
Enter
Wait
Sleep 5s
Type "# The other pods are untouched"
Enter
Sleep 1.5s
Type `k get pods -l app.kubernetes.io/part-of=hami-demo`
Enter
Wait
Sleep 4s
