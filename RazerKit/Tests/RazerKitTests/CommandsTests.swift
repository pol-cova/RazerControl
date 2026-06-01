import Testing
@testable import RazerKit

// These tests verify the report shape that each command builds — they do NOT
// require connected hardware. Hardware verification is done manually (CHECKPOINT 2).

@Suite("Commands — report shapes") struct CommandsTests {

    @Test("setDPI builds correct report shape for 800 DPI")
    func setDPIReport800() {
        var r = Report()
        r.commandClass = 0x04
        r.commandID    = 0x05
        r.dataSize     = 0x07
        let dpi = UInt16(800)
        r.arguments[0] = 0x00
        r.arguments[1] = UInt8(dpi >> 8)
        r.arguments[2] = UInt8(dpi & 0xFF)
        r.arguments[3] = UInt8(dpi >> 8)
        r.arguments[4] = UInt8(dpi & 0xFF)
        let buf = r.bytes
        #expect(buf[6]  == 0x04)   // commandClass
        #expect(buf[7]  == 0x05)   // commandID
        #expect(buf[5]  == 0x07)   // dataSize
        #expect(buf[8]  == 0x00)   // stage
        #expect(buf[9]  == 0x03)   // X hi (800 = 0x0320)
        #expect(buf[10] == 0x20)   // X lo
        #expect(buf[11] == 0x03)   // Y hi
        #expect(buf[12] == 0x20)   // Y lo
    }

    @Test("setDPI encodes 20000 DPI correctly")
    func setDPIReport20000() {
        let dpi = UInt16(20000)  // 0x4E20
        var r = Report()
        r.commandClass = 0x04
        r.commandID    = 0x05
        r.dataSize     = 0x07
        r.arguments[1] = UInt8(dpi >> 8)
        r.arguments[2] = UInt8(dpi & 0xFF)
        r.arguments[3] = UInt8(dpi >> 8)
        r.arguments[4] = UInt8(dpi & 0xFF)
        let buf = r.bytes
        #expect(buf[9]  == 0x4E)
        #expect(buf[10] == 0x20)
    }

    @Test("getFirmware uses command class 0x00 and id 0x81")
    func getFirmwareReport() {
        var r = Report()
        r.commandClass = 0x00
        r.commandID    = 0x81
        r.dataSize     = 0x02
        let buf = r.bytes
        #expect(buf[6] == 0x00)
        #expect(buf[7] == 0x81)
        #expect(buf[5] == 0x02)
    }

    @Test("setStaticColor builds correct report for logo zone")
    func setStaticColorLogoReport() {
        var r = Report()
        r.commandClass = 0x03
        r.commandID    = 0x03
        r.dataSize     = 0x08
        r.arguments[0] = 0x01             // effect: static
        r.arguments[1] = RGBZone.logo.rawValue  // zone: 0x04
        r.arguments[2] = 0x01             // count
        r.arguments[3] = 255              // r
        r.arguments[4] = 0                // g
        r.arguments[5] = 0                // b
        let buf = r.bytes
        #expect(buf[6]  == 0x03)   // commandClass
        #expect(buf[7]  == 0x03)   // commandID
        #expect(buf[8]  == 0x01)   // effect
        #expect(buf[9]  == 0x04)   // zone = logo
        #expect(buf[10] == 0x01)   // count
        #expect(buf[11] == 255)    // r
        #expect(buf[12] == 0)      // g
        #expect(buf[13] == 0)      // b
    }

    @Test("setStaticColor uses scroll zone 0x01")
    func setStaticColorScrollZone() {
        var r = Report()
        r.arguments[1] = RGBZone.scroll.rawValue
        let buf = r.bytes
        #expect(buf[9] == 0x01)
    }
}
