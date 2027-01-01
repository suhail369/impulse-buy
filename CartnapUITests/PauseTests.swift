import XCTest

final class PauseTests: UITestCase {
    func testSkipIsAlwaysThere() {
        launch("-uitest-screen", "capture", "-uitest-pause", "3")
        assertTappable("Skip it", within: 2)
        XCTAssertFalse(button("Hold it").exists && button("Hold it").isHittable)
    }

    func testHoldAppearsAfterPause() {
        launch("-uitest-screen", "capture", "-uitest-pause", "3")
        assertTappable("Hold it", within: 5)
        assertTappable("Buy it anyway")
    }

    func testSkipStaysVisibleAtLargestText() {
        launch("-uitest-screen", "capture", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL")
        assertTappable("Skip it")
    }
}
