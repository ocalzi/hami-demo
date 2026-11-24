# Scene 3: allocate 1 GiB at a time up to TARGET_GB; HAMi stops us at the pod limit.
import os, torch
target = int(os.environ.get("TARGET_GB", "6")); blocks = []
print(f"torch sees total={torch.cuda.mem_get_info()[1]/2**30:.1f} GiB, trying {target} GiB", flush=True)
for i in range(1, target + 1):
    try:
        blocks.append(torch.empty(2**30, dtype=torch.uint8, device="cuda")); print(f"allocated {i} GiB", flush=True)
    except RuntimeError as e:
        print(f"FAILED at {i} GiB: {str(e).splitlines()[0]}", flush=True); break
