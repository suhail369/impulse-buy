import Foundation

/// Reads rupee prices. Returns nil rather than guess.
public enum PriceParser {
    private static let highestPaise = 100_000_000 * 100
    private static var markedPrice: Regex<(Substring, Substring)> {
        /(?i)(?:₹|\brs\.?|\binr)\s*(\d[\d,]*(?:\.\d{1,2})?)/
    }

    /// Reads a price someone typed into a field.
    public static func typed(_ text: String) -> Money? {
        let digits = withPlainDigits(text).trimmingCharacters(in: .whitespacesAndNewlines)
        guard let match = digits.wholeMatch(of: /(?i)(?:₹|rs\.?|inr)?\s*(\d[\d,\s]*(?:\.\d{0,2})?)\s*(?:\/-)?/) else {
            return nil
        }
        return money(from: match.1)
    }

    /// Finds a full price inside shared text. Monthly instalments are ignored.
    public static func found(in text: String) -> Money? {
        let digits = withPlainDigits(text)
        for match in digits.matches(of: markedPrice) {
            let rest = digits[match.range.upperBound...]
            let isMonthly = rest.prefixMatch(of: /(?i)\s*(?:\/-)?\s*(?:\/\s*mo|per\s+month|a\s+month)/) != nil
            if !isMonthly, let price = money(from: match.1) { return price }
        }
        return nil
    }

    /// The same text with every marked price taken out.
    static func removingPrices(from text: String) -> String {
        let digits = withPlainDigits(text)
        var characters = Array(text)
        for match in digits.matches(of: markedPrice).reversed() {
            let start = digits.distance(from: digits.startIndex, to: match.range.lowerBound)
            let length = digits.distance(from: match.range.lowerBound, to: match.range.upperBound)
            characters.replaceSubrange(start..<(start + length), with: " ")
        }
        return String(characters)
    }

    private static func money(from number: Substring) -> Money? {
        let parts = number.filter { $0.isNumber || $0 == "." }.split(separator: ".", omittingEmptySubsequences: false)
        guard let whole = Int(parts[0]), whole <= highestPaise / 100 else { return nil }
        let fraction = parts.count > 1 ? parts[1].padding(toLength: 2, withPad: "0", startingAt: 0) : "00"
        guard let paise = Int(fraction) else { return nil }
        let total = whole * 100 + paise
        guard total > 0, total <= highestPaise else { return nil }
        return Money(minorUnits: total, currencyCode: "INR")
    }

    /// Turns digits from other scripts, such as ४, into 0 to 9.
    private static func withPlainDigits(_ text: String) -> String {
        String(text.map { character in
            guard let value = character.wholeNumberValue, (0...9).contains(value) else { return character }
            return Character(String(value))
        })
    }
}
