# HAMi demo, scene 2: three pods share the card. Run from the repo root: vhs video/scene-2.tape
Output video/out/scene-2.mp4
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
Type "# Scene 2 — three pods: 4/8/10 GiB, 20/30/50 % of compute"
Enter
Sleep 1.5s
Type `k apply -k overlays/devbe/common >/dev/null && k apply -k overlays/devbe/scene-2-sharing`
Enter
Wait
Sleep 2s
Hide
Type `k wait --for=condition=Available deploy/share-small deploy/share-medium deploy/share-large --timeout=600s >/dev/null; sleep 10`
Enter
Wait
Show
Type `slices`
Enter
Wait
Sleep 4s
Type "# Each pod sees a card the size of its slice, not 24 GB"
Enter
Sleep 1.5s
Type `for d in share-small share-medium share-large; do echo "$d: $(k logs deploy/$d | grep -m1 MiB)"; done`
Enter
Wait
Sleep 5s
