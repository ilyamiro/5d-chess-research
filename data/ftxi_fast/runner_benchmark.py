"""par_clean.py <rounds> <bin>... : runner-like comparison of ftxi builds.

Models a 4-vCPU GitHub runner playing 4 games at once: 4 copies of the build run
together on CPUs 2-5 (two physical cores and their SMT twins), each doing the same
fixed work as clean.py (go depth 50 on 30 positions, seed 7). Speed is the wall
time until all 4 finish. A batch is repeated when, during it, the rest of the
machine was busier than MAXBUSY cores. Builds alternate in A B B A order.
"""
import os, threading, subprocess, sys, time, statistics as st
CPUS, DRIVER = [2, 3, 4, 5], 0
MAXBUSY = 0.5
F = os.environ.get("FTXI_POS_DIR", ".")
POS = open(os.environ.get("POS", F + "/pos.txt")).read().split("\n")[:30]
os.sched_setaffinity(0, {DRIVER})
HZ = os.sysconf("SC_CLK_TCK")

def cpustat():
    t = {}
    for l in open("/proc/stat"):
        if l.startswith("cpu"):
            f = l.split(); v = list(map(int, f[1:9])); t[f[0]] = (sum(v), v[3] + v[4])
    return t

def busy(a, b, k):
    return ((b[k][0] - a[k][0]) - (b[k][1] - a[k][1])) / HZ

def wait_idle():
    while True:
        a = cpustat(); time.sleep(1); b = cpustat()
        if busy(a, b, "cpu") < MAXBUSY: return

def batch(b):
    wait_idle()
    a = cpustat(); t0 = time.time()
    def drive(c):
        p = subprocess.Popen(["taskset", "-c", str(c), b, "mcts", "-s", "7"], stdin=subprocess.PIPE,
                             stdout=subprocess.PIPE, text=True, bufsize=1)
        for x in POS:
            p.stdin.write(x + "\ngo depth 50\n")
            while True:
                l = p.stdout.readline()
                if l.startswith(("bestmove", "nobestmove")) or not l: break
        p.stdin.write("quit\n"); p.stdin.close(); p.wait()
    ts = [threading.Thread(target=drive, args=(c,)) for c in CPUS]
    for x in ts: x.start()
    for x in ts: x.join()
    wall = time.time() - t0; z = cpustat()
    other = busy(a, z, "cpu") - sum(busy(a, z, f"cpu{c}") for c in CPUS) - 0.01 * wall
    return wall, other / wall

R = int(sys.argv[1]); bins = sys.argv[2:]
order = []
for r in range(R): order += bins if r % 2 == 0 else bins[::-1]
res = {b: [] for b in bins}
for b in order:
    while True:
        wall, other = batch(b)
        ok = other < MAXBUSY
        print(f"{os.path.basename(b):12s} 4 games wall {wall:6.2f}s machine {other:.2f} cores {'ok' if ok else 'DIRTY, repeat'}", flush=True)
        if ok: break
    res[b].append(wall)
print()
base = st.median(res[bins[0]])
for b in bins:
    c = res[b]
    print(f"{os.path.basename(b):12s} median wall {st.median(c):6.2f}s  range {min(c):.2f}-{max(c):.2f}  speed x{base / st.median(c):.3f}")
