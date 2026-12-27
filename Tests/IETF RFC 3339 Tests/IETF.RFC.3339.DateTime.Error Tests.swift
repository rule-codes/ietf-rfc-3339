import IETF_RFC_3339
import Testing

@Suite
struct `IETF.RFC.3339.DateTime.Error Tests` {
    typealias DateTime = IETF.RFC.`3339`.DateTime

    @Test(arguments: ["", "2024-01-01T00:00:00"])
    func `a text shorter than the shortest date-time is refused with the text`(text: String) {
        #expect(throws: DateTime.Error.invalidFormat(text)) { try DateTime(text) }
        #expect(throws: DateTime.Error.invalidFormat(text)) { try DateTime(ascii: [Byte](utf8: text)) }
        #expect(DateTime(rawValue: text) == nil)
    }

    @Test
    func `a raw value that is long enough and no date-time gives nothing`() {
        #expect(DateTime(rawValue: "2024-13-01T00:00:00Z") == nil)
        #expect(DateTime(rawValue: "2024-12-01T00:00:00Z")?.rawValue == "2024-12-01T00:00:00Z")
    }

    @Test(arguments: [
        ("2024-01-01 00:00:00Z", DateTime.Error.invalidFormat("expected 'T' or 't'")),
        ("2024/01-01T00:00:00Z", .invalidFormat("expected '-'")),
        ("2024-01-01T00-00:00Z", .invalidFormat("expected ':'")),
        ("2024-1-001T00:00:00Z", .invalidFormat("expected two digits")),
        ("2024-01-01T00:00:00.Z", .invalidFraction("empty fraction")),
        ("2024-01-01T00:00:00.5", .invalidOffset("missing offset")),
        ("2024-01-01T00:00:00+0530", .invalidOffset("+0530")),
    ])
    func `each departure from the grammar is refused with its own error`(text: String, error: DateTime.Error) {
        #expect(throws: error) { try DateTime(text) }
    }

    @Test(arguments: [
        (DateTime.Error.invalidFormat("x"), "Invalid RFC 3339 format: 'x'"),
        (.invalidYear("x"), "Invalid year: 'x'"),
        (.invalidMonth("x"), "Invalid month: 'x' (must be 01-12)"),
        (.invalidDay("x"), "Invalid day: 'x'"),
        (.invalidHour("x"), "Invalid hour: 'x' (must be 00-23)"),
        (.invalidMinute("x"), "Invalid minute: 'x' (must be 00-59)"),
        (.invalidSecond("x"), "Invalid second: 'x' (must be 00-60)"),
        (.invalidFraction("x"), "Invalid fractional seconds: 'x'"),
        (.invalidOffset("x"), "Invalid timezone offset: 'x'"),
    ])
    func `each refusal says what is wrong and quotes the text`(error: DateTime.Error, text: String) {
        #expect(error.description == text)
    }

    @Test
    func `the refusal of an instant outside the years 0 to 9999 names its local second`() {
        let instant = Time.Instant(secondsSinceUnixEpoch: 253_402_300_800)
        let text = "253402300800 seconds from 1970-01-01T00:00:00 local time, outside the years 0000 to 9999"
        #expect(throws: DateTime.Error.invalidYear(text)) { try DateTime(instant) }
    }

    @Test
    func `the refusal of a misplaced leap second says where one can stand`() {
        let text = DateTime.Error.misplacedLeapSecond("x").description
        #expect(text.hasPrefix("A leap second cannot stand here: 'x' (second 60 is read at 23:59:60 UTC"))
        #expect(text.hasSuffix("at minute 59)"))
    }
}
