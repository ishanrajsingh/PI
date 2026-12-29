# prints when the machine did not run us for a while, or was slow to sync a file
import os, threading, time
def sleeper():
    while True:
        t = time.monotonic(); time.sleep(0.002); d = (time.monotonic() - t) * 1e3
        if d > 20: print(f"MACHINE at {time.time():.3f}: sleep of 2 ms took {d:.1f}", flush=True)
def syncer():
    f = os.open("/tmp/sync", os.O_CREAT | os.O_WRONLY)
    while True:
        t = time.monotonic(); os.write(f, b"x"); os.fsync(f); d = (time.monotonic() - t) * 1e3
        if d > 20: print(f"DISK at {time.time():.3f}: fsync took {d:.1f}", flush=True)
        time.sleep(0.1)
threading.Thread(target=sleeper, daemon=True).start(); syncer()
