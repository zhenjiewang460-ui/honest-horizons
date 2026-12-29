"""Independent audit of the published numbers (checker only, not part of the solution).

Own NumPy code, written from the definitions in docs/REPORT.md, not translated from the
MATLAB sources. It starts from the ORIGINAL files in feet and checks: units, targets, the
error table, the forward pass of the network, normalisers, and cars shared by blocks.
Usage: python3 -I tools/audit_independent.py PROJECT EXPORT_DIR RAW_US101_C RAW_I80_CSV
EXPORT_DIR holds audit_*.mat written by tools/export_audit.m.
"""
import sys
import numpy as np
from scipy.io import loadmat

root, exp, raw_c, raw_i80 = sys.argv[1:5]
FT = 0.3048
bad = []


def check(ok, text):
    print(("  ok    " if ok else "  FAIL  ") + text)
    if not ok:
        bad.append(text)


def smooth(y):
    """Centred parabola over 1.1 s for every sample with five neighbours on both sides."""
    out = y.copy()
    t = np.arange(-5, 6)
    w = np.linalg.pinv(np.vstack([np.ones(11), t, t * t]).T)[0]
    if len(y) >= 11:
        out[5:-5] = np.convolve(y, w[::-1], "valid")
    return out


def tracks(veh, frame, y):
    """(vehicle, first frame) -> positions, split where frames are missing."""
    o = np.lexsort((frame, veh))
    veh, frame, y = veh[o], frame[o], y[o]
    cut = np.flatnonzero((np.diff(veh) != 0) | (np.diff(frame) != 1)) + 1
    for a, b in zip(np.r_[0, cut], np.r_[cut, len(veh)]):
        yield int(veh[a]), int(frame[a]), y[a:b]


def forward(net, q, z):
    """GRU forward pass from the text-book equations, double precision."""
    n = net["N"]
    g = lambda k: np.asarray(n[k], float)
    qq = (q - net["qm"].reshape(1, 1, -1)) / net["qs"].reshape(1, 1, -1)
    zz = (z - net["zm"].reshape(1, -1)) / net["zs"].reshape(1, -1)
    m = g("R").shape[1]
    W, R, b = g("W"), g("R"), g("b").ravel()
    h = np.zeros((len(q), m))
    sg = lambda a: 1 / (1 + np.exp(-a))
    for t in range(q.shape[1]):
        a, k = qq[:, t, :] @ W.T + b, h @ R.T
        reset, update = sg(a[:, :m] + k[:, :m]), sg(a[:, m:2 * m] + k[:, m:2 * m])
        cand = np.tanh(a[:, 2 * m:] + reset * k[:, 2 * m:])
        h = h + update * (cand - h)
    u = np.tanh(np.hstack([h, zz]) @ g("D").T + g("d").ravel())
    return (u @ g("O").T + g("o").ravel()) * net["ys"].reshape(1, -1) + net["ym"].reshape(1, -1)


def audit(name, veh, gt, y_ft, vel_ft, published):
    A = loadmat(f"{exp}/audit_{name}.mat", simplify_cells=True)
    print(f"{name}: {len(A['veh'])} windows, {len(np.unique(A['veh']))} vehicles")
    frame = np.round((gt - A["t0ms"]) / 100).astype(int)
    pos, vel = {}, {}
    for v, f0, y in tracks(veh, frame, y_ft * FT):
        pos.setdefault(v, []).append((f0, y, smooth(y)))
    n = len(A["veh"])
    Y, now, slope = np.full((n, 25), np.nan), np.full(n, np.nan), np.full(n, np.nan)
    for i, (v, f) in enumerate(zip(A["veh"].astype(int), A["frame"].astype(int))):
        for f0, y, s in pos[v]:
            if f0 <= f and f + 50 < f0 + len(y):
                k = f - f0
                Y[i], now[i], slope[i] = s[k + 2:k + 51:2], y[k], (y[k] - y[k - 10])
    check(np.isfinite(Y).all(), "every window has its 5 s of future in the original file")
    e0 = np.abs(A["y0"] - now)
    check(e0.max() < 3, f"filtered against original position: median {np.median(e0):.3f} m, max {e0.max():.2f} m")
    d = np.abs(Y - A["y0"][:, None] - A["Y"])
    check(d.max() < 2e-3, f"targets rebuilt from feet: largest difference {1000 * d.max():.2f} mm")
    r = np.polyfit(slope, A["v0"], 1)[0]
    check(0.95 < r < 1.05, f"speed input is in m/s: slope against 1 s displacement {r:.3f}")
    if vel_ft is not None:
        key = dict(zip(zip(veh.astype(int), frame), vel_ft))
        w = np.array([key[(int(v), int(f))] for v, f in zip(A["veh"], A["frame"])]) * FT
        r = np.polyfit(w, A["v0"], 1)[0]
        check(0.95 < r < 1.05, f"speed input against the speed column of the file: slope {r:.3f}, median difference {np.median(A['v0'] - w):+.3f} m/s")
    T = Y - A["y0"][:, None]
    h = 0.2 * np.arange(1, 26)
    cv = np.sqrt(np.mean((A["v0"][:, None] * h - T) ** 2, 0))
    se, dif = 0, 0
    for s in range(3):
        p = A["v0"][:, None] * h + forward(A["N"][s], A["Q"].astype(float), A["Z"])[:, :25]
        p = np.maximum(p, 0)
        dif = max(dif, np.abs(p - A["P"][s]).max())
        se = se + np.mean((p - T) ** 2, 0) / 3
    gru = np.sqrt(se)
    check(dif < 5e-3, f"forward pass: largest difference to the project code {1000 * dif:.2f} mm")
    check(abs(cv[24] - published[0]) < 6e-3, f"constant speed, RMSE at 5 s: {cv[24]:.3f} m (published {published[0]:.3f})")
    check(abs(gru[24] - published[1]) < 6e-3, f"GRU, RMSE at 1/3/5 s: {gru[4]:.3f} {gru[14]:.3f} {gru[24]:.3f} m (published at 5 s {published[1]:.3f})")


