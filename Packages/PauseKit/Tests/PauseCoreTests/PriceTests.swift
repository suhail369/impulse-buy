import PauseCore
import Testing

struct PriceTests {
    @Test(arguments: [
        ("4999", 499_900), ("₹1,50,000", 15_000_000), ("4999.50", 499_950), ("4999.5", 499_950),
        ("Rs. 2,799", 279_900), (" ₹ 1 299 ", 129_900), ("₹४,९९९", 499_900), ("2799/-", 279_900),
    ])
    func readsTypedPrice(text: String, paise: Int) {
        #expect(PriceParser.typed(text)?.minorUnits == paise)
    }

    @Test(arguments: ["", "abc", "0", "-5", "12.345", "1.2.3", "99999999999999999999", "100000001"])
    func rejectsBadPrice(text: String) {
        #expect(PriceParser.typed(text) == nil)
    }

    @Test(arguments: [
        ("Sony WH-1000XM5 at ₹24,990 only!", 2_499_000),
        ("EMI from ₹1,166/month. Price ₹24,990", 2_499_000),
        ("No cost EMI ₹2,000 per month, buy at Rs 11,999", 1_199_900),
        ("Price: ₹499.", 49_900),
    ])
    func findsFullPriceInSharedText(text: String, paise: Int) {
        #expect(PriceParser.found(in: text)?.minorUnits == paise)
    }

    @Test(arguments: ["Buy 2 get 1 free", "Sony WH-1000XM5", "₹1,166/month", "10 pairs 499"])
    func findsNoPrice(text: String) {
        #expect(PriceParser.found(in: text) == nil)
    }

    @Test func usesIndianGrouping() {
        #expect(Money.rupees(150_000).formatted == "₹1,50,000")
        #expect(Money(minorUnits: 499_950, currencyCode: "INR").formatted == "₹4,999.50")
    }
}
