import CoreText
import PauseUI
import Testing
import UIKit

@MainActor struct ThemeTests {
    @Test(arguments: CartnapTextStyle.allCases)
    func fontsLoadWithRupee(style: CartnapTextStyle) throws {
        let font = try #require(UIFont(name: style.fontName, size: style.size))
        var characters = Array("₹".utf16)
        var glyphs = [CGGlyph](repeating: 0, count: characters.count)
        #expect(CTFontGetGlyphsForCharacters(font, &characters, &glyphs, characters.count))
    }

    @Test(arguments: GoatMood.allCases)
    func everyMoodHasArt(mood: GoatMood) {
        #expect(mood.image != nil)
    }
}
