"""One matched grid at four horizons. No random sampling or floating-point counts."""
import mlx.core as mx
import policy_stress

BLOCK = 8 ** 6
WINDOWS = (3, 7, 14, 30)
KEYS = ("closed", "orders", "finished", "worn", "repairs", "exposed", "homes", "cushion", "waiting")

# One thread handles eight cart disruption levels. No dependence on SIMD
# group width. Read the same 30 public rows at every point. Group sums
# stay within signed int32 even at 30 * 480 * 131072 closed half-hours.
_SOURCE = """
    const uint i = thread_position_in_grid.x;
    const int crew = i & 7, wear = (i >> 3) & 7, pantry = (i >> 6) & 7;
    const int wages = (i >> 9) & 7, relief = (i >> 12) & 7;
    const int parts = (i >> 15) & 1, demand = (i >> 16) & 1;
    const int absence = (i >> 17) & 1, delayed = (i >> 18) & 1;
    int count[12] = {};
    for (int cart = 0; cart < 8; ++cart) {
        int queue = 0, lost = 0, strained = 0, offset = 0;
        const int recovery = (14 - cart - crew) / 7;
        for (int d = 0; d < 30; ++d) {
            const int k = 9 * d;
            const int labour = crew + (d >= 7 ? 2 * absence : 0);
            const int cost = d < 3 ? 6 * parts * path[k+4] : 0;
            const int load = cart * path[k+1] + labour * path[k+2] + wear * path[k+3] + cost;
            queue = metal::max(0, queue + load / 12 - recovery);
            lost += path[k] + 12 * metal::min(8, queue);
            const int aid = metal::max(0, relief - (d >= 14 ? 2 * delayed : 0));
            const int need = (pantry + (d >= 3 ? demand : 0)) * path[k+5];
            const int pressure = need + wages * (path[k+6] - path[k+7]) + labour * path[k+8];
            strained |= int(pressure > path[k+6] + aid * path[k+7]);
            if (d == 2 || d == 6 || d == 13 || d == 29) {
                count[offset++] += int(queue == 0);
                count[offset++] += strained;
                count[offset++] += lost;
            }
        }
    }
    for (int j = 0; j < 12; ++j) out[i * 12 + j] = count[j];
"""
_kernel = None


def scores(paths, seconds):
    global _kernel
    policy_stress.validate(paths, days=30, maximum=8)
    if mx.default_device() != mx.gpu or not mx.metal.is_available():
        raise RuntimeError("Metal required")
    if _kernel is None:
        _kernel = mx.fast.metal_kernel(name="stillwick_review", input_names=["path"],
                                       output_names=["out"], source=_SOURCE)
    blocks = 16 if seconds >= 9 else 8 if seconds >= 7 else 4 if seconds >= 5 else 1
    threads = blocks * BLOCK // 8
    rows = []
    for path in paths:
        data = mx.array([day[key] for day in path["days"] for key in KEYS], dtype=mx.int32)
        output, = _kernel(inputs=[data], grid=(threads, 1, 1), threadgroup=(128, 1, 1),
                          output_shapes=[(threads, 12)], output_dtypes=[mx.int32])
        partial = mx.sum(output.reshape((-1, 16384, 12)), axis=1).tolist()
        rows.append([blocks * BLOCK] + [sum(col) for col in zip(*partial)])
    return rows


def comparison(paths, rows):
    lines = ["One immediate trial then ordinary rules. Only actions in the lettered menu are legal.",
             "Days 3/7/14/30. Each entry is cumulative closed site half-hours/finished jobs/strain percent.",
             "Stress tests are not probabilities. Last figures are homes short, wealth gap, open jobs, "
             "your margin, and a separate signed closure adjustment from previous misses."]
    for path, row in zip(paths, rows):
        days = path["days"]
        columns = []
        for i, n in enumerate(WINDOWS):
            prefix = days[:n]
            columns.append(f'{sum(d["closed"] for d in prefix)}/{sum(d["finished"] for d in prefix)}/'
                           f'{round(100*row[2+i*3]/row[0])}')
        last = days[-1]
        values = [last["struggling"], last.get("community", {}).get("g", "?"), last["waiting"],
                  last.get("ownMargin", "?"), last.get("correction", 0)]
        lines.append(path["title"] + " " + " ".join(columns) + " | " + "/".join(map(str, values)))
    return "\n" + "\n".join(lines)
