# HAMi demo, scene 4: compute quotas. Run from the repo root: vhs video/scene-4.tape
Output video/out/scene-4.mp4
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
Type "_h s4_reset"
Enter
Wait
Show
Type "# Scene 4 — the same fp16 matmul at 20 % and at 80 % of the GPU"
Enter
Sleep 1.5s
Type `k apply -k overlays/devbe/scene-4-compute`
Enter
Wait
Sleep 1s
Hide
Type "_h s4_ready"
Enter
Wait
Show
Type `k logs deploy/matmul-20 --tail=4; echo ---; k logs deploy/matmul-80 --tail=4`
Enter
Wait
Sleep 5s
Type "# Stop the 80 % pod: does the 20 % one take the free GPU?"
Enter
Sleep 1.5s
Type `k scale deploy matmul-80 --replicas=0`
Enter
Wait
Sleep 1s
Hide
Type "_h s4_alone"
Enter
Wait
Show
Type `k logs deploy/matmul-20 --tail=4`
Enter
Wait
Sleep 3s
Type "# No: the quota is enforced (GPU_CORE_UTILIZATION_POLICY=force)"
Enter
Sleep 1.5s
Sleep 3s
