# HAMi demo, scene 5: the scheduler refuses what does not fit. Run from the repo root: vhs video/scene-5.tape
Output video/out/scene-5.mp4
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
Type "# Scene 5 — 22 GiB handed out; ask for 8 GiB more"
Enter
Sleep 1.5s
Type `k apply -k overlays/devbe/scene-5-scheduling`
Enter
Wait
Sleep 2s
Hide
Type `sleep 20`
Enter
Wait
Show
Type `k get pods -l app=too-big`
Enter
Wait
Sleep 2s
Type `k get events --field-selector involvedObject.kind=Pod | grep too-big | grep -m1 Insufficient | cut -c1-140`
Enter
Wait
Sleep 4s
Type "# Free 10 GiB: the waiting pod starts on its own"
Enter
Sleep 1.5s
Type `k scale deploy share-large --replicas=0`
Enter
Wait
Sleep 1s
Hide
Type `k wait --for=condition=Ready pod -l app=too-big --timeout=300s >/dev/null`
Enter
Wait
Show
Type `slices`
Enter
Wait
Sleep 5s
