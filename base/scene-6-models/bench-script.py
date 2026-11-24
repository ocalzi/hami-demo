# HAMi demo, scene 6: load the 3 models, alone then together, and print throughput.
# MODE: chat | embed | rerank | all   DURATION: seconds per phase
import asyncio, os, time, aiohttp, statistics

DURATION = int(os.environ.get("DURATION", "60"))
MODE = os.environ.get("MODE", "all")
CHAT = "http://vllm-chat:8000/v1/chat/completions"
EMBED = "http://vllm-embed:8000/v1/embeddings"
RERANK = "http://vllm-rerank:8000/v1/rerank"
TEXT = ("HAMi shares one GPU between several pods by intercepting CUDA calls; "
        "each pod sees a card the size of its memory limit and is throttled to its compute share. ") * 8

async def chat_worker(s, stats, stop):
    while time.time() < stop:
        t = time.time()
        async with s.post(CHAT, json={"model": "qwen3-4b", "max_tokens": 256, "temperature": 0.7,
                "messages": [{"role": "user", "content": "Write a short story about a GPU shared by three models. /no_think"}]}) as r:
            j = await r.json()
        stats["tokens"] += j.get("usage", {}).get("completion_tokens", 0)
        stats["lat"].append(time.time() - t)

async def embed_worker(s, stats, stop):
    while time.time() < stop:
        t = time.time()
        async with s.post(EMBED, json={"model": "bge-m3", "input": [TEXT] * 16}) as r:
            await r.read()
        stats["items"] += 16; stats["lat"].append(time.time() - t)

async def rerank_worker(s, stats, stop):
    while time.time() < stop:
        t = time.time()
        async with s.post(RERANK, json={"model": "bge-reranker-v2-m3", "query": "How does HAMi isolate GPU memory?",
                "documents": [TEXT] * 16}) as r:
            await r.read()
        stats["items"] += 16; stats["lat"].append(time.time() - t)

async def main():
    plan = {"chat": [("chat", chat_worker, 4)], "embed": [("embed", embed_worker, 2)],
            "rerank": [("rerank", rerank_worker, 2)]}
    plan["all"] = plan["chat"] + plan["embed"] + plan["rerank"]
    stats = {n: {"tokens": 0, "items": 0, "lat": []} for n in ("chat", "embed", "rerank")}
    stop = time.time() + DURATION
    async with aiohttp.ClientSession(timeout=aiohttp.ClientTimeout(total=600)) as s:
        await asyncio.gather(*[w(s, stats[n], stop) for n, w, c in plan[MODE] for _ in range(c)])
    print(f"=== MODE={MODE} DURATION={DURATION}s")
    for n, st in stats.items():
        if not st["lat"]: continue
        p50 = statistics.median(st["lat"]); p95 = sorted(st["lat"])[int(len(st["lat"]) * .95) - 1]
        if n == "chat":
            print(f"  chat   : {st['tokens']/DURATION:7.1f} output tokens/s | {len(st['lat'])} requests | latency p50 {p50:.2f}s p95 {p95:.2f}s")
        else:
            print(f"  {n:7}: {st['items']/DURATION:7.1f} items/s        | {len(st['lat'])} batches  | latency p50 {p50:.3f}s p95 {p95:.3f}s")

asyncio.run(main())
