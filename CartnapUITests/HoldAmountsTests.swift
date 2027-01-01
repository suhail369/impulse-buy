import XCTest

final class HoldAmountsTests: UITestCase {
    private func setAmount(_ name: String, to amount: String) {
        type(amount, into: name)
        assertTappable("Save")
        button("Save").tap()
    }

    func testNewAmountChangesWait() {
        launch("-uitest-now", "2027-01-04T08:30:00Z")
        button("Settings").tap()
        assertVisible("How long things wait")
        setAmount("72 hours from", to: "2000")

        button("Today").tap()
        button("I’m tempted").tap()
        assertTappable("Hold it")
        button("Hold it").tap()
        type("2500", into: "Price")
        assertTappable("Hold for 72 hours")
    }

    func testWrongOrderIsRefused() {
        launch("-uitest-now", "2027-01-04T08:30:00Z")
        button("Settings").tap()
        setAmount("72 hours from", to: "20000")
        assertVisible("Each amount must be higher than the one before.")

        button("Today").tap()
        button("Settings").tap()
        XCTAssertEqual(app.textFields["72 hours from"].value as? String, "3,000")
        XCTAssertFalse(app.staticTexts["Each amount must be higher than the one before."].exists)
    }

    func testRemindersCanBeTurnedOnAfterNotNow() {
        launch("-uitest-seed", "ready")
        assertTappable("Not now")
        button("Not now").tap()
        button("Settings").tap()
        assertTappable("Turn on reminders")
        button("Turn on reminders").tap()
        assertVisible("Reminders are on.")
    }
}
