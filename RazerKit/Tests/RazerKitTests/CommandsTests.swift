import Testing
@testable import RazerKit

// Tests call Device's static report-builder functions directly.
// This verifies the actual bytes each command sends — no hardware required.

@Suite("Commands — report shapes") struct CommandsTests {

    // MARK: — DPI

    @Test("dpiReport: commandClass=0x04, commandID=0x05, dataSize=0x07")
    func dpiReportHeader() {
        let buf = Device.dpiReport(800).bytes
        #expect(buf[6] == 0x04)
        #expect(buf[7] == 0x05)
        #expect(buf[5] == 0x07)
    }

    @Test("dpiReport: 800 DPI encodes to 0x03 0x20 for X and Y")
    func dpiReport800() {
        let buf = Device.dpiReport(800).bytes
        #expect(buf[8]  == 0x00)   // stage
        #expect(buf[9]  == 0x03)   // X hi (800 = 0x0320)
        #expect(buf[10] == 0x20)   // X lo
        #expect(buf[11] == 0x03)   // Y hi
        #expect(buf[12] == 0x20)   // Y lo
    }

    @Test("dpiReport: 20000 DPI encodes to 0x4E 0x20")
    func dpiReport20000() {
        let buf = Device.dpiReport(20000).bytes
        #expect(buf[9]  == 0x4E)
        #expect(buf[10] == 0x20)
    }

    @Test("getDPIReport: commandClass=0x04, commandID=0x85, dataSize=0x07")
    func getDPIReportHeader() {
        let buf = Device.getDPIReport().bytes
        #expect(buf[6] == 0x04)
        #expect(buf[7] == 0x85)
        #expect(buf[5] == 0x07)
        #expect(buf[8] == 0x00)   // NOSTORE
    }

    // MARK: — Firmware

    @Test("firmwareReport: commandClass=0x00, commandID=0x81, dataSize=0x02")
    func firmwareReportHeader() {
        let buf = Device.firmwareReport().bytes
        #expect(buf[6] == 0x00)
        #expect(buf[7] == 0x81)
        #expect(buf[5] == 0x02)
    }

    // MARK: — Static color
    //
    // Verified against openrazer razerchromacommon.c:
    // razer_chroma_extended_matrix_effect_static (USB_DEVICE_ID_RAZER_DEATHADDER_V2)
    //
    // Reference bytes (logo, red=0xFF0000):
    //   dataSize=09 class=0F id=02
    //   args: 01 04 01 00 00 01 FF 00 00
    //          VS LED eff  -  -  1  R  G  B

    @Test("staticColorReport: commandClass=0x0F, commandID=0x02, dataSize=0x09")
    func staticColorReportHeader() {
        let buf = Device.staticColorReport((r: 255, g: 0, b: 0), zone: .logo).bytes
        #expect(buf[6] == 0x0F)   // commandClass
        #expect(buf[7] == 0x02)   // commandID
        #expect(buf[5] == 0x09)   // dataSize
    }

    @Test("staticColorReport: logo zone argument layout matches openrazer reference")
    func staticColorLogoRed() {
        let buf = Device.staticColorReport((r: 0xFF, g: 0x00, b: 0x00), zone: .logo).bytes
        #expect(buf[8]  == 0x01)   // args[0] VARSTORE
        #expect(buf[9]  == 0x04)   // args[1] LOGO_LED
        #expect(buf[10] == 0x01)   // args[2] static effect
        #expect(buf[11] == 0x00)   // args[3] padding
        #expect(buf[12] == 0x00)   // args[4] padding
        #expect(buf[13] == 0x01)   // args[5] fixed 0x01
        #expect(buf[14] == 0xFF)   // args[6] r
        #expect(buf[15] == 0x00)   // args[7] g
        #expect(buf[16] == 0x00)   // args[8] b
    }

    @Test("staticColorReport: scroll zone uses SCROLL_WHEEL_LED = 0x01")
    func staticColorScrollGreen() {
        let buf = Device.staticColorReport((r: 0x00, g: 0xFF, b: 0x00), zone: .scroll).bytes
        #expect(buf[9]  == 0x01)   // SCROLL_WHEEL_LED
        #expect(buf[14] == 0x00)   // r
        #expect(buf[15] == 0xFF)   // g
        #expect(buf[16] == 0x00)   // b
    }

    @Test("staticColorReport: white (255,255,255) encodes all channels correctly")
    func staticColorWhite() {
        let buf = Device.staticColorReport((r: 0xFF, g: 0xFF, b: 0xFF), zone: .logo).bytes
        #expect(buf[14] == 0xFF)
        #expect(buf[15] == 0xFF)
        #expect(buf[16] == 0xFF)
    }

    // MARK: — Effects (extended matrix family, class 0x0F / id 0x02)

    @Test("effectReport .static matches staticColorReport bytes")
    func effectStaticMatchesStatic() {
        let a = Device.effectReport(.static(r: 1, g: 2, b: 3), zone: .logo).bytes
        let b = Device.staticColorReport((r: 1, g: 2, b: 3), zone: .logo).bytes
        #expect(a == b)
    }

    @Test("effectReport .spectrum → effect 0x03, dataSize 0x06")
    func effectSpectrum() {
        let buf = Device.effectReport(.spectrum, zone: .logo).bytes
        #expect(buf[6]  == 0x0F)   // class
        #expect(buf[7]  == 0x02)   // id
        #expect(buf[5]  == 0x06)   // dataSize
        #expect(buf[8]  == 0x01)   // VARSTORE
        #expect(buf[9]  == 0x04)   // LOGO_LED
        #expect(buf[10] == 0x03)   // effect = spectrum
    }

    @Test("effectReport .breathing → effect 0x02 with rgb")
    func effectBreathing() {
        let buf = Device.effectReport(.breathing(r: 0xAA, g: 0xBB, b: 0xCC), zone: .scroll).bytes
        #expect(buf[5]  == 0x09)   // dataSize
        #expect(buf[9]  == 0x01)   // SCROLL_WHEEL_LED
        #expect(buf[10] == 0x02)   // effect = breathing
        #expect(buf[11] == 0x01)   // args[3] = 0x01
        #expect(buf[13] == 0x01)   // args[5] = 0x01
        #expect(buf[14] == 0xAA)   // r
        #expect(buf[15] == 0xBB)   // g
        #expect(buf[16] == 0xCC)   // b
    }

    @Test("effectReport .off → effect 0x00, dataSize 0x06")
    func effectOff() {
        let buf = Device.effectReport(.off, zone: .logo).bytes
        #expect(buf[5]  == 0x06)   // dataSize
        #expect(buf[10] == 0x00)   // effect = none
    }
}
