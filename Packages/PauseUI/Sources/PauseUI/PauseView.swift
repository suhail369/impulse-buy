import PauseCore
import SwiftUI

/// The first screen: breathe, then skip, hold or buy.
/// "Skip it" works at once. The other two arrive when the pause ends.
public struct PauseView: View {
    private let flow: CaptureFlow
    private let pauseSeconds: Double
    @State private var pauseIsOver = false
    @Environment(\.dynamicTypeSize) private var textSize

    public init(flow: CaptureFlow, pauseSeconds: Double) {
        self.flow = flow
        self.pauseSeconds = pauseSeconds
    }

    public var body: some View {
        FillingScreen(background: Theme.field) {
            VStack(spacing: 0) {
                if let item { itemChip(item).keepsFullHeight() }
                BreathingGoat()
                    .frame(maxWidth: textSize.isAccessibilitySize ? 180 : 320)
                    .padding(.vertical, 16)
                Group {
                    Text("Breathe. The sale can wait.", bundle: .module)
                        .cartnapText(.display)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text("“Only 2 left!” Sure. Forever.", bundle: .module)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .padding(.top, 12)
                }
                .keepsFullHeight()
                Spacer(minLength: 24)
                VStack(spacing: 12) {
                    if flow.saveFailed { SaveFailedNote() }
                    if !textSize.isAccessibilitySize { skipButton }
                    laterButtons
                }
                .keepsFullHeight()
            }
            .foregroundStyle(Theme.ink)
        } pinned: {
            // At the largest sizes the way out must not be below the fold.
            if textSize.isAccessibilitySize { skipButton.padding(.vertical, 8) }
        }
        .task {
            try? await Task.sleep(for: .seconds(pauseSeconds))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.4)) { pauseIsOver = true }
            AccessibilityNotification.Announcement(String(localized: "You can hold it now", bundle: .module)).post()
        }
    }

    private var item: String? {
        let title = flow.decision.title.isEmpty ? nil : flow.decision.title
        let parts = [title, flow.decision.price?.formatted].compactMap(\.self)
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    private func itemChip(_ item: String) -> some View {
        Text(verbatim: item)
            .font(.subheadline.weight(.medium))
            .lineLimit(textSize.isAccessibilitySize ? 4 : 2)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20))
    }

    private var skipButton: some View {
        PrimaryButton(Text("Skip it", bundle: .module)) { Task { await flow.skip() } }
    }

    /// Their space is kept from the start, so nothing moves under a finger.
    private var laterButtons: some View {
        VStack(spacing: 12) {
            SecondaryButton(Text("Hold it", bundle: .module)) { Task { await flow.hold() } }
            PlainButton(Text("Buy it anyway", bundle: .module)) { Task { await flow.buyAnyway() } }
        }
        .opacity(pauseIsOver ? 1 : 0)
        .disabled(!pauseIsOver)
        .accessibilityHidden(!pauseIsOver)
    }
}
