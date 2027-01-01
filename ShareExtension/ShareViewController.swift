import LinkPresentation
import PauseCore
import PauseStore
import PauseUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// The share button. The pause starts at once and the details fill in behind it.
/// It never opens the app's database: each item is saved as a small file the app picks up.
@objc(ShareViewController)
final class ShareViewController: UIViewController {
    private let extras = ShareExtras()
    private let reminderCenter = SystemReminderCenter()
    private let keeper = PhotoKeeper(saver: Inbox(folder: SharedFolder.inbox), photos: PhotoFiles(folder: SharedFolder.photos))
    private lazy var flow = CaptureFlow(
        draft: CaptureDraft(), policy: PolicyFile(folder: SharedFolder.url).load(),
        saver: RemindingSaver(saver: keeper, reminders: Reminders(center: reminderCenter))
    )

    override func viewDidLoad() {
        super.viewDidLoad()
        let screen = UIHostingController(rootView: ShareScreen(flow: flow, extras: extras) { [weak self] in
            self?.extensionContext?.completeRequest(returningItems: nil)
        })
        addChild(screen)
        screen.view.frame = view.bounds
        screen.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(screen.view)
        screen.didMove(toParent: self)

        Task {
            let permission = await reminderCenter.permission()
            extras.needsFirstOpen = ReminderQuestion(settings: SharedFolder.settings).isOpen(permission)
        }
        Task { await readSharedItem() }
    }

    private func readSharedItem() async {
        let items = (extensionContext?.inputItems ?? []).compactMap { $0 as? NSExtensionItem }
        var texts = items.flatMap { [$0.attributedTitle?.string, $0.attributedContentText?.string] }.compactMap(\.self)
        var links: [URL] = []
        var photo: Data?
        for provider in items.flatMap({ $0.attachments ?? [] }) {
            if let link = await provider.link() { links.append(link) }
            if let text = await provider.text() { texts.append(text) }
            if photo == nil { photo = await provider.image() }
        }
        await flow.fill(from: CaptureParser.draft(texts: texts, links: links))

        if let photo, let small = try? await keeper.take(photo), let picture = UIImage(data: small) {
            extras.photo = Image(uiImage: picture)
            await flow.addPhoto(named: PhotoFiles.name(for: flow.decision.id))
        }
        if flow.decision.title.isEmpty, let link = flow.decision.link, let title = await pageTitle(link) {
            await flow.fill(from: CaptureParser.draft(texts: [title], links: []))
        }
    }

    /// The only thing Cartnap ever loads from the internet: the name of a page someone chose to share.
    private func pageTitle(_ link: URL) async -> String? {
        let provider = LPMetadataProvider()
        provider.timeout = 5
        provider.shouldFetchSubresources = false
        return try? await provider.startFetchingMetadata(for: link).title
    }
}

@MainActor @Observable
private final class ShareExtras {
    var photo: Image?
    var needsFirstOpen = false
}

private struct ShareScreen: View {
    let flow: CaptureFlow
    let extras: ShareExtras
    let onClose: () -> Void

    var body: some View {
        CaptureFlowView(
            flow: flow, pauseSeconds: 8, photo: extras.photo,
            finishedNote: extras.needsFirstOpen ? Text("Open Cartnap once to get a reminder.") : nil, onClose: onClose
        )
    }
}

private extension NSItemProvider {
    func link() async -> URL? {
        guard canLoadObject(ofClass: URL.self) else { return nil }
        return await withCheckedContinuation { done in
            _ = loadObject(ofClass: URL.self) { link, _ in done.resume(returning: link) }
        }
    }

    func text() async -> String? {
        guard hasItemConformingToTypeIdentifier(UTType.plainText.identifier) else { return nil }
        return await withCheckedContinuation { done in
            _ = loadObject(ofClass: String.self) { text, _ in done.resume(returning: text) }
        }
    }

    func image() async -> Data? {
        guard hasItemConformingToTypeIdentifier(UTType.image.identifier) else { return nil }
        return await withCheckedContinuation { done in
            _ = loadDataRepresentation(for: .image) { data, _ in done.resume(returning: data) }
        }
    }
}
