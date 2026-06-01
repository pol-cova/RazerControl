public struct Report {
    public var status: UInt8 = 0
    // transactionID is hardcoded to 0x3F for DeathAdder V2 — not configurable in MVP
    public let transactionID: UInt8 = 0x3F
    public var dataSize: UInt8 = 0
    public var commandClass: UInt8 = 0
    public var commandID: UInt8 = 0
    public var arguments: [UInt8] = [UInt8](repeating: 0, count: 80)

    public init() {}

    /// Assembles the 90-byte HID feature report buffer with CRC.
    ///
    /// Layout:
    /// [0]    status
    /// [1]    transactionID (0x3F)
    /// [2-3]  remaining_packets (0)
    /// [4]    protocol_type (0)
    /// [5]    dataSize
    /// [6]    commandClass
    /// [7]    commandID
    /// [8-87] arguments[0...79]
    /// [88]   CRC = XOR of bytes[2...87]
    /// [89]   reserved (0)
    public var bytes: [UInt8] {
        var buf = [UInt8](repeating: 0, count: 90)
        buf[0] = status
        buf[1] = transactionID
        // [2-3] remaining_packets — always 0
        // [4]   protocol_type — always 0
        buf[5] = dataSize
        buf[6] = commandClass
        buf[7] = commandID
        for i in 0..<80 {
            buf[8 + i] = arguments[i]
        }
        buf[88] = buf[2...87].reduce(0, ^)
        // [89] reserved — always 0
        return buf
    }
}
