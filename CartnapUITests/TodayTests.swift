import XCTest

final class TodayTests: UITestCase {
    private func type(_ text: String, into name: String) {
        let field = app.textFields[name]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(text)
    }

    func testHoldThenSeeIt() {
        launch("-uitest-now", "2027-01-04T08:30:00Z") // 2 pm in India
        assertVisible("Nothing on hold")
        button("I’m tempted").tap()
        assertTappable("Hold it")
        button("Hold it").tap()
        type("Denim jacket", into: "What is it?")
        type("1899", into: "Price")
        assertTappable("Hold for 24 hours")
        button("Hold for 24 hours").tap()
        assertFinished("It’s on hold")
        assertVisible("Cooling off")
        XCTAssertTrue(app.staticTexts["Denim jacket, ₹1,899, 24 hours"].waitForExistence(timeout: 5))

        assertTappable("Not now")
        button("Not now").tap()
        XCTAssertTrue(app.staticTexts["Want a nudge when it’s ready?"].waitForNonExistence(timeout: 5))
    }

    func testLetItGo() {
        launch("-uitest-seed", "ready")
        let row = app.buttons["Running shoes, ₹2,799, ready now"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        assertVisible("You waited. Still want it?")
        assertVisible("When you held it, you said 6")
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@ AND value == %@", "How much do you want it?", "Not answered"))
            .firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 1.5 / 7, dy: 0.5)).tap()
        button("Let it go").tap()
        assertFinished("Gone. I ate the tag.")
        assertVisible("Nothing on hold")
    }

    func testEmptyState() {
        launch()
        assertVisible("Nothing on hold")
        assertTappable("I’m tempted")
    }
}
