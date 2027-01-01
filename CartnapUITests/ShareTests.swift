import XCTest

/// Shares something to Cartnap, holds it, then swipes the sheet away before finishing the questions.
final class ShareTests: UITestCase {
    private func shareAndHold(_ kind: String, answer: () -> Void = {}) {
        launch("-uitest-share", kind, "-uitest-inbox", "shared")
        assertTappable("Share sample")
        button("Share sample").tap()
        let cartnap = app.cells["Cartnap"].firstMatch
        XCTAssertTrue(cartnap.waitForExistence(timeout: 15), "Cartnap is not in the share sheet")
        waitUntilStill(cartnap) // a tap while the share sheet still grows is lost
        cartnap.tap()
        assertTappable("Skip it", within: 10)
        assertTappable("Hold it", within: 15)
        button("Hold it").tap()
        assertVisible("What’s behind it?")
        answer()

        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12))
        top.press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
        XCTAssertTrue(app.staticTexts["What’s behind it?"].waitForNonExistence(timeout: 5), "The sheet did not close")

        // Swiping Cartnap away leaves Apple's share sheet open behind it, so close that too.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap()
        XCTAssertTrue(cartnap.waitForNonExistence(timeout: 5), "The share sheet did not close")

        // Coming back to Cartnap from another app is what brings shared items in.
        XCUIDevice.shared.press(.home)
        app.activate()
        assertVisible("Cooling off", within: 10)
    }

    func testSharedItemReachesToday() {
        shareAndHold("product")
        XCTAssertTrue(app.staticTexts["Running shoes, ₹2,799, 24 hours"].waitForExistence(timeout: 5))
    }

    func testSharedTextCanBeHeld() {
        shareAndHold("text")
        XCTAssertTrue(app.staticTexts["Running shoes, ₹2,799, 24 hours"].waitForExistence(timeout: 5))
    }

    func testSharedPhotoCanBeHeld() {
        shareAndHold("photo")
        let row = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Photo, '")).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5), "The shared photo was lost")
    }

    func testLinkWhoseNameNeverLoadsCanBeHeld() {
        shareAndHold("link")
        XCTAssertTrue(app.staticTexts["1 cooling off"].exists)
    }

    func testNameTypedBeforeLeavingIsKept() {
        shareAndHold("link") { type("Denim jacket", into: "What is it?", settle: false) }
        XCTAssertTrue(app.staticTexts["Denim jacket, 24 hours"].waitForExistence(timeout: 5), "The typed name was lost")
    }
}
