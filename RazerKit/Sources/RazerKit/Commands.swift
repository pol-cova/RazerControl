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

    /// Builds an extended-matrix lighting effect report for one LED zone.
    ///
    /// Verified against openrazer razerchromacommon.c (extended matrix family,
    /// class 0x0F / id 0x02) used by USB_DEVICE_ID_RAZER_DEATHADDER_V2:
    ///   none      → effect 0x00, size 0x06
    ///   static    → effect 0x01, size 0x09, args[5]=01, rgb at 6..8
    ///   breathing → effect 0x02, size 0x09, args[3]=01 args[5]=01, rgb at 6..8
    ///   spectrum  → effect 0x03, size 0x06
    static func effectReport(_ effect: LightingEffect, zone: RGBZone) -> Report {
        var r = Report()
        r.commandClass = 0x0F
        r.commandID    = 0x02
        r.arguments[0] = 0x01           // VARSTORE
        r.arguments[1] = zone.rawValue  // 0x01 = SCROLL_WHEEL_LED, 0x04 = LOGO_LED

        switch effect {
        case .off:
            r.dataSize     = 0x06
            r.arguments[2] = 0x00

        case .static(let red, let green, let blue):
            r.dataSize     = 0x09
            r.arguments[2] = 0x01
            r.arguments[5] = 0x01
            r.arguments[6] = red
            r.arguments[7] = green
            r.arguments[8] = blue

        case .breathing(let red, let green, let blue):
            r.dataSize     = 0x09
            r.arguments[2] = 0x02
            r.arguments[3] = 0x01
            r.arguments[5] = 0x01
            r.arguments[6] = red
            r.arguments[7] = green
            r.arguments[8] = blue

        case .spectrum:
            r.dataSize     = 0x06
            r.arguments[2] = 0x03
        }
        return r
    }

    /// Convenience: builds a static-color report (delegates to effectReport).
    static func staticColorReport(
        _ color: (r: UInt8, g: UInt8, b: UInt8),
        zone: RGBZone
    ) -> Report {
        effectReport(.static(r: color.r, g: color.g, b: color.b), zone: zone)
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

    /// Set any lighting effect on a zone. Fire-and-forget.
    func setEffect(_ effect: LightingEffect, zone: RGBZone) throws {
        try send(Device.effectReport(effect, zone: zone))
    }
}
