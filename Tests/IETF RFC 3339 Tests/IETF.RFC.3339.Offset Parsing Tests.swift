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

    @Test(.tags(.`rule time-numoffset`, .`rule time-offset`), arguments: ["ZZ", "+05:3", "05:300", "+0530", "+05-30", "+24:00", "+05:60", "+05:300", "+05:30Z", "+0\u{E9}:30"])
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

extension `IETF.RFC.3339.Offset Parsing Tests` {

    @Test(.tags(.`section 4.2`, .`rule time-hour`, .`rule time-minute`, .`rule time-second`, .`rule time-numoffset`, .`rule time-offset`))
    func `every numeric offset is written as sign, hours and minutes and reads back`() throws {
        func two(_ value: Int) -> String { value < 10 ? "0\(value)" : "\(value)" }
        for minutes in -1439...1439 {
            let offset = try Offset(seconds: minutes * 60)
            let text = (minutes < 0 ? "-" : "+") + two(abs(minutes) / 60) + ":" + two(abs(minutes) % 60)
            #expect(offset.seconds == minutes * 60)
            #expect(offset.description == text)
            #expect(try Offset(text) == offset)
        }
    }

    @Test
    func `each refusal of an offset says what is wrong`() {
        #expect(Offset.Error.empty.description == "Offset cannot be empty")
        #expect(Offset.Error.invalidFormat("+5").description == "Invalid offset format: '+5'")
        #expect(Offset.Error.offsetOutOfRange(86_400).description == "Offset 86400 seconds is out of range (±23:59)")
        #expect(Offset.Error.notWholeMinutes(30).description == "Offset 30 seconds is not a whole number of minutes")
    }
}
