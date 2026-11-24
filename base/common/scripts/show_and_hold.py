# Scenes 2 and 5: print what the pod sees, hold some GPU memory, sleep.
import os, subprocess, time, torch
hold = float(os.environ.get("HOLD_GB", "1"))
print(subprocess.run(["nvidia-smi", "--query-gpu=name,memory.total,memory.used", "--format=csv,noheader"], capture_output=True, text=True).stdout.strip(), flush=True)
free, total = torch.cuda.mem_get_info()
print(f"torch sees total={total/2**30:.1f} GiB free={free/2**30:.1f} GiB", flush=True)
x = torch.empty(int(hold * 2**30), dtype=torch.uint8, device="cuda")
print(f"holding {hold} GiB, sleeping", flush=True)
while True: time.sleep(3600)
