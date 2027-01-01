import LinkPresentation
import UIKit
import UniformTypeIdentifiers

/// Shows exactly what another app hands over when its Share button is used.
@objc(ShareViewController)
final class ShareViewController: UIViewController {
    private let output = UITextView()
    private let metadataProvider = LPMetadataProvider()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        output.isEditable = false
        output.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        output.text = "Reading…"

        let copy = UIButton(configuration: .filled(), primaryAction: UIAction(title: "Copy") { [weak self] _ in
            UIPasteboard.general.string = self?.output.text
        })
        let done = UIButton(configuration: .gray(), primaryAction: UIAction(title: "Done") { [weak self] _ in
            self?.extensionContext?.completeRequest(returningItems: nil)
        })
        let buttons = UIStackView(arrangedSubviews: [copy, done])
        buttons.spacing = 12
        buttons.distribution = .fillEqually

        let stack = UIStackView(arrangedSubviews: [output, buttons])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            buttons.heightAnchor.constraint(equalToConstant: 50),
        ])

        Task { await showReport() }
    }

    private func showReport() async {
        let items = extensionContext?.inputItems.compactMap { $0 as? NSExtensionItem } ?? []
        var lines: [String] = []
        var links: [URL] = []

        for item in items {
            lines.append("TITLE: \(item.attributedTitle?.string ?? "none")")
            lines.append("TEXT: \(item.attributedContentText?.string ?? "none")")
            for (index, provider) in (item.attachments ?? []).enumerated() {
                lines.append("")
                lines.append("ATTACHMENT \(index + 1): \(provider.registeredTypeIdentifiers.joined(separator: ", "))")
                lines.append("suggested name: \(provider.suggestedName ?? "none")")
                if let url = await load(.url, from: provider) as? URL {
                    lines.append("link: \(url.absoluteString)")
                    links.append(url)
                }
                if let text = await load(.plainText, from: provider) as? String {
                    lines.append("text: \(text)")
                    links += Self.links(in: text)
                }
                if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                    lines.append("image: yes")
                }
            }
        }

        let shared = lines.joined(separator: "\n")
        guard let link = links.first else {
            output.text = shared + "\n\nNO LINK FOUND"
            return
        }
        output.text = shared + "\n\nTITLE READ FROM THE LINK: reading…"
        output.text = shared + "\n\nTITLE READ FROM THE LINK: \(await title(of: link))"
    }

    private func load(_ type: UTType, from provider: NSItemProvider) async -> Any? {
        guard provider.hasItemConformingToTypeIdentifier(type.identifier) else { return nil }
        return try? await provider.loadItem(forTypeIdentifier: type.identifier)
    }

    private func title(of link: URL) async -> String {
        do {
            let metadata = try await metadataProvider.startFetchingMetadata(for: link)
            return metadata.title ?? "none"
        } catch {
            return "failed (\(error.localizedDescription))"
        }
    }

    private static func links(in text: String) -> [URL] {
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let range = NSRange(text.startIndex..., in: text)
        return detector?.matches(in: text, range: range).compactMap(\.url) ?? []
    }
}
