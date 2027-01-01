import SwiftUI

public struct PrimaryButton: View {
    private let title: Text
    private let symbol: String?
    private let action: () -> Void

    public init(_ title: Text, symbol: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.symbol = symbol
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let symbol { Image(systemName: symbol).accessibilityHidden(true) }
                title
            }
        }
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

public extension View {
    /// Keeps text from being cut short. A stack that fills the screen shares its height between its parts,
    /// and squeezes text even when there is room to spare. Use it on every part except spacers and the goat.
    func keepsFullHeight() -> some View {
        fixedSize(horizontal: false, vertical: true)
    }
}

/// Fills the screen when there is room and scrolls when there is not, such as at the largest text size.
/// `pinned` always stays visible at the bottom. Without it, the page scrolls under the tab bar.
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
        if Pinned.self == EmptyView.self {
            page
        } else {
            page.safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 0) { pinned }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity)
                    .background(background)
            }
        }
    }

    private var page: some View {
        GeometryReader { screen in
            ScrollView {
                content
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, minHeight: screen.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(background.ignoresSafeArea())
    }
}
