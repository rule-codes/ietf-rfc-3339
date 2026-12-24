import Binary
import IETF_RFC_3339
import Testing

@Suite
struct `IETF.RFC.3339.Offset Parsing Tests` {
    typealias Offset = IETF.RFC.`3339`.Offset

    static func bytes(_ text: String) -> [Byte] {
        text.utf8.map(Byte.init(bitPattern:))
    }

    @Test(
        arguments: try [
            ("Z", Offset.utc), ("z", .utc), ("+00:00", Offset(seconds: 0)), ("-00:00", .unknownLocalOffset),
            ("+05:30", Offset(seconds: 19_800)), ("-08:00", Offset(seconds: -28_800)), ("+23:59", Offset(seconds: 86_340)),
        ]
    )
    func `an offset reads the same from text, from bytes and as a raw value`(text: String, offset: Offset) throws {
        #expect(try Offset(text) == offset)
        #expect(try Offset(ascii: Self.bytes(text)) == offset)
        #expect(Offset(rawValue: text) == offset)
    }

    @Test(arguments: ["ZZ", "+05:3", "05:300", "+0530", "+05-30", "+24:00", "+05:60", "+05:300", "+05:30Z", "+0\u{E9}:30"])
    func `text that is not an offset, or goes on after one, is refused with the text`(text: String) {
        #expect(throws: Offset.Error.invalidFormat(text)) { try Offset(text) }
        #expect(throws: Offset.Error.invalidFormat(text)) { try Offset(ascii: Self.bytes(text)) }
        #expect(Offset(rawValue: text) == nil)
    }

    @Test
    func `empty text is refused as empty`() {
        #expect(throws: Offset.Error.empty) { try Offset("") }
        #expect(throws: Offset.Error.empty) { try Offset(ascii: []) }
        #expect(Offset(rawValue: "") == nil)
    }

    @Test
    func `a misplaced leap second is refused with the whole text`() {
        let text = "1990-12-31T12:00:60Z"
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.misplacedLeapSecond(text)) { try IETF.RFC.`3339`.DateTime(text) }
    }
}
