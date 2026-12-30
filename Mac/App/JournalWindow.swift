import SwiftUI

/// This accessory has a normal key window so the search field and keyboard
/// navigation work without adding a Dock icon or changing the desktop host.
@MainActor
final class JournalWindow: NSObject, NSWindowDelegate {
    struct Snapshot {
        let state: VillageState
        let archive: VillageStore.Archive?
        let aiEnabled: Bool
    }

    private var window: NSWindow?
    private var read: Task<Void, Never>?

    func show(_ snapshot: @escaping @MainActor () -> Snapshot?) {
        if window == nil {
            let size = NSRect(x: 0, y: 0, width: 976, height: 708)
            let sheet = NSWindow(contentRect: size, styleMask: [.titled, .closable, .miniaturizable, .resizable],
                                 backing: .buffered, defer: false)
            sheet.title = "Stillwick  ·  Village Journal"
            sheet.contentMinSize = NSSize(width: 820, height: 560)
            sheet.isReleasedWhenClosed = false
            sheet.delegate = self
            sheet.center()
            window = sheet
        }
        update(snapshot)
        NSApplication.shared.activate()
        window?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        read?.cancel()
        read = nil
        window = nil
    }

    private func update(_ snapshot: @escaping @MainActor () -> Snapshot?) {
        read?.cancel()
        guard let sample = snapshot() else {
            let label = NSTextField(labelWithString: "The saved village is unavailable. Check the Stillwick menu.")
            label.alignment = .center
            window?.contentView = label
            return
        }
        let job = Task.detached(priority: .userInitiated) {
            let book = JournalBook(sample.state, archive: sample.archive)
            let picture = JournalArt.panorama(sample.state.season, bundle: .main)
            return (book, picture)
        }
        read = Task { [weak self] in
            let (book, picture) = await withTaskCancellationHandler {
                await job.value
            } onCancel: { job.cancel() }
            guard !Task.isCancelled, let self, let window else { return }
            let page = JournalView(book: book, panorama: picture, aiEnabled: sample.aiEnabled,
                                   refresh: { [weak self] in self?.update(snapshot) })
            if let host = window.contentView as? NSHostingView<JournalView> {
                host.rootView = page
            } else {
                let host = NSHostingView(rootView: page)
                host.sizingOptions = []
                window.contentView = host
            }
        }
    }
}
