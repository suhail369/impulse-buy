import Foundation

public enum HoldTier: String, Codable, Sendable {
    case small, medium, large, huge

    public var hours: Int {
        switch self {
        case .small: 0
        case .medium: 24
        case .large: 72
        case .huge: 168
        }
    }
}

/// Decides how long something waits, from its price and the time of day.
public struct HoldPolicy: Codable, Equatable, Sendable {
    public var mediumFrom: Money
    public var largeFrom: Money
    public var hugeAbove: Money

    public static let standard = HoldPolicy(
        mediumFrom: .rupees(500), largeFrom: .rupees(3_000), hugeAbove: .rupees(15_000)
    )

    private static let nightStartHour = 23
    private static let nightEndHour = 6
    private static let morningHour = 9

    public init(mediumFrom: Money, largeFrom: Money, hugeAbove: Money) {
        self.mediumFrom = mediumFrom
        self.largeFrom = largeFrom
        self.hugeAbove = hugeAbove
    }

    public var isValid: Bool {
        0 < mediumFrom.minorUnits
            && mediumFrom.minorUnits < largeFrom.minorUnits
            && largeFrom.minorUnits < hugeAbove.minorUnits
    }

    /// An unknown price waits a day, so nobody has to type one mid-urge.
    public func tier(for price: Money?) -> HoldTier {
        guard let amount = price?.minorUnits else { return .medium }
        if amount < mediumFrom.minorUnits { return .small }
        if amount < largeFrom.minorUnits { return .medium }
        return amount <= hugeAbove.minorUnits ? .large : .huge
    }

    /// Returns `start` itself when there is no wait. A wait never ends at night.
    public func holdEnd(for price: Money?, from start: Date, calendar: Calendar) -> Date {
        let end = start.addingTimeInterval(TimeInterval(tier(for: price).hours) * 3_600)
        let hour = calendar.component(.hour, from: end)
        guard hour >= Self.nightStartHour || hour < Self.nightEndHour else { return end }
        return calendar.nextDate(
            after: end, matching: DateComponents(hour: Self.morningHour, minute: 0, second: 0), matchingPolicy: .nextTime
        ) ?? end
    }
}
