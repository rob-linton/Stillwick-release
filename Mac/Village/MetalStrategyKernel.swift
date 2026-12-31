/// The first action differs. Both paths use the same optimal continuation
/// in each later season, given their own resulting progress and reserve.
enum MetalStrategyKernel {
    static let source = """
    #include <metal_stdlib>
    using namespace metal;
    struct Input { float4 factors; float4 terms; };
    constant float risk[4] = {0.18f, 0.12f, 0.06f, 0.40f};

    // Counter-based PCG permutation, 16 slots per matched pair.
    float draw(thread uint &counter) {
        const uint state = counter++ * 747796405u + 2891336453u;
        const uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
        return float(((word >> 22u) ^ word) >> 8u) / 16777216.0f;
    }

    // Each branch receives a copy of the same random counter. Completing
    // a goal frees later seasons for restocking. Both branches therefore
    // observe the same length of time for household exposure.
    int2 runPath(Input row, uint season, uint counter, float chance, uint policy, bool act) {
        uint step = uint(row.terms.z + draw(counter));
        bool safe = draw(counter) < row.factors.z;
        const bool spent = draw(counter) < row.terms.x;
        if (act && step < 4 && spent) safe = false;
        bool exposed = false;
        for (uint t = 0; t < 4; ++t) {
            const float loss = risk[(season + t) % 4];
            bool pursue = false;
            if (step < 4) {
                pursue = (t == 0) ? act : (policy & (1u << (8 * t + 2 * step + uint(safe)))) != 0;
            }
            const float success = chance * (safe ? 1 : 1 - loss);
            const float buffer = pursue ? ((safe || row.terms.w > 0) ? 1 - loss : 0) : (safe ? 1 : 1 - loss);
            const float progress = draw(counter);
            if (pursue && progress < success) step++;
            safe = draw(counter) < buffer;
            exposed = exposed || !safe;
        }
        return int2(int(step == 4), int(exposed));
    }

    kernel void compareOffers(constant Input *rows [[buffer(0)]], constant uint2 &context [[buffer(1)]],
                              device atomic_int *totals [[buffer(2)]], uint id [[thread_position_in_grid]],
                              uint lane [[thread_index_in_simdgroup]]) {
        const uint pairs = \(MetalStrategy.pairs)u;
        const uint index = id / pairs;
        const Input row = rows[index];
        uint counter = (context.x + id % pairs) * 16u;
        const float cooperation = row.factors.x + row.factors.y * (2 * draw(counter) - 1);
        const float chance = 0.20f + 0.75f * cooperation;
        const float priority = row.factors.w;
        const float caution = row.terms.y;
        const bool provision = row.terms.w > 0;
        float future[10], next[8];
        uint policy = 0;
        for (uint i = 0; i < 10; i++) {
            future[i] = priority * (i >= 8 ? 1.0f : float(i / 2) / 8);
        }
        // Backward induction over four unfinished milestones and two
        // possible reserve states. Completion is absorbing.
        for (int t = 3; t >= 1; --t) {
            const float loss = risk[(context.y + t) % 4];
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

        const int2 now = runPath(row, context.y, counter, chance, policy, true);
        const int2 wait = runPath(row, context.y, counter, chance, policy, false);
        const int completed = simd_sum(now.x - wait.x);
        const int exposed = simd_sum(now.y - wait.y);
        if (lane == 0) {
            atomic_fetch_add_explicit(&totals[2 * index], completed, memory_order_relaxed);
            atomic_fetch_add_explicit(&totals[2 * index + 1], exposed, memory_order_relaxed);
        }
    }
    """
}
