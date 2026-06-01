import Foundation

public extension Device {

    func getFirmware() throws -> String {
        var r = Report()
        r.commandClass = 0x00
        r.commandID    = 0x81
        r.dataSize     = 0x02
        let response = try request(r)
        return "\(response[9]).\(response[10])"
    }

    func setDPI(_ dpi: Int) throws {
        let value = UInt16(clamping: dpi)
        var r = Report()
        r.commandClass = 0x04
        r.commandID    = 0x05
        r.dataSize     = 0x07
        r.arguments[0] = 0x00                    // stage
        r.arguments[1] = UInt8(value >> 8)        // X high byte
        r.arguments[2] = UInt8(value & 0xFF)      // X low byte
        r.arguments[3] = UInt8(value >> 8)        // Y high byte
        r.arguments[4] = UInt8(value & 0xFF)      // Y low byte
        try send(r)
    }

    // data_size 0x08: [effect=static, zone, count=1, r, g, b, 0, 0]
    // Fire-and-forget — no response read required for lighting commands.
    func setStaticColor(_ color: (r: UInt8, g: UInt8, b: UInt8), zone: RGBZone) throws {
        var report = Report()
        report.commandClass = 0x03
        report.commandID    = 0x03
        report.dataSize     = 0x08
        report.arguments[0] = 0x01          // effect: static
        report.arguments[1] = zone.rawValue
        report.arguments[2] = 0x01          // count
        report.arguments[3] = color.r
        report.arguments[4] = color.g
        report.arguments[5] = color.b
        try send(report)
    }
}
