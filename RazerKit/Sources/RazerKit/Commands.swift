import Foundation

// MARK: — Report builders (pure functions, testable without hardware)

public extension Device {

    /// Builds the firmware-query report. Used by getFirmware().
    static func firmwareReport() -> Report {
        var r = Report()
        r.commandClass = 0x00
        r.commandID    = 0x81
        r.dataSize     = 0x02
        return r
    }

    /// Builds the DPI-read report. Used by getDPI().
    /// openrazer: razer_chroma_misc_get_dpi_xy(NOSTORE) → class 0x04, id 0x85, size 0x07
    static func getDPIReport() -> Report {
        var r = Report()
        r.commandClass = 0x04
        r.commandID    = 0x85
        r.dataSize     = 0x07
        r.arguments[0] = 0x00   // NOSTORE
        return r
    }

    /// Builds a DPI-set report. Used by setDPI(_:).
    /// DPI is raw (not divided by 100). 800 DPI → hi=0x03, lo=0x20.
    static func dpiReport(_ dpi: Int) -> Report {
        let value = UInt16(clamping: dpi)
        var r = Report()
        r.commandClass = 0x04
        r.commandID    = 0x05
        r.dataSize     = 0x07
        r.arguments[0] = 0x00                  // stage
        r.arguments[1] = UInt8(value >> 8)     // X high byte
        r.arguments[2] = UInt8(value & 0xFF)   // X low byte
        r.arguments[3] = UInt8(value >> 8)     // Y high byte
        r.arguments[4] = UInt8(value & 0xFF)   // Y low byte
        return r
    }

    /// Builds a static-color report for one LED zone.
    ///
    /// Verified against openrazer razerchromacommon.c:
    /// `razer_chroma_extended_matrix_effect_static` — the command used by
    /// USB_DEVICE_ID_RAZER_DEATHADDER_V2 for both scroll and logo zones.
    ///
    /// Reference bytes (logo red 0xFF0000):
    ///   status=00 txID=3f dataSize=09 class=0f id=02
    ///   args: 01 04 01 00 00 01 FF 00 00
    ///          ↑  ↑  ↑  ↑  ↑  ↑  ↑  ↑  ↑
    ///         VS LED eff  -  -  1  R  G  B
    static func staticColorReport(
        _ color: (r: UInt8, g: UInt8, b: UInt8),
        zone: RGBZone
    ) -> Report {
        var r = Report()
        r.commandClass = 0x0F
        r.commandID    = 0x02
        r.dataSize     = 0x09
        r.arguments[0] = 0x01          // VARSTORE
        r.arguments[1] = zone.rawValue // 0x01 = SCROLL_WHEEL_LED, 0x04 = LOGO_LED
        r.arguments[2] = 0x01          // effect = static
        r.arguments[3] = 0x00          // padding
        r.arguments[4] = 0x00          // padding
        r.arguments[5] = 0x01          // fixed (openrazer sets this to 0x01)
        r.arguments[6] = color.r
        r.arguments[7] = color.g
        r.arguments[8] = color.b
        return r
    }
}

// MARK: — Device commands (call builders, then send)

public extension Device {

    func getFirmware() throws -> String {
        let response = try request(Device.firmwareReport())
        return "\(response[9]).\(response[10])"
    }

    func setDPI(_ dpi: Int) throws {
        try send(Device.dpiReport(dpi))
    }

    /// Reads the device's current X-axis DPI. Response layout:
    /// args[0]=varstore, args[1..2]=dpi_x (big-endian), args[3..4]=dpi_y.
    func getDPI() throws -> Int {
        let resp = try request(Device.getDPIReport())
        return (Int(resp[9]) << 8) | Int(resp[10])
    }

    /// Fire-and-forget — no response read required for lighting commands.
    func setStaticColor(_ color: (r: UInt8, g: UInt8, b: UInt8), zone: RGBZone) throws {
        try send(Device.staticColorReport(color, zone: zone))
    }
}
