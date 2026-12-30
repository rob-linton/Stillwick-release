import Foundation

/// Kernel accounting for this test process only. It omits WindowServer and
/// separate decoder services. Sampling is driven by the existing test steps.
struct LiveResources: CustomStringConvertible {
    let rss: Double
    let footprint: Double
    let peakFootprint: Double
    let interrupts: UInt64
    let idleWakeups: UInt64

    init() {
        var info = rusage_info_v4()
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) {
                proc_pid_rusage(getpid(), RUSAGE_INFO_V4, $0)
            }
        }
        precondition(result == 0, "Cannot read process resource usage")
        rss = Double(info.ri_resident_size) / 1_048_576
        footprint = Double(info.ri_phys_footprint) / 1_048_576
        peakFootprint = Double(info.ri_lifetime_max_phys_footprint) / 1_048_576
        interrupts = info.ri_interrupt_wkups
        idleWakeups = info.ri_pkg_idle_wkups
    }

    var description: String {
        String(format: "RSS %.1f MiB, physical footprint %.1f MiB, lifetime peak %.1f MiB",
               rss, footprint, peakFootprint)
    }
}
