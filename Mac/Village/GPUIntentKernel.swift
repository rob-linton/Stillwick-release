/// One thread solves one uncertain model, then follows the resulting
/// four-season policy through a sampled sequence of setbacks and progress.
enum GPUIntentKernel {
    static let source = """
    #include <metal_stdlib>
    using namespace metal;
    struct Input { float4 factors; uint4 flags; };
    constant float risk[4] = {0.18f, 0.12f, 0.06f, 0.40f};

    // Counter-based PCG permutation. A new batch uses a disjoint range of
    // path numbers within the same village half hour.
    float draw(thread uint &counter) {
        const uint state = counter++ * 747796405u + 2891336453u;
        const uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
        return float(((word >> 22u) ^ word) >> 8u) / 16777216.0f;
    }

    kernel void intentions(constant Input *rows [[buffer(0)]], constant uint &seed [[buffer(1)]],
                           device atomic_uint &total [[buffer(2)]], uint id [[thread_position_in_grid]],
                           uint lane [[thread_index_in_simdgroup]]) {
        const uint paths = \(GPUIntentions.paths)u;
        const Input row = rows[id / paths];
        uint counter = (seed + id % paths + (row.flags.w >> 1u) * 0x9e3779b9u) * 16u;
        const float cooperation = row.factors.x + row.factors.y * (2 * draw(counter) - 1);
        const float chance = 0.20f + 0.75f * cooperation;
        const float priority = row.factors.w;
        const float caution = float(row.flags.z) / 100;
        const bool provision = (row.flags.w & 1u) != 0u;
        float future[10], next[8];
        uint policy = 0;
        for (uint i = 0; i < 10; i++) {
            future[i] = priority * (i >= 8 ? 1.0f : float(i / 2) / 8);
        }
        // Backward induction over four unfinished milestones and two
        // possible reserve states. Completion is absorbing.
        for (int t = 3; t >= 0; --t) {
            const float loss = risk[(row.flags.x + t) % 4];
            for (uint i = 0; i < 8; i++) {
                const uint j = i & ~1u;
                const bool safe = (i & 1u) != 0u;
                const float exposure = safe ? 0 : loss;
                const float success = chance * (1 - exposure);
                const float buffer = (safe || provision) ? 1 - loss : 0;
                const float stalled = mix(future[j], future[j+1], buffer);
                const float advanced = mix(future[j+2], future[j+3], buffer);
                const float cost = exposure * caution * (provision ? 0.10f : 0.55f);
                const float pursue = 0.90f * mix(stalled, advanced, success) - cost;
                const float deferWork = 0.90f * mix(future[j], future[j+1], 1 - exposure);
                if (pursue >= deferWork) policy |= 1u << (uint(t) * 8 + i);
                next[i] = max(pursue, deferWork);
            }
            for (uint i = 0; i < 8; i++) future[i] = next[i];
        }

        uint step = row.flags.y;
        bool safe = draw(counter) < row.factors.z;
        for (uint t = 0; t < 4 && step < 4; ++t) {
            const float loss = risk[(row.flags.x + t) % 4];
            const bool pursue = (policy & (1u << (8 * t + 2 * step + uint(safe)))) != 0;
            const float success = chance * (safe ? 1 : 1 - loss);
            const float buffer = pursue ? ((safe || provision) ? 1 - loss : 0) : (safe ? 1 : 1 - loss);
            const float progress = draw(counter);
            if (pursue && progress < success) step++;
            safe = draw(counter) < buffer;
        }
        const uint completed = simd_sum(uint(step == 4));
        if (lane == 0) atomic_fetch_add_explicit(&total, completed, memory_order_relaxed);
    }
    """
}
