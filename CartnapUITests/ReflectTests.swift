import XCTest

final class ReflectTests: UITestCase {
    private let afternoon = ["-uitest-screen", "capture", "-uitest-now", "2027-01-04T08:30:00Z"] // 2 pm in India

    private func openQuestions(_ extra: [String] = []) {
        app.launchArguments = ["-uitest-store", "memory", "-uitest-pause", "0"] + afternoon + extra
        app.launch()
        assertTappable("Hold it")
        button("Hold it").tap()
        assertVisible("What’s behind it?")
    }

    private func type(_ text: String, into field: String) {
        let field = app.textFields[field]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        if let old = field.value as? String, !old.isEmpty {
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: old.count))
        }
        field.typeText(text)
    }

    func testPriceChangesButton() {
        openQuestions()
        assertTappable("Hold for 24 hours")
        type("4999", into: "Price")
        assertTappable("Hold for 72 hours")
        type("299", into: "Price")
        assertTappable("Decide now")
    }

    func testBadPriceIsIgnored() {
        openQuestions()
        type("abc", into: "Price")
        assertVisible("I can’t read that price")
        assertTappable("Hold for 24 hours")
    }

    func testQuestionsAreOptional() {
        openQuestions()
        button("Hold for 24 hours").tap()
        assertFinished("It’s on hold")
    }

    func testWantScaleIsOneControl() {
        openQuestions()
        let scales = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@ AND value CONTAINS[c] %@", "How much do you want it?", "answered"))
        XCTAssertEqual(scales.count, 1)
        scales.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 5.5 / 7, dy: 0.5)).tap()
        let answered = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@ AND value == %@", "How much do you want it?", "6 of 7"))
        XCTAssertTrue(answered.firstMatch.waitForExistence(timeout: 5))
    }

    func testFailedSaveIsShown() {
        app.launchArguments = ["-uitest-pause", "0", "-uitest-store", "broken"] + afternoon
        app.launch()
        assertTappable("Hold it")
        button("Hold it").tap()
        assertVisible("That didn’t save. Try again.")
        assertTappable("Hold it")
    }

    func testSmallItemIsDecidedStraightAway() {
        openQuestions(["-uitest-item", "Phone case ₹299"])
        button("Decide now").tap()
        assertVisible("Still want it?")
        button("Let it go").tap()
        assertFinished("Gone. I ate the tag.")
    }

    func testKnownItemCanBeEdited() {
        openQuestions(["-uitest-item", "Phone case ₹299"])
        button("Phone case, ₹299").tap()
        type("Leather phone case", into: "What is it?")
        type("899", into: "Price")
        assertTappable("Hold for 24 hours")
    }

    func testSkipShowsGoatEating() {
        launch("-uitest-screen", "capture")
        assertTappable("Skip it")
        button("Skip it").tap()
        assertFinished("Gone. I ate the tag.")
    }
}
