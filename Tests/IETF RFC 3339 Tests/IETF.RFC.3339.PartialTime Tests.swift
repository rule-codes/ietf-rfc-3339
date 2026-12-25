import IETF_RFC_3339
import Testing

@Suite
struct `IETF.RFC.3339.PartialTime Tests` {

    @Test(arguments: ["23:20:50.52", "00:00:00", "23:59:59", "23:59:60", "09:59:60"])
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

    @Test(arguments: ["24:00:00", "23:20", "23:20:50Z", "23:20:50.", "1:20:50", "12:00:60", "23:20:61", ""])
    func `a text that is no partial-time is refused`(text: String) {
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.self) {
            try IETF.RFC.`3339`.PartialTime(text)
        }
    }

    @Test
    func `a second 60 with another minute than 59 is refused as a misplaced leap second`() {
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.misplacedLeapSecond("12:00:60")) {
            try IETF.RFC.`3339`.PartialTime("12:00:60")
        }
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
