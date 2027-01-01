import XCTest

/// Shares something to Cartnap, holds it, then closes the sheet without answering anything.
final class ShareTests: UITestCase {
    private func shareAndHold(_ kind: String) {
        launch("-uitest-share", kind, "-uitest-inbox", "shared")
        assertTappable("Share sample")
        button("Share sample").tap()
        let cartnap = app.cells["Cartnap"].firstMatch
        XCTAssertTrue(cartnap.waitForExistence(timeout: 15), "Cartnap is not in the share sheet")
        cartnap.tap()
        assertTappable("Skip it", within: 10)
        assertTappable("Hold it", within: 15)
        button("Hold it").tap()
        assertVisible("What’s behind it?")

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
        XCTAssertTrue(app.staticTexts["1 cooling off"].exists)
    }

    func testLinkWhoseNameNeverLoadsCanBeHeld() {
        shareAndHold("link")
        XCTAssertTrue(app.staticTexts["1 cooling off"].exists)
    }
}
