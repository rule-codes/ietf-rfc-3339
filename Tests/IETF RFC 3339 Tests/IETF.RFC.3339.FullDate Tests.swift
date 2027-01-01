import IETF_RFC_3339
import Testing

@Suite
struct `IETF.RFC.3339.FullDate Tests` {

    @Test(.tags(.`rule date-fullyear`, .`rule full-date`, .`rule date-month`, .`rule date-mday`), arguments: ["0000-01-01", "2004-06-28", "2024-02-29", "9999-12-31"])
    func `a full-date reads and writes back`(text: String) throws {
        #expect(try IETF.RFC.`3339`.FullDate(text).description == text)
    }

    @Test(.tags(.`rule date-fullyear`, .`rule full-date`, .`rule date-month`, .`rule date-mday`), arguments: ["2004-6-28", "2004-06-31", "2023-02-29", "2004/06/28", "2004-06-28Z", ""])
    func `a text that is no full-date is refused`(text: String) {
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.self) {
            try IETF.RFC.`3339`.FullDate(text)
        }
    }

    @Test
    func `an earlier date compares lower`() throws {
        let earlier = try IETF.RFC.`3339`.FullDate("2004-06-28")
        let later = try IETF.RFC.`3339`.FullDate("2005-01-01")
        #expect(earlier < later)
    }
}

extension `IETF.RFC.3339.FullDate Tests` {

    @Test
    func `a full-date reads from bytes and writes to them`() throws {
        let bytes = [Byte](utf8: "1985-04-12")
        let value = try IETF.RFC.`3339`.FullDate(ascii: bytes)
        #expect(value.description == "1985-04-12")

        var written: [Byte] = []
        IETF.RFC.`3339`.FullDate.serialize(value, into: &written)
        #expect(written == bytes)
    }

    @Test(arguments: ["1985-4-12", "1985-04-12T"])
    func `a full-date of another shape or with a text after it is refused`(text: String) {
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.self) {
            try IETF.RFC.`3339`.FullDate(text)
        }
    }
}

extension `IETF.RFC.3339.FullDate Tests` {

    @Test(arguments: ["1985-04-12", "1996-12-19", "1937-01-01"])
    func `a full-date writes to ASCII codes and reads back from its raw value`(text: String) throws {
        let value = try IETF.RFC.`3339`.FullDate(text)

        var codes: [ASCII.Code] = []
        IETF.RFC.`3339`.FullDate.serialize(value, into: &codes)
        #expect(codes.map(\.byte) == [Byte](utf8: text))

        #expect(value.rawValue == text)
        #expect(IETF.RFC.`3339`.FullDate(rawValue: value.rawValue) == value)
    }

    @Test
    func `a raw value that is no full-date gives nothing`() {
        #expect(IETF.RFC.`3339`.FullDate(rawValue: "1990-02-31") == nil)
    }
}

extension `IETF.RFC.3339.FullDate Tests` {

    @Test(arguments: [-1, 10_000])
    func `a date outside the years 0 to 9999 is refused with its year`(year: Int) throws {
        let date = try Calendar.Gregorian.Moment(year: year, month: 1, day: 1, hour: 0, minute: 0, second: 0).date
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.invalidYear(year.description)) {
            try IETF.RFC.`3339`.FullDate(date)
        }
    }

    @Test
    func `a year that holds no digits is refused with the text`() {
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.invalidYear("20\u{E9}4-06-28")) {
            try IETF.RFC.`3339`.FullDate("20\u{E9}4-06-28")
        }
    }
}
