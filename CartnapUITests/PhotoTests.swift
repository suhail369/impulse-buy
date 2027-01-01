import XCTest

final class PhotoTests: UITestCase {
    private func holdAndAddPhoto() {
        button("I’m tempted").tap()
        assertTappable("Hold it")
        button("Hold it").tap()
        assertTappable("Add a photo")
        button("Add a photo").tap()
        assertTappable("Choose a photo")
    }

    private func finishAndFindPhotoOnToday() {
        XCTAssertTrue(app.buttons["Change photo"].waitForExistence(timeout: 10), "The photo was not added")
        assertTappable("Hold for 24 hours")
        button("Hold for 24 hours").tap()
        assertFinished("It’s on hold")
        let row = app.staticTexts["Photo, Something I spotted, 24 hours"]
        XCTAssertTrue(row.waitForExistence(timeout: 5), "No photo on the held item")
    }

    func testPhotoShowsOnHold() {
        launch("-uitest-photo", "sample", "-uitest-now", "2027-01-04T08:30:00Z")
        holdAndAddPhoto()
        button("Choose a photo").tap()
        finishAndFindPhotoOnToday()
    }

    /// A photo from iCloud can take a while. Finishing before it arrives must not lose it.
    func testSlowPhotoIsKept() {
        launch("-uitest-photo", "slow", "-uitest-now", "2027-01-04T08:30:00Z")
        holdAndAddPhoto()
        button("Choose a photo").tap()
        assertVisible("Adding your photo")
        button("Hold for 24 hours").tap()
        assertFinished("It’s on hold")
        XCTAssertTrue(app.staticTexts["Photo, Something I spotted, 24 hours"].waitForExistence(timeout: 15), "The late photo was lost")
    }

    /// Refusing the camera leads straight to Apple's photo picker, and the camera is not offered again.
    func testNoCameraStillWorks() {
        app.resetAuthorizationStatus(for: .camera)
        launch("-uitest-now", "2027-01-04T08:30:00Z")
        holdAndAddPhoto()
        button("Take a photo").tap()
        answerPermission("Don")
        let photo = app.images.matching(NSPredicate(format: "label BEGINSWITH 'Photo,'")).firstMatch
        XCTAssertTrue(photo.waitForExistence(timeout: 15), "The photo picker did not open")
        photo.tap()
        assertTappable("Change photo", within: 10)
        button("Change photo").tap()
        assertTappable("Choose a photo")
        XCTAssertFalse(app.buttons["Take a photo"].exists)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.1)).tap()
        finishAndFindPhotoOnToday()
    }

    /// The simulator's camera opens but never takes a picture, so this covers opening and cancelling it.
    func testCancellingTheCameraKeepsTheItem() {
        app.resetAuthorizationStatus(for: .camera)
        launch("-uitest-now", "2027-01-04T08:30:00Z")
        holdAndAddPhoto()
        button("Take a photo").tap()
        answerPermission("Allow")
        XCTAssertTrue(app.buttons["PhotoCapture"].waitForExistence(timeout: 10), "The camera did not open")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.145, dy: 0.935)).tap() // the X has no name in the simulator
        assertTappable("Add a photo")
        button("Hold for 24 hours").tap()
        assertFinished("It’s on hold")
        XCTAssertTrue(app.staticTexts["Something I spotted, 24 hours"].waitForExistence(timeout: 5))
    }

    private func answerPermission(_ answer: String) {
        let phone = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let choice = phone.alerts.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", answer)).firstMatch
        XCTAssertTrue(choice.waitForExistence(timeout: 10), "iOS did not ask about the camera")
        choice.tap()
    }
}
