import XCTest

final class LearnTests: UITestCase {
    private let impulseHub = "Impulse buying, 8 articles"
    private let ocdHub = "OCD, 6 articles"

    func testBothHubsListTheirArticles() {
        launch()
        button("Learn").tap()
        button(impulseHub).tap()
        for title in [
            "Why we buy on impulse", "Why the buzz fades after delivery", "Tricks shops use", "Why UPI makes spending easy",
            "Why waiting works", "What to do in the moment", "After a buy you regret", "When buying feels out of control",
        ] { reach(article(title), title) }
        goBack()
        button(ocdHub).tap()
        for title in [
            "What OCD is and isn’t", "Obsessions and compulsions", "OCD or impulse buying?", "Why checking and reassurance feed it",
            "What helps: talking therapy and medicine", "Finding help in India",
        ] { reach(article(title), title) }
    }

    func testOnlyTheOCDHubOffersACall() {
        launch("-uitest-screen", "learn")
        button(ocdHub).tap()
        assertTappable("Call 14416")
        goBack()
        button(impulseHub).tap()
        assertVisible("Why it happens, and what helps")
        XCTAssertFalse(button("Call 14416").exists)
    }

    private func goBack() {
        app.navigationBars.buttons.firstMatch.tap()
    }
}
