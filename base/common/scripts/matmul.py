# Scene 4: fp16 matmul loop, prints TFLOPS every 5 s.
import time, torch
n = 8192; a = torch.randn(n, n, device="cuda", dtype=torch.float16); b = torch.randn(n, n, device="cuda", dtype=torch.float16)
while True:
    t = time.time(); it = 0
    while time.time() - t < 5:
        torch.mm(a, b); torch.cuda.synchronize(); it += 1
    print(f"{2 * n**3 * it / (time.time() - t) / 1e12:6.1f} TFLOPS", flush=True)
