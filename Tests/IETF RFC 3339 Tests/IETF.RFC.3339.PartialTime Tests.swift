import IETF_RFC_3339
import Testing

@Suite
struct `IETF.RFC.3339.PartialTime Tests` {

    @Test(
        .tags(.`rule time-hour`, .`rule time-minute`, .`rule time-second`, .`rule partial-time`, .`rule time-secfrac`),
        arguments: ["23:20:50.52", "00:00:00", "23:59:59", "23:59:60", "09:59:60", "05:29:60", "12:00:60"]
    )
    func `a partial-time reads and writes back`(text: String) throws {
        let value = try IETF.RFC.`3339`.PartialTime(text)
        #expect(value.description == text)
        #expect(try IETF.RFC.`3339`.PartialTime(ascii: [Byte](utf8: text)) == value)

        var bytes: [Byte] = []
        IETF.RFC.`3339`.PartialTime.serialize(value, into: &bytes)
        #expect(bytes == [Byte](utf8: text))

        var codes: [ASCII.Code] = []
        IETF.RFC.`3339`.PartialTime.serialize(value, into: &codes)
        #expect(codes.map(\.byte) == [Byte](utf8: text))
    }

    @Test(
        .tags(.`rule time-hour`, .`rule time-minute`, .`rule time-second`, .`rule partial-time`, .`rule time-secfrac`),
        arguments: ["24:00:00", "23:20", "23:20:50Z", "23:20:50.", "1:20:50", "23:20:61", ""]
    )
    func `a text that is no partial-time is refused`(text: String) {
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.self) {
            try IETF.RFC.`3339`.PartialTime(text)
        }
    }

    @Test(.tags(.`rule partial-time`))
    func `a leap second of another offset is made after second 59 of any minute`() throws {
        let before = try IETF.RFC.`3339`.PartialTime("05:29:59")
        let leap = try IETF.RFC.`3339`.PartialTime(leapSecondAfter: before.time)

        #expect(leap.description == "05:29:60")
        #expect(leap == (try IETF.RFC.`3339`.PartialTime("05:29:60")))
    }

    @Test
    func `a leap second is made after second 59 of minute 59`() throws {
        let before = try IETF.RFC.`3339`.PartialTime("23:59:59")
        let leap = try IETF.RFC.`3339`.PartialTime(leapSecondAfter: before.time)

        #expect(leap.isLeapSecond)
        #expect(leap != before)
        #expect(leap.description == "23:59:60")
    }
}

extension `IETF.RFC.3339.PartialTime Tests` {

    @Test(arguments: ["23:20:50.52", "16:39:57", "12:00:27.87"])
    func `a partial-time reads back from its raw value`(text: String) throws {
        let value = try IETF.RFC.`3339`.PartialTime(text)
        #expect(IETF.RFC.`3339`.PartialTime(rawValue: value.rawValue) == value)
    }

    @Test
    func `a partial-time made from a time of day writes its fraction to the precision asked`() throws {
        let time = try IETF.RFC.`3339`.PartialTime("23:20:50.52").time

        #expect(IETF.RFC.`3339`.PartialTime(time).description == "23:20:50.52")
        #expect(IETF.RFC.`3339`.PartialTime(time, precision: 3).description == "23:20:50.520")
    }

    @Test
    func `a raw value that is no partial-time gives nothing`() {
        #expect(IETF.RFC.`3339`.PartialTime(rawValue: "23:20:50.52Z") == nil)
    }
}

extension `IETF.RFC.3339.PartialTime Tests` {

    @Test(arguments: [("23:20:58", "23:20:58"), ("23:59:58", "23:59:58"), ("12:00:00.5", "12:00:00.500")])
    func `a leap second cannot be made after another second than 59`(text: String, written: String) throws {
        let time = try IETF.RFC.`3339`.PartialTime(text).time
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.misplacedLeapSecond(written)) {
            try IETF.RFC.`3339`.PartialTime(leapSecondAfter: time, precision: text == written ? nil : 3)
        }
    }

    @Test(arguments: [
        ("00:00:00.000000001", 1), ("00:00:00.1", 100_000_000), ("00:00:00.012", 12_000_000),
        ("00:00:00.999999999", 999_999_999), ("00:00:00.00000999", 9_990),
    ])
    func `a fraction is read to the nanosecond and written without its last zeros`(text: String, nanoseconds: Int) throws {
        let value = try IETF.RFC.`3339`.PartialTime(text)
        #expect(value.time.totalNanoseconds == nanoseconds)
        #expect(value.description == text)
    }

    @Test(.tags(.`rule time-secfrac`))
    func `each precision from 0 to 9 writes that many digits, cut and not rounded`() throws {
        let time = try IETF.RFC.`3339`.PartialTime("09:08:07.987654321").time
        let digits = "987654321"
        #expect(IETF.RFC.`3339`.PartialTime(time, precision: 0).description == "09:08:07")
        for count in 1...9 {
            let written = IETF.RFC.`3339`.PartialTime(time, precision: Cardinal(UInt(count))).description
            #expect(written == "09:08:07." + digits.prefix(count))
        }
    }
}
