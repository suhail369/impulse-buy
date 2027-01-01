import Foundation

/// An amount in hundredths of the main unit, so ₹4,999.50 is 499,950.
public struct Money: Hashable, Codable, Sendable {
    public var minorUnits: Int
    public var currencyCode: String

    public init(minorUnits: Int, currencyCode: String) {
        self.minorUnits = minorUnits
        self.currencyCode = currencyCode
    }

    public static func rupees(_ whole: Int) -> Money {
        Money(minorUnits: whole * 100, currencyCode: "INR")
    }

    public var formatted: String {
        let locale = currencyCode == "INR" ? Locale(identifier: "en_IN") : .autoupdatingCurrent
        let fractionDigits = minorUnits.isMultiple(of: 100) ? 0 : 2
        return (Decimal(minorUnits) / 100).formatted(
            .currency(code: currencyCode).locale(locale).precision(.fractionLength(fractionDigits))
        )
    }
}
