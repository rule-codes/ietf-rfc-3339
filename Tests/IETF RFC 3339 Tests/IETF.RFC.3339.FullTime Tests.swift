import IETF_RFC_3339
import Testing

@Suite
struct `IETF.RFC.3339.FullTime Tests` {

    @Test(
        .tags(.`rule full-time`),
        arguments: [
            "16:39:57-08:00", "12:00:27.87+00:20", "23:20:50.52Z", "23:59:60Z", "15:59:60-08:00", "00:19:60+00:20",
        ]
    )
    func `a full-time reads and writes back`(text: String) throws {
        let value = try IETF.RFC.`3339`.FullTime(text)
        #expect(value.description == text)
        #expect(try IETF.RFC.`3339`.FullTime(ascii: [Byte](utf8: text)) == value)

        var bytes: [Byte] = []
        IETF.RFC.`3339`.FullTime.serialize(value, into: &bytes)
        #expect(bytes == [Byte](utf8: text))
    }

    @Test(.tags(.`rule full-time`), arguments: ["24:00:00Z", "23:20Z", "23:20:50", "23:20:50Zx", "23:20:50+24:00", "15:59:60Z"])
    func `a text that is no full-time is refused`(text: String) {
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.self) {
            try IETF.RFC.`3339`.FullTime(text)
        }
    }

    @Test(.tags(.`section 5.7`))
    func `a leap second stands only at 23:59:60 UTC`() throws {
        let time = try IETF.RFC.`3339`.PartialTime("23:59:59").time
        let leap = try IETF.RFC.`3339`.FullTime(leapSecondAfter: time)

        #expect(leap.description == "23:59:60Z")
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.misplacedLeapSecond("23:59:60+01:00")) {
            try IETF.RFC.`3339`.FullTime(leapSecondAfter: time, offset: .init(seconds: 3600))
        }
    }
}

extension `IETF.RFC.3339.FullTime Tests` {

    @Test(arguments: ["23:20:50.52Z", "16:39:57-08:00", "23:59:60Z", "12:00:27.87+00:20"])
    func `a full-time writes to ASCII codes and reads back from its raw value`(text: String) throws {
        let value = try IETF.RFC.`3339`.FullTime(text)

        var codes: [ASCII.Code] = []
        IETF.RFC.`3339`.FullTime.serialize(value, into: &codes)
        #expect(codes.map(\.byte) == [Byte](utf8: text))

        #expect(IETF.RFC.`3339`.FullTime(rawValue: value.rawValue) == value)
    }

    @Test
    func `a raw value that is no full-time gives nothing`() {
        #expect(IETF.RFC.`3339`.FullTime(rawValue: "12:00:27.87") == nil)
    }
}
