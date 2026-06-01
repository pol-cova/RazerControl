import Testing
@testable import RazerKit

@Suite("Device") struct DeviceTests {

    @Test("DeviceError cases exist")
    func errorCases() {
        // Verifies all expected error cases are defined
        let errors: [DeviceError] = [.notFound, .openFailed, .sendFailed, .receiveFailed]
        #expect(errors.count == 4)
    }

    @Test("RGBZone raw values are correct")
    func rgbZoneRawValues() {
        #expect(RGBZone.scroll.rawValue == 0x01)
        #expect(RGBZone.logo.rawValue   == 0x04)
    }

    @Test("Device is instantiable without connecting")
    func deviceInstantiation() {
        let device = Device()
        // Just checks it can be instantiated without throwing
        _ = device
    }
}
