import Foundation

/// Build the initial selection on the cast's decode task. Once attached,
/// the main actor admits one background load at a time for all displays.
final class MotionLibrary {
    private enum Request: Hashable {
        case apprentice(MotionKey)
        case smith(SmithPage)
        case calico(CalicoPage)
    }

    private enum Page {
        case apprentice(MotionAtlas)
        case gesture(MotionAtlas.Sheet)
    }

    private struct Source {
        let root: URL
        let art: DeliveryArt
        let smith: GesturePages<SmithPage>?
        let calico: GesturePages<CalicoPage>?
        let plan: MotionPlan

        func required(_ state: VillageState, panels: Set<StreetPanel>) -> [Request] {
            var result = plan.required(state, visible: panels).map(Request.apprentice)
            if smith != nil {
                result += SmithPage.required(state, visible: panels).map(Request.smith)
            }
            if calico != nil {
                result += CalicoPage.required(state, visible: panels).map(Request.calico)
            }
            return result
        }

        func load(_ request: Request) -> Page? {
            switch request {
            case .apprentice(let key):
                return MotionAtlas(root: root, key: key, art: art).map(Page.apprentice)
            case .smith(let page):
                return smith?.load(page).map(Page.gesture)
            case .calico(let page):
                return calico?.load(page).map(Page.gesture)
            }
        }
    }
    private let source: Source
    var packsSmith: Bool { source.smith != nil }
    var packsCalico: Bool { source.calico != nil }
    private var needed: [Request]
    private var sheets = [Request: Page]()
    private(set) var needsOriginals = false
    private var waiting = Set<Request>()
    private var work: Task<Page?, Never>?
    private var loading: Request?

    init(root: URL, art: DeliveryArt, state: VillageState, panels: Set<StreetPanel>,
         smith: GesturePages<SmithPage>? = nil, calico: GesturePages<CalicoPage>? = nil) {
        source = Source(root: root, art: art, smith: smith, calico: calico, plan: MotionPlan(route: art.route))
        needed = source.required(state, panels: panels)
        for key in needed where !Task.isCancelled && !needsOriginals {
            store(source.load(key), for: key)
        }
    }

    private func store(_ result: Page?, for key: Request) {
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
        let desired = source.required(state, panels: panels)
        if desired != needed {
            needed = desired
            waiting.formIntersection(needed)
            sheets = sheets.filter { needed.contains($0.key) }
            if let loading, !needed.contains(loading) { work?.cancel() }
        }
        schedule(retry)
    }

    @MainActor private func schedule(_ retry: @escaping @MainActor () -> Void) {
        // A late arrival may need drawings for both walkers at once.
        // Serve the layers already on screen before any further lookahead.
        guard !needsOriginals, work == nil,
              let next = needed.first(where: waiting.contains) ?? needed.first(where: { sheets[$0] == nil })
        else { return }
        let task = Task.detached(priority: .utility) { [source] in
            autoreleasepool { source.load(next) }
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
        guard case let .apprentice(page) = select(.apprentice(key)) else { return nil }
        guard page.covers(run, art: source.art) else {
            needsOriginals = true
            suspend()
            return nil
        }
        return page
    }

    @MainActor func smith(_ key: SmithPage) -> MotionAtlas.Sheet? {
        guard case let .gesture(page) = select(.smith(key)) else { return nil }
        return page
    }

    @MainActor func calico(_ key: CalicoPage) -> MotionAtlas.Sheet? {
        guard case let .gesture(page) = select(.calico(key)) else { return nil }
        return page
    }

    @MainActor private func select(_ key: Request) -> Page? {
        guard !needsOriginals else { return nil }
        if let page = sheets[key] { return page }
        if needed.contains(key) {
            waiting.insert(key)
        } else {
            needsOriginals = true
            suspend()
        }
        return nil
    }

    deinit { work?.cancel() }
}
