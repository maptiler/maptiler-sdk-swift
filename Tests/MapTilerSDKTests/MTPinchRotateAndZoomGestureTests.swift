import Testing
@testable import MapTilerSDK

struct MTPinchRotateAndZoomGestureTests {

    @Test func testPinchRotateAndZoomIsEnabledCommand() {
        let command = PinchRotateAndZoomIsEnabled()
        #expect(command.toJS() == "map.touchZoomRotate.isEnabled();")
    }

    @Test func testPinchRotateAndZoomIsActiveCommand() {
        let command = PinchRotateAndZoomIsActive()
        #expect(command.toJS() == "map.touchZoomRotate.isActive();")
    }

    @Test func testPinchRotateAndZoomEnableCommand() {
        let command = PinchRotateAndZoomEnable()
        #expect(command.toJS() == "map.touchZoomRotate.enable();")
    }

    @Test func testPinchRotateAndZoomDisableCommand() {
        let command = PinchRotateAndZoomDisable()
        #expect(command.toJS() == "map.touchZoomRotate.disable();")
    }
}
