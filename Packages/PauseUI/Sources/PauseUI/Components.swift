import SwiftUI

public struct PrimaryButton: View {
    private let title: Text
    private let action: () -> Void

    public init(_ title: Text, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) { title }
            .buttonStyle(FilledButtonStyle(background: Theme.ink, foreground: Theme.onInk))
    }
}

public struct SecondaryButton: View {
    private let title: Text
    private let action: () -> Void

    public init(_ title: Text, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) { title }
            .buttonStyle(FilledButtonStyle(background: Theme.surface, foreground: Theme.ink))
    }
}

public struct PlainButton: View {
    private let title: Text
    private let action: () -> Void

    public init(_ title: Text, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            title
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct FilledButtonStyle: ButtonStyle {
    let background: Color
    let foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.cartnap(.button))
            .multilineTextAlignment(.center)
            .foregroundStyle(foreground)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(background, in: RoundedRectangle(cornerRadius: Theme.buttonCorner))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Fills the screen when there is room and scrolls when there is not, such as at the largest text size.
/// `pinned` always stays visible at the bottom.
public extension View {
    /// Keeps text from being cut short. A stack that fills the screen shares its height between its parts,
    /// and squeezes text even when there is room to spare. Use it on every part except spacers and the goat.
    func keepsFullHeight() -> some View {
        fixedSize(horizontal: false, vertical: true)
    }
}

public struct FillingScreen<Content: View, Pinned: View>: View {
    private let background: Color
    private let content: Content
    private let pinned: Pinned

    public init(
        background: Color, @ViewBuilder content: () -> Content, @ViewBuilder pinned: () -> Pinned = { EmptyView() }
    ) {
        self.background = background
        self.content = content()
        self.pinned = pinned()
    }

    public var body: some View {
        GeometryReader { screen in
            ScrollView {
                content
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, minHeight: screen.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // The stack gives an empty bar no size. Without it, the background covers the whole screen.
            VStack(spacing: 0) { pinned }
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity)
                .background(background)
        }
        .background(background.ignoresSafeArea())
    }
}
