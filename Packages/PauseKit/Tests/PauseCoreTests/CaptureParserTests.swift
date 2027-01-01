import Foundation
import PauseCore
import Testing

struct CaptureParserTests {
    private let shop = URL(string: "https://shop.in/p/1")!

    @Test func readsNamePriceAndLink() {
        let draft = CaptureParser.draft(texts: ["Running shoes ₹2,799 https://shop.in/p/1"], links: [])
        #expect(draft == CaptureDraft(title: "Running shoes", price: .rupees(2_799), link: shop))
    }

    @Test func linkOnly() {
        #expect(CaptureParser.draft(texts: [], links: [shop]) == CaptureDraft(link: shop))
        #expect(CaptureParser.draft(texts: ["https://shop.in/p/1"], links: [shop]) == CaptureDraft(link: shop))
    }

    @Test func longNameIsCut() {
        let title = CaptureParser.draft(texts: [String(repeating: "shoe ", count: 100)], links: []).title
        #expect(title?.hasPrefix("shoe shoe") == true)
        #expect((title?.count ?? 0) <= 120)
    }

    @Test func textWithoutLink() {
        #expect(CaptureParser.draft(texts: ["Blue jacket"], links: []) == CaptureDraft(title: "Blue jacket"))
    }

    @Test func skipsEmptyLinesAndLeftoverPunctuation() {
        let draft = CaptureParser.draft(texts: ["\n  \nhttps://shop.in/p/1\nDesk lamp - ₹1,299!"], links: [])
        #expect(draft == CaptureDraft(title: "Desk lamp", price: .rupees(1_299), link: shop))
    }

    @Test func unclearPriceIsLeftOutOfBoth() {
        #expect(CaptureParser.draft(texts: ["Gaming laptop ₹1.5 lakh"], links: []) == CaptureDraft(title: "Gaming laptop"))
        #expect(CaptureParser.draft(texts: ["Shoes ₹499", "Shoes ₹2,799"], links: []).price == nil)
    }

    @Test func keepsModelNumbers() {
        #expect(CaptureParser.draft(texts: ["Sony WH-1000XM5"], links: []).title == "Sony WH-1000XM5")
    }

    @Test func ignoresLinksThatAreNotWebPages() {
        let file = URL(fileURLWithPath: "/private/secret.txt")
        #expect(CaptureParser.draft(texts: [], links: [file, shop]).link == shop)
        #expect(CaptureParser.draft(texts: [], links: [file]).link == nil)
    }

    @Test func linkInsideSentenceLosesFullStop() {
        #expect(CaptureParser.draft(texts: ["See (https://shop.in/p/1)."], links: []).link == shop)
    }
}
