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

    @Test(arguments: ["", "abc", "0", "-5", "12.345", "1.2.3", "99999999999999999999", "100000001", "4999,50", "1,2", "12,34,56"])
    func rejectsBadPrice(text: String) {
        #expect(PriceParser.typed(text) == nil)
    }

    @Test(arguments: [
        ("Sony WH-1000XM5 at ₹24,990 only!", 2_499_000),
        ("EMI from ₹1,166/month. Price ₹24,990", 2_499_000),
        ("No cost EMI ₹2,000 per month, buy at Rs 11,999", 1_199_900),
        ("Price: ₹499.", 49_900),
        ("EMI from ₹416 p.m. Price ₹79,900", 7_990_000),
        ("EMI starting at ₹2,083. Price ₹24,990", 2_499_000),
        ("₹2,083 x 12 months or ₹24,990 today", 2_499_000),
        ("₹2,083*/month, full price ₹24,990", 2_499_000),
        ("₹416 monthly. ₹4,990 in all", 499_000),
        ("Save ₹500 on shoes, now ₹2,799", 279_900),
        ("₹500 off! Now ₹2,799", 279_900),
        ("Free delivery above ₹499. Running shoes ₹2,799", 279_900),
        ("Shoes ₹2,799. Yes, ₹2,799!", 279_900),
        ("Milk ₹60 500ml", 6_000),
    ])
    func findsFullPriceInSharedText(text: String, paise: Int) {
        #expect(PriceParser.found(in: text)?.minorUnits == paise)
    }

    @Test(arguments: ["Buy 2 get 1 free", "Sony WH-1000XM5", "₹1,166/month", "10 pairs 499", "₹1,166/m", "₹1,166 pm",
        "Gaming laptop ₹1.5 lakh", "Sofa ₹2L", "Bike ₹85k", "Sofa ₹ 24 990", "MRP ₹4,999, now ₹2,799", "Lamp ₹4999,50",
    ])
    func findsNoPrice(text: String) {
        #expect(PriceParser.found(in: text) == nil)
    }

    @Test func usesIndianGrouping() {
        #expect(Money.rupees(150_000).formatted == "₹1,50,000")
        #expect(Money(minorUnits: 499_950, currencyCode: "INR").formatted == "₹4,999.50")
    }
}
