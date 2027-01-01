import IETF_RFC_3339
import Testing

@Suite
struct `IETF.RFC.3339 Tests` {
    typealias Offset = IETF.RFC.`3339`.Offset
    typealias DateTime = IETF.RFC.`3339`.DateTime

    static func instant(_ text: String) throws -> Time.Instant {
        Time.Instant(try DateTime(text))
    }

    @Test(.tags(.`section 4.3`), arguments: [("Z", false), ("-00:00", false), ("+00:00", true), ("+00:01", true), ("-08:00", true)])
    func `only Z and -00:00 leave the local offset unknown`(text: String, isKnown: Bool) throws {
        #expect(try Offset(text).isLocalOffsetKnown == isKnown)
    }

    @Test(.tags(.`section 4.3`), arguments: ["Z", "-00:00", "+00:00", "+00:20", "-04:00"])
    func `an offset is written as it was read`(text: String) throws {
        let stamp = "2024-01-01T00:00:00" + text
        #expect(try String(DateTime(stamp)) == stamp)
    }

    @Test(.tags(.`rule time-numoffset`, .`rule time-offset`))
    func `Z is what UTC writes and what a date and time has when none is given`() throws {
        let moment = try Calendar.Gregorian.Moment(year: 2024, month: 1, day: 1, hour: 0, minute: 0, second: 0)
        #expect(Offset.utc.description == "Z")
        #expect(try DateTime(time: moment).offset == .utc)
        #expect(try Offset(seconds: 0).description == "+00:00")
    }

    @Test(.tags(.`section 4.2`), arguments: [1, -30, 1172, -1172, 86_339])
    func `an offset that is not a whole number of minutes is refused`(seconds: Int) {
        #expect(throws: Offset.Error.notWholeMinutes(seconds)) { try Offset(seconds: seconds) }
        #expect(Offset.Error.notWholeMinutes(seconds).description.contains("whole number of minutes"))
    }

    @Test(arguments: [86_400, -86_400, 100_000, -100_000])
    func `an offset past 23:59 is refused`(seconds: Int) {
        #expect(throws: Offset.Error.offsetOutOfRange(seconds)) { try Offset(seconds: seconds) }
    }

    @Test(.tags(.`section 5.8`))
    func `the section 5.8 examples are read with their instants`() throws {
        #expect(try Self.instant("1985-04-12T23:20:50.52Z").seconds == 482_196_050)
        #expect(try Self.instant("1996-12-19T16:39:57-08:00") == Self.instant("1996-12-20T00:39:57Z"))
        #expect(try Self.instant("1937-01-01T12:00:27.87+00:20") == Self.instant("1937-01-01T11:40:27.87Z"))
    }

    @Test(.tags(.`section 4.2`))
    func `the local time minus the offset is the UTC time`() throws {
        #expect(try Self.instant("2024-01-01T18:50:00-04:00") == Self.instant("2024-01-01T22:50:00Z"))
    }

    @Test(.tags(.`section 5.7`, .`rule date-month`, .`rule date-mday`), arguments: [1900, 2000, 2023, 2024])
    func `the last day of every month is read and the day after it refused`(year: Int) throws {
        let february = year == 2000 || year == 2024 ? 29 : 28
        let lengths = [31, february, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
        for (index, last) in lengths.enumerated() {
            let prefix = "\(year)-" + (index < 9 ? "0" : "") + "\(index + 1)-"
            #expect(try Int(DateTime(prefix + "\(last)T00:00:00Z").time.day) == last)
            #expect(throws: DateTime.Error.invalidDay("\(last + 1) for month \(index + 1), year \(year)")) {
                try DateTime(prefix + "\(last + 1)T00:00:00Z")
            }
        }
    }

    @Test(.tags(.`section 5.7`, .`rule date-month`, .`rule date-mday`, .`rule time-hour`, .`rule time-minute`, .`rule time-second`))
    func `an hour, a minute or a month out of range is refused`() {
        #expect(throws: DateTime.Error.invalidHour("24")) { try DateTime("2024-01-01T24:00:00Z") }
        #expect(throws: DateTime.Error.invalidMinute("60")) { try DateTime("2024-01-01T00:60:00Z") }
        #expect(throws: DateTime.Error.invalidMonth("0")) { try DateTime("2024-00-01T00:00:00Z") }
        #expect(throws: DateTime.Error.invalidMonth("13")) { try DateTime("2024-13-01T00:00:00Z") }
    }

    @Test(.tags(.`section 5.6`, .`rule date-time`), arguments: ["2024-01-01T00:00:00.Z", "2024-01-01T00:00:00,5Z", "2024-01-01T00:00:00+0530"])
    func `what section 5.6 does not allow is refused`(text: String) {
        #expect(throws: DateTime.Error.self) { try DateTime(text) }
    }

    @Test(.tags(.`section 3`, .`rule date-fullyear`, .`rule full-date`), arguments: ["96-12-19T16:39:57-08:00", "996-12-19T16:39:57-08:00"])
    func `a year of two or three digits is refused`(text: String) {
        #expect {
            try DateTime(text)
        } throws: { error in
            guard case .invalidYear = error as? DateTime.Error else { return false }
            return true
        }
    }

    @Test(.tags(.`section 5.1`), arguments: ["Z", "+00:00", "-04:00", "+05:30"])
    func `texts with one offset and one number of fraction digits sort as their instants do`(offset: String) throws {
        let texts = [
            "2024-01-01T00:00:00.10", "1999-12-31T23:59:59.99", "2024-01-01T00:00:00.09", "2024-10-01T00:00:00.00",
            "2024-09-30T23:00:00.00", "0999-01-01T00:00:00.00", "2024-01-01T00:00:01.00",
        ].map { $0 + offset }
        let byInstant = try texts.map { (text: $0, instant: try Self.instant($0)) }.sorted { $0.instant < $1.instant }
        #expect(texts.sorted() == byInstant.map(\.text))
    }

    @Test(.tags(.`section 5.1`), arguments: [0, 19_800, -14_400])
    func `what is written with one offset and one precision sorts as its instants do`(offset: Int) throws {
        let instants = try [
            "2024-01-01T00:00:00.1Z", "1999-12-31T23:59:59.99Z", "2024-01-01T00:00:00Z", "2024-01-01T00:00:00.09Z",
            "2024-10-01T00:00:00Z", "0999-01-01T00:00:00Z",
        ].map(Self.instant)
        let write = { (instant: Time.Instant) in
            try DateTime(instant, offset: Offset(seconds: offset), precision: 2).description
        }
        #expect(try instants.map(write).sorted() == instants.sorted().map(write))
    }
}
