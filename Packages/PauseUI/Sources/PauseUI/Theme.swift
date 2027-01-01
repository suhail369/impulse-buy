import CoreText
import SwiftUI
import UIKit

/// Colours from the approved "Goat's world" look.
/// Muted text never sits on `field`: the contrast there is too low.
public enum Theme {
    public static let page = Color(light: 0xF0F6EE, dark: 0x0F1712)
    public static let surface = Color(light: 0xFFFFFF, dark: 0x1A261F)
    public static let field = Color(light: 0xA9D8B0, dark: 0x1F3A2A)
    public static let fieldSoft = Color(light: 0xD7ECD8, dark: 0x1B2C22)
    public static let ink = Color(light: 0x17251D, dark: 0xF0F6EE)
    public static let inkMuted = Color(light: 0x4F6056, dark: 0xA8BAAD)
    public static let onInk = Color(light: 0xFFFFFF, dark: 0x17251D)
    public static let outline = Color(light: 0xCFDDD0, dark: 0x33443A)

    public static let cardCorner: CGFloat = 24
    public static let fieldCorner: CGFloat = 16
    public static let buttonCorner: CGFloat = 32
}

extension Color {
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { UIColor(rgb: $0.userInterfaceStyle == .dark ? dark : light) })
    }
}

private extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat(rgb >> 16 & 0xFF) / 255, green: CGFloat(rgb >> 8 & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255, alpha: 1
        )
    }
}

/// The styles set in Baloo 2. All other text uses the iPhone's own font.
public enum CartnapTextStyle: CaseIterable, Sendable {
    case display, title, heading, button

    public var size: CGFloat {
        switch self {
        case .display: 40
        case .title: 30
        case .heading: 22
        case .button: 20
        }
    }

    public var fontName: String {
        Self.registerFont
        return switch self {
        case .display, .title: "Baloo2-ExtraBold"
        case .heading, .button: "Baloo2-Bold"
        }
    }

    fileprivate var scalesWith: Font.TextStyle {
        switch self {
        case .display: .largeTitle
        case .title: .title
        case .heading: .title3
        case .button: .headline
        }
    }

    private static let registerFont: Void = {
        guard let file = Bundle.module.url(forResource: "Baloo2", withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(file as CFURL, .process, nil)
    }()
}

public extension Font {
    static func cartnap(_ style: CartnapTextStyle) -> Font {
        .custom(style.fontName, size: style.size, relativeTo: style.scalesWith)
    }
}

public extension View {
    /// Baloo 2 leaves very tall gaps between lines, so headings set their own line height.
    func cartnapText(_ style: CartnapTextStyle) -> some View {
        font(.cartnap(style)).lineHeight(.multiple(factor: 1.1))
    }
}
