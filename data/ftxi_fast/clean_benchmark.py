"""clean.py <rounds> <bin>... : load-free comparison of ftxi builds.

Each run plays the same fixed work (go depth 50 on 30 positions, seed 7) with the
engine pinned to CORE; its hyperthread twin is kept empty. Speed is playouts per
second of the engine's own CPU time (getrusage), so time spent waiting for the
CPU does not count. A run is thrown away and repeated when, during it, anything
else ran on CORE or its twin, or more than MAXBUSY cores were busy elsewhere
(turbo clocks depend on that). Builds alternate in A B B A order.
"""
import os, re, subprocess, sys, time, statistics as st
CORE, TWIN, DRIVER = 6, 7, 0
MAXBUSY = 0.5           # cores busy elsewhere on the machine (the desktop alone is ~0.3)
F = os.environ.get("FTXI_POS_DIR", ".")
POS = open(os.environ.get("POS", F + "/pos.txt")).read().split("\n")[:int(os.environ.get("NPOS", 30))]
DEPTH = os.environ.get("DEPTH", "50")
os.sched_setaffinity(0, {DRIVER})
HZ = os.sysconf("SC_CLK_TCK")

def cpustat():
    t = {}
    for l in open("/proc/stat"):
        if l.startswith("cpu"):
            f = l.split(); v = list(map(int, f[1:9]))
            t[f[0]] = (sum(v), v[3] + v[4])          # total, idle+iowait
    return t

def busy(a, b, k):
    tot = b[k][0] - a[k][0]; idle = b[k][1] - a[k][1]
    return (tot - idle) / HZ, tot / HZ

def wait_idle():
    for k in range(10**9):
        a = cpustat(); time.sleep(1); b = cpustat()
        if busy(a, b, f"cpu{CORE}")[0] < 0.05 and busy(a, b, f"cpu{TWIN}")[0] < 0.05 \
           and busy(a, b, "cpu")[0] < MAXBUSY: return
        if k % 60 == 59: print(f"  waiting for an idle machine ({k + 1} s)", flush=True)

def freq():
    return int(open(f"/sys/devices/system/cpu/cpu{CORE}/cpufreq/scaling_cur_freq").read())

def one(b):
    wait_idle()
    a = cpustat(); fs = []
    p = subprocess.Popen(["taskset", "-c", str(CORE), b, "mcts", "-s", "7"], stdin=subprocess.PIPE,
                         stdout=subprocess.PIPE, text=True, bufsize=1)
    for x in POS:
        p.stdin.write(x + "\ngo depth " + DEPTH + "\n")
        while True:
            l = p.stdout.readline()
            if l.startswith(("bestmove", "nobestmove")) or not l: break
        fs.append(freq())
    p.stdin.write("quit\n"); p.stdin.close()
    _, _, ru = os.wait4(p.pid, 0)
    z = cpustat()
    cpu = ru.ru_utime + ru.ru_stime
    core_busy, wall = busy(a, z, f"cpu{CORE}")
    twin_busy, _ = busy(a, z, f"cpu{TWIN}")
    all_busy, _ = busy(a, z, "cpu")
    other = all_busy - core_busy - wall * 0.01          # driver on cpu0 counts as ~1%
    clean = twin_busy < 0.02 * wall and core_busy - cpu < 0.02 * wall + 0.05 and other < MAXBUSY * wall
    return dict(cpu=cpu, wall=wall, twin=twin_busy, extra=core_busy - cpu, other=other / wall,
                mhz=st.mean(fs) / 1000, clean=clean)

R = int(sys.argv[1]); bins = sys.argv[2:]
order = []
for r in range(R): order += bins if r % 2 == 0 else bins[::-1]
res = {b: [] for b in bins}; work = {}
for b in order:
    while True:
        x = one(b)
        print(f"{os.path.basename(b):12s} cpu {x['cpu']:6.2f}s wall {x['wall']:6.2f}s twin {x['twin']:.2f}s "
              f"other-on-core {x['extra']:+.2f}s machine {x['other']:.2f} cores {x['mhz']:.0f} MHz "
              f"{'ok' if x['clean'] else 'DIRTY, repeat'}", flush=True)
        if x["clean"]: break
    res[b].append(x["cpu"])
print()
base = st.median(res[bins[0]])
for b in bins:
    c = res[b]
    print(f"{os.path.basename(b):12s} median cpu {st.median(c):6.2f}s  range {min(c):.2f}-{max(c):.2f}  "
          f"speed x{base / st.median(c):.3f}  (x{base / max(c):.3f} to x{base / min(c):.3f} vs base median)")
