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

    func testReadAnArticleAndGoBack() {
        launch("-uitest-screen", "learn")
        button(impulseHub).tap()
        reach(article("Why waiting works"), "Why waiting works")
        article("Why waiting works").tap()
        assertVisible("What a wait does")
        reach(app.staticTexts["Try this"], "Try this")
        XCTAssertFalse(button("Call 14416").exists)
        goBack()
        assertVisible("Why it happens, and what helps")
    }

    func testEveryOCDArticleOffersACall() {
        let ocd = "Cartnap can’t diagnose or treat OCD, and this article doesn’t replace a doctor."
        for id in [
            "what-ocd-is-and-isnt", "obsessions-and-compulsions", "ocd-or-impulse-buying", "why-checking-and-reassurance-feed-it",
            "what-helps", "finding-help-in-india", "when-buying-feels-out-of-control",
        ] {
            launch("-uitest-article", id)
            let reminder = id.hasPrefix("when-buying") ? "Cartnap can’t diagnose or treat this, and this article doesn’t replace a doctor." : ocd
            reach(app.staticTexts[reminder], "the doctor reminder in \(id)")
            reach(button("Call 14416"), "Call 14416 in \(id)")
            reach(app.staticTexts["In danger right now? Call 112."], "the emergency number in \(id)")
            XCTAssertTrue(app.staticTexts["Not yet read by a mental health professional"].exists, id)
        }
    }

    func testSourceOpensInTheBrowser() {
        launch("-uitest-screen", "learn", "-uitest-links", "show")
        openOCDArticle()
        let source = app.descendants(matching: .any)["Source 1, NHS: symptoms of OCD"].firstMatch
        reach(source, "the first source")
        source.tap()
        assertVisible("Opened https://www.nhs.uk/mental-health/conditions/obsessive-compulsive-disorder-ocd/symptoms/")
        goBack()
        XCTAssertTrue(article("Finding help in India").waitForExistence(timeout: 5))
    }

    func testCallDialsTeleManas() {
        launch("-uitest-article", "ocd", "-uitest-links", "show")
        button("Call 14416").tap()
        assertVisible("Opened tel:14416")
    }

    /// The simulator cannot call anyone, just like an iPhone without a SIM.
    func testCallThatCannotStartSaysSo() {
        launch("-uitest-article", "ocd")
        button("Call 14416").tap()
        assertVisible("The call didn’t start. You can dial 14416 from any phone.")
    }

    /// Nobody who picks up the phone should see what was read last.
    func testReopeningStartsOnToday() {
        launch("-uitest-store", "memory")
        button("Learn").tap()
        openOCDArticle()
        app.terminate()
        app.launch()
        assertVisible("Nothing on hold")
    }

    /// Closing an app usually means swiping it away, not ending it.
    func testTimeAwayReturnsToToday() {
        launch("-uitest-away", "1")
        button("Learn").tap()
        openOCDArticle()
        XCUIDevice.shared.press(.home)
        sleep(3)
        app.activate()
        assertVisible("Nothing on hold")
        button("Learn").tap()
        assertTappable(impulseHub)
    }

    /// A look at a source or a short call does not lose the article.
    func testShortTimeAwayKeepsTheArticle() {
        launch("-uitest-screen", "learn")
        openOCDArticle()
        XCUIDevice.shared.press(.home)
        app.activate()
        assertVisible("How the loop works")
    }

    private func openOCDArticle() {
        button(ocdHub).tap()
        let title = "Why checking and reassurance feed it"
        reach(article(title), title)
        article(title).tap()
        assertVisible("How the loop works")
    }

    private func goBack() {
        app.navigationBars.buttons.firstMatch.tap()
    }
}
