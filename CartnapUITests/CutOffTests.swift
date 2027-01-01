import XCTest

/// Text must wrap when there is room, never end in "…". A wrapped text is taller than one line.
final class CutOffTests: UITestCase {
    func testLongNameWrapsOnTheQuestions() {
        launch("-uitest-screen", "capture", "-uitest-item", "Noise-cancelling headphones ₹4,999", "-uitest-step", "hold")
        let card = app.buttons["Noise-cancelling headphones, ₹4,999"]
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(card.frame.height, 80)
    }

    func testReminderQuestionWraps() {
        launch("-uitest-seed", "ready", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryXL")
        let line = app.staticTexts["The reminder never says what the item is."]
        XCTAssertTrue(line.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(line.frame.height, 35)
    }

    func testLongArticleTitleWraps() {
        launch("-uitest-screen", "learn", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL")
        reach(button("OCD, 6 articles"), "OCD")
        button("OCD, 6 articles").tap()
        reach(button("Call 14416"), "Call 14416")
        let call = button("Call 14416").frame, screen = app.windows.firstMatch.frame
        XCTAssertGreaterThanOrEqual(call.minX, 16)
        XCTAssertLessThanOrEqual(call.maxX, screen.width - 16)
        let row = article("What helps: talking therapy and medicine")
        reach(row, "What helps")
        XCTAssertGreaterThan(row.frame.height, 180)
    }
}
