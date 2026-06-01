import Testing
@testable import RazerKit

@Suite("Report") struct ReportTests {

    @Test("bytes is exactly 90 bytes")
    func byteCount() {
        #expect(Report().bytes.count == 90)
    }

    @Test("transaction ID is 0x3F at index 1")
    func transactionID() {
        let r = Report()
        #expect(r.bytes[1] == 0x3F)
    }

    @Test("status byte is at index 0")
    func statusByte() {
        var r = Report()
        r.status = 0xAB
        #expect(r.bytes[0] == 0xAB)
    }

    @Test("dataSize is at index 5")
    func dataSizeOffset() {
        var r = Report()
        r.dataSize = 0x07
        #expect(r.bytes[5] == 0x07)
    }

    @Test("commandClass at index 6, commandID at index 7")
    func commandOffsets() {
        var r = Report()
        r.commandClass = 0x04
        r.commandID = 0x05
        #expect(r.bytes[6] == 0x04)
        #expect(r.bytes[7] == 0x05)
    }

    @Test("arguments occupy indices 8-87")
    func argumentsRange() {
        var r = Report()
        r.arguments[0]  = 0x11
        r.arguments[79] = 0x22
        #expect(r.bytes[8]  == 0x11)
        #expect(r.bytes[87] == 0x22)
    }

    @Test("CRC is XOR of bytes[2...87] at index 88")
    func crcValue() {
        var r = Report()
        r.commandClass = 0x04
        r.commandID = 0x05
        r.dataSize = 0x07
        let buf = r.bytes
        let expected = buf[2...87].reduce(UInt8(0), ^)
        #expect(buf[88] == expected)
    }

    @Test("reserved byte is 0 at index 89")
    func reservedByte() {
        #expect(Report().bytes[89] == 0)
    }

    @Test("firmware query report matches razerctl reference bytes")
    func firmwareQueryBytes() {
        // razerctl produces: 00 3f 00 00 00 02 00 81 00 00 ...
        var r = Report()
        r.dataSize = 0x02
        r.commandClass = 0x00
        r.commandID = 0x81
        let buf = r.bytes
        #expect(buf[0]  == 0x00)  // status
        #expect(buf[1]  == 0x3F)  // transactionID
        #expect(buf[2]  == 0x00)  // remaining_packets hi
        #expect(buf[3]  == 0x00)  // remaining_packets lo
        #expect(buf[4]  == 0x00)  // protocol_type
        #expect(buf[5]  == 0x02)  // dataSize
        #expect(buf[6]  == 0x00)  // commandClass
        #expect(buf[7]  == 0x81)  // commandID
        #expect(buf[8]  == 0x00)  // first argument (unused)
        #expect(buf[9]  == 0x00)  // second argument (unused)
    }

    @Test("DPI 800 encodes to 0x03 0x20 for X and Y")
    func dpiEncoding800() {
        // 800 = 0x0320; hi=0x03, lo=0x20
        var r = Report()
        r.commandClass = 0x04
        r.commandID    = 0x05
        r.dataSize     = 0x07
        let dpi = UInt16(800)
        r.arguments[0] = 0x00            // stage
        r.arguments[1] = UInt8(dpi >> 8) // X hi
        r.arguments[2] = UInt8(dpi & 0xFF) // X lo
        r.arguments[3] = UInt8(dpi >> 8) // Y hi
        r.arguments[4] = UInt8(dpi & 0xFF) // Y lo
        let buf = r.bytes
        #expect(buf[9]  == 0x03)
        #expect(buf[10] == 0x20)
        #expect(buf[11] == 0x03)
        #expect(buf[12] == 0x20)
    }
}
