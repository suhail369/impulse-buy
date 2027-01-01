import Foundation

/// Reads rupee prices. Returns nil rather than guess.
public enum PriceParser {
    private static let highestPaise = 100_000_000 * 100

    /// A marked number, then anything that makes it unclear: "₹1.5 lakh", or "₹24 990", which could be one number or two.
    private static var markedPrice: Regex<(Substring, Substring, Substring?)> {
        /(?i)(?:₹|\brs\.?|\binr)\s*(\d+(?:,\d+)*(?:\.\d+)?)(\h*(?:lakhs?|lacs?|l|k|crores?|cr)\b|(?:\h\d{2})*\h\d{3}\b)?/
    }

    /// Reads a price someone typed into a field.
    public static func typed(_ text: String) -> Money? {
        let digits = withPlainDigits(text).trimmingCharacters(in: .whitespacesAndNewlines)
        guard let match = digits.wholeMatch(of: /(?i)(?:₹|rs\.?|inr)?\s*(\d+(?:[,\s]\d+)*(?:\.\d{0,2})?)\s*(?:\/-)?/) else {
            return nil
        }
        return money(from: match.1)
    }

    /// Finds the full price inside shared text. Instalments, savings and delivery limits are left out.
    /// Two different prices, or one that is unclear, count as no price.
    public static func found(in text: String) -> Money? {
        let digits = withPlainDigits(text)
        var prices: [Money] = []
        var start = digits.startIndex
        for match in digits.matches(of: markedPrice) {
            let before = digits[start..<match.range.lowerBound]
            let after = digits[match.range.upperBound...]
            start = match.range.upperBound
            if isNotThePrice(before: before, after: after) { continue }
            guard match.2 == nil, let price = money(from: match.1) else { return nil }
            if !prices.contains(price) { prices.append(price) }
        }
        return prices.count == 1 ? prices[0] : nil
    }

    private static func isNotThePrice(before: Substring, after: Substring) -> Bool {
        let sentence = before.split(omittingEmptySubsequences: false) { ".!?;|\n".contains($0) }.last ?? ""
        return sentence.contains(/(?i)\bemi\b/)
            || sentence.contains(/(?i)\b(?:above|over|off|save|extra|flat|up\s?to|(?:savings?|discount|cashback)(?:\s+of)?)\s*$/)
            || after.prefixMatch(of: /(?i)\s*(?:\/-)?\s*\*?\s*(?:\/\s*m(?:o|onth)?\b|(?:per|a)\s+month|monthly|p\.?\s?m\b|[x×]\s*\d|off\b|cashback|discount)/) != nil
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
        let parts = number.split(separator: ".", omittingEmptySubsequences: false)
        let groups = parts[0].split(omittingEmptySubsequences: false) { !$0.isNumber }
        guard isGroupedProperly(groups.map(\.count)), let whole = Int(groups.joined()), whole <= highestPaise / 100 else { return nil }
        let fraction = parts.count > 1 ? String(parts[1]) : ""
        guard fraction.count <= 2, let paise = Int(fraction.padding(toLength: 2, withPad: "0", startingAt: 0)) else { return nil }
        let total = whole * 100 + paise
        guard total > 0, total <= highestPaise else { return nil }
        return Money(minorUnits: total, currencyCode: "INR")
    }

    /// 1,50,000 or 150,000 or 150000. Not 4999,50, which is 4,999.50 in some countries.
    private static func isGroupedProperly(_ sizes: [Int]) -> Bool {
        guard sizes.count > 1 else { return true }
        let middle = sizes.dropFirst().dropLast()
        guard sizes.last == 3 else { return false }
        return (sizes[0] <= 2 && middle.allSatisfy { $0 == 2 }) || (sizes[0] <= 3 && middle.allSatisfy { $0 == 3 })
    }

    /// Turns digits from other scripts, such as ४, into 0 to 9.
    private static func withPlainDigits(_ text: String) -> String {
        String(text.map { character in
            guard let value = character.wholeNumberValue, (0...9).contains(value) else { return character }
            return Character(String(value))
        })
    }
}
