import Foundation

/// Build the initial selection on the cast's decode task. Once attached,
/// the main actor admits one background load at a time for all displays.
final class MotionLibrary {
    private let root: URL
    private let art: DeliveryArt
    private let plan: MotionPlan
    private var needed: [MotionKey]
    private var sheets = [MotionKey: MotionAtlas]()
    private(set) var needsOriginals = false
    private var waiting = Set<MotionKey>()
    private var work: Task<MotionAtlas?, Never>?
    private var loading: MotionKey?

    init(root: URL, art: DeliveryArt, state: VillageState, panels: Set<StreetPanel>) {
        self.root = root
        self.art = art
        plan = MotionPlan(route: art.route)
        needed = plan.required(state, visible: panels)
        for key in needed where !Task.isCancelled && !needsOriginals {
            store(MotionAtlas(root: root, key: key, art: art), for: key)
        }
    }

    private func store(_ result: MotionAtlas?, for key: MotionKey) {
        if let result { sheets[key] = result }
        else { needsOriginals = true }
    }

    /// A new projection has not yet earned permission to draw. Revoke
    /// all demand first so a pending completion cannot chain another load.
    @MainActor func suspend() {
        needed.removeAll()
        waiting.removeAll()
        work?.cancel()
        sheets.removeAll()
    }

    @MainActor var idle: Bool { work == nil && needed.isEmpty && sheets.isEmpty && waiting.isEmpty }

    @MainActor func update(_ state: VillageState, panels: Set<StreetPanel>,
                           retry: @escaping @MainActor () -> Void) {
        guard !needsOriginals else { return }
        let desired = plan.required(state, visible: panels)
        if desired != needed {
            needed = desired
            waiting.formIntersection(needed)
            sheets = sheets.filter { needed.contains($0.key) }
            if let loading, !needed.contains(loading) { work?.cancel() }
        }
        schedule(retry)
    }

    @MainActor private func schedule(_ retry: @escaping @MainActor () -> Void) {
        guard !needsOriginals, work == nil, let next = needed.first(where: { sheets[$0] == nil }) else { return }
        let task = Task.detached(priority: .utility) { [root, art] in
            autoreleasepool { MotionAtlas(root: root, key: next, art: art) }
        }
        work = task
        loading = next
        Task { [weak self] in
            let result = await task.value
            guard let self else { return }
            self.work = nil
            self.loading = nil
            if !task.isCancelled && self.needed.contains(next) {
                self.store(result, for: next)
                if self.waiting.remove(next) != nil || self.needsOriginals { retry() }
            }
            self.schedule(retry)
        }
    }

    /// Until the replacement cast is ready, hold one complete pose.
    /// Sending lazy source images to the compositor here blocks dismissal.
    @MainActor func select(_ key: MotionKey, run: WalkingPath.Run) -> MotionAtlas? {
        guard !needsOriginals else { return nil }
        if let page = sheets[key], page.covers(run, art: art) { return page }
        if sheets[key] == nil && needed.contains(key) {
            waiting.insert(key)
        } else {
            needsOriginals = true
            suspend()
        }
        return nil
    }

    deinit { work?.cancel() }
}
