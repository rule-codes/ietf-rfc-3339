import Testing
import Time

@testable import IETF_RFC_3339

extension `IETF.RFC.3339.DateTime Tests`.Test {
    @Suite
    struct `Leap Second Offset` {
        @Test(
            .tags(.`section 5.7`, .`section 5.8`),
            arguments: [
                "1990-12-31T23:59:60Z",
                "1990-12-31T15:59:60-08:00",
                "1991-01-01T00:59:60+01:00",
                "2015-07-01T08:59:60+09:00",
                "2015-06-30T23:59:60Z",
                "1993-03-31T23:59:60Z",
                "1993-09-30T23:59:60Z",
                "1990-12-31T23:59:60-00:00",
                "1990-12-31T23:59:60.5Z",
                "1990-12-31T23:59:60.123456789+00:00",
                "0000-01-01T00:59:60+01:00",
                "9999-12-31T23:59:60Z",
            ]
        )
        func `a leap second is read and written back as second 60`(input: String) throws {
            let dateTime = try IETF.RFC.`3339`.DateTime(input)

            #expect(dateTime.isLeapSecond)
            #expect(dateTime.description == input)
        }

        @Test(
            .tags(.`section 5.7`),
            arguments: [
                "1990-12-31T12:00:60Z",
                "1990-12-30T23:59:60Z",
                "1990-12-31T23:58:60Z",
                "1990-12-31T23:59:60+01:00",
                "1990-12-31T15:59:60Z",
                "1991-01-01T23:59:60Z",
            ]
        )
        func `a leap second is refused away from the end of a month in UTC`(input: String) {
            #expect(throws: IETF.RFC.`3339`.DateTime.Error.misplacedLeapSecond(input)) {
                _ = try IETF.RFC.`3339`.DateTime(input)
            }
        }

        @Test
        func `a leap second equals only another leap second`() throws {
            let leap = try IETF.RFC.`3339`.DateTime("1990-12-31T23:59:60Z")
            let again = try IETF.RFC.`3339`.DateTime("1990-12-31t23:59:60z")
            let next = try IETF.RFC.`3339`.DateTime("1991-01-01T00:00:00Z")
            let before = try IETF.RFC.`3339`.DateTime("1990-12-31T23:59:59Z")

            #expect(leap == again)
            #expect(leap != next)
            #expect(leap != before)
            #expect(!next.isLeapSecond)
        }

        @Test
        func `the instant of a leap second is the instant of the second after it`() throws {
            let next = Time.Instant(try IETF.RFC.`3339`.DateTime("1991-01-01T00:00:00Z"))

            for input in ["1990-12-31T23:59:60Z", "1990-12-31T15:59:60-08:00", "1991-01-01T00:59:60+01:00"] {
                #expect(Time.Instant(try IETF.RFC.`3339`.DateTime(input)) == next)
            }
            let fraction = Time.Instant(try IETF.RFC.`3339`.DateTime("1990-12-31T23:59:60.25Z"))
            #expect(fraction.seconds == next.seconds)
            #expect(fraction.nanoseconds == 250_000_000)
        }

        @Test
        func `a leap second is made from the second before it`() throws {
            let second = try Calendar.Gregorian.Moment(
                year: 1990,
                month: 12,
                day: 31,
                hour: 15,
                minute: 59,
                second: 59
            )
            let made = try IETF.RFC.`3339`.DateTime(leapSecondAfter: second, offset: try .init(seconds: -28_800))

            #expect(made.isLeapSecond)
            #expect(made.description == "1990-12-31T15:59:60-08:00")
            #expect(made == (try IETF.RFC.`3339`.DateTime("1990-12-31T15:59:60-08:00")))
        }

        @Test
        func `a leap second cannot be made at any other moment`() throws {
            let noon = try Calendar.Gregorian.Moment(year: 1990, month: 12, day: 31, hour: 12, minute: 0, second: 59)

            #expect(throws: IETF.RFC.`3339`.DateTime.Error.misplacedLeapSecond("1990-12-31T12:00:59Z")) {
                _ = try IETF.RFC.`3339`.DateTime(leapSecondAfter: noon)
            }
        }

        @Test
        func `Second 61 is an invalid second`() {
            #expect(throws: IETF.RFC.`3339`.DateTime.Error.invalidSecond("61")) {
                _ = try IETF.RFC.`3339`.DateTime("1990-12-31T23:59:61Z")
            }
        }
    }
}