def published(file, model, k, name=None):
    for line in open(f"{root}/results/{file}"):
        c = line.strip().split(",")
        if name:
            if c[:3] == [name, model, str(k)]:
                return float(c[6])
        elif c[:2] == [model, str(k)]:
            return float(c[6])
    raise KeyError((file, model, k))


def shared():
    print("Cars shared by the blocks (matched by clock time, position and lane)")
    lim = {"A": (0, 803), "B": (0, 691), "Corig": (0, 630)}
    D, W = {}, {}
    for b in lim:
        d = loadmat(f"{root}/data/processed/us101_{b}.mat", simplify_cells=True)
        t = float(d["t0ms"]) / 100 + d["frame"].astype(float)
        D[b] = (np.round(t).astype(np.int64), d["veh"].astype(int), d["y_mm"].astype(float) / 1000, d["lane"].astype(int), d["x_mm"].astype(float) / 1000)
        W[b] = float(d["t0ms"]) / 1000
    for a, b, role in (("A", "B", "training / development and calibration"), ("B", "Corig", "calibration / test"), ("A", "Corig", "training / test")):
        gap = W[b] - (W[a] + lim[a][1])
        ta, va, ya, la, xa = D[a]
        tb, vb, yb, lb, xb = D[b]
        both = np.intersect1d(np.unique(ta), np.unique(tb))
        pairs = {}
        for t in both[::20]:
            i, j = np.flatnonzero(ta == t), np.flatnonzero(tb == t)
            dy = np.abs(ya[i][:, None] - yb[j][None]) + np.abs(xa[i][:, None] - xb[j][None])
            for p, q in zip(*np.nonzero((dy < 0.6) & (la[i][:, None] == lb[j][None]))):
                pairs[(va[i][p], vb[j][q])] = pairs.get((va[i][p], vb[j][q]), 0) + 1
        pairs = [k for k, c in pairs.items() if c >= 3]
        # does such a car have usable time in both blocks? (last forecast origin limit - 5 s, first + 4 s)
        ea, sb = W[a] * 10 + (lim[a][1] - 5) * 10, W[b] * 10
        use = 0
        for p, q in pairs:
            use += (ta[va == p].min() + 40 <= ea) and (tb[vb == q].max() - 50 >= sb + 40)
        u = np.unique(va)
        f, l = np.array([ta[va == v].min() for v in u]), np.array([ta[va == v].max() for v in u])
        bound = int(np.sum((f + 40 <= ea) & (l >= sb + 90)))      # needs no matching at all
        print(f"  {a:5s} -> {b:5s} {role}: usable parts {gap:+.1f} s apart, files overlap by {len(both) / 10:.0f} s")
        print(f"        cars in both by matching: {len(pairs)}, of these usable in both: {use}; upper bound without matching: {bound} of {len(u)}")
        check(gap >= 59.9, f"{a} ends at least 60 s before {b} starts")


def normalisers():
    print("Origin of the normalisers and of the calibration")
    a, b = (loadmat(f"{root}/cache/win_{k}.mat", simplify_cells=True)["W"] for k in "AB")
    m = loadmat(f"{root}/cache/m1_gru_K4_s1.mat", simplify_cells=True)["M"]["G"]
    va, vb = float(np.mean(a["hV"])), float(np.mean(b["hV"]))
    q = float(np.ravel(m["qm"])[0])
    check(abs(q - va) < 1e-3 * va + 1e-9 or abs(q - va) < 0.1 * abs(va - vb), f"mean speed in the network {q:.4f}, block A {va:.4f}, block B {vb:.4f} m/s")


print("Independent audit, NumPy", np.__version__)
M = np.loadtxt(raw_c, usecols=(0, 3, 5, 11))
audit("Corig", M[:, 0], M[:, 1], M[:, 2], M[:, 3], (published("logs/check_mirror_C.txt", "cv", 0, "Corig"), published("logs/check_mirror_C.txt", "gru", 4, "Corig")))
del M
M = np.loadtxt(raw_i80, delimiter=",", skiprows=1, usecols=(0, 1, 3, 5))
rec = M[:, 2] - 100 * M[:, 1]
for name, u in zip(("I1", "I2", "I3"), np.unique(rec)):
    if name != "I2":
        k = rec == u
        audit(name, M[k, 0], M[k, 2], M[k, 3], None, (published(f"final_{name}_benchmark.csv", "cv", 0), published(f"final_{name}_benchmark.csv", "gru", 4)))
shared()
normalisers()
print("AUDIT " + ("PASSED" if not bad else "FOUND %d DIFFERENCES" % len(bad)))
sys.exit(bool(bad))
