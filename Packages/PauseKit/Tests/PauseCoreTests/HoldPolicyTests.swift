import Foundation
import PauseCore
import Testing

struct HoldPolicyTests {
    @Test(arguments: [
        (49_999, HoldTier.small), (50_000, .medium), (299_999, .medium), (300_000, .large),
        (1_500_000, .large), (1_500_001, .huge),
    ])
    func picksTier(paise: Int, tier: HoldTier) {
        #expect(HoldPolicy.standard.tier(for: Money(minorUnits: paise, currencyCode: "INR")) == tier)
    }

    @Test func unknownPriceWaitsADay() {
        #expect(HoldPolicy.standard.tier(for: nil) == .medium)
    }

    @Test(arguments: [
        (299, "2027-01-04 14:00", "2027-01-04 14:00"), // small: no wait
        (1_899, "2027-01-04 14:00", "2027-01-05 14:00"),
        (4_999, "2027-01-04 14:00", "2027-01-07 14:00"),
        (20_000, "2027-01-04 14:00", "2027-01-11 14:00"),
        (299, "2027-01-04 22:59", "2027-01-04 22:59"),
        (299, "2027-01-04 23:30", "2027-01-05 09:00"), // late night
        (299, "2027-01-05 02:00", "2027-01-05 09:00"),
        (299, "2027-01-05 06:00", "2027-01-05 06:00"),
        (1_899, "2027-01-04 23:30", "2027-01-06 09:00"), // never ends at night
    ])
    func endsAt(rupees: Int, start: String, end: String) {
        #expect(HoldPolicy.standard.holdEnd(for: .rupees(rupees), from: at(start), calendar: india) == at(end))
    }

    @Test func waitIsRealHoursAcrossClockChange() { // New York clocks jump forward on 14 March 2027
        let end = HoldPolicy.standard.holdEnd(for: .rupees(1_899), from: at("2027-03-13 12:00", newYork), calendar: newYork)
        #expect(end == at("2027-03-14 13:00", newYork))
    }

    @Test(arguments: [(500, 3_000, 15_000, true), (3_000, 3_000, 15_000, false), (500, 15_000, 15_000, false), (0, 3_000, 15_000, false)])
    func amountsMustRise(medium: Int, large: Int, huge: Int, valid: Bool) {
        let policy = HoldPolicy(mediumFrom: .rupees(medium), largeFrom: .rupees(large), hugeAbove: .rupees(huge))
        #expect(policy.isValid == valid)
    }
}
