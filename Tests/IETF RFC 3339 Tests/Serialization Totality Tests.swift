import Testing

@testable import IETF_RFC_3339

extension `IETF.RFC.3339.DateTime Tests`.Test {
    @Suite
    struct `Serialization Totality` {
        @Test(.tags(.`section 1`), arguments: [-1, 10_000, 12_345])
        func `A local year outside 0 to 9999 is refused`(year: Int) throws {
            let time = try Calendar.Gregorian.Moment(year: year, month: 1, day: 2, hour: 3, minute: 4, second: 5)

            #expect(throws: IETF.RFC.`3339`.DateTime.Error.invalidYear(year.description)) {
                try IETF.RFC.`3339`.DateTime(time: time, offset: .utc)
            }
        }

        @Test(.tags(.`section 1`, .`section 3`), arguments: [(0, "0000-01-02T03:04:05Z"), (9999, "9999-01-02T03:04:05Z")])
        func `The years 0 and 9999 are written and read back`(year: Int, text: String) throws {
            let time = try Calendar.Gregorian.Moment(year: year, month: 1, day: 2, hour: 3, minute: 4, second: 5)
            let wire = String(try IETF.RFC.`3339`.DateTime(time: time, offset: .utc))

            #expect(wire == text)
            #expect(try IETF.RFC.`3339`.DateTime(wire).time.year == time.year)
        }

        @Test(arguments: [-1, 10_000])
        func `A leap second outside the years 0 to 9999 is refused`(year: Int) throws {
            let second = try Calendar.Gregorian.Moment(year: year, month: 12, day: 31, hour: 23, minute: 59, second: 59)

            #expect(throws: IETF.RFC.`3339`.DateTime.Error.invalidYear(year.description)) {
                try IETF.RFC.`3339`.DateTime(leapSecondAfter: second)
            }
        }

        @Test
        func `The last leap second of the year 9999 is written`() throws {
            let second = try Calendar.Gregorian.Moment(year: 9999, month: 12, day: 31, hour: 23, minute: 59, second: 59)

            #expect(try IETF.RFC.`3339`.DateTime(leapSecondAfter: second).description == "9999-12-31T23:59:60Z")
        }

        @Test
        func `Precision above 9 clamps to nanosecond precision`() throws {
            let time = try Calendar.Gregorian.Moment(
                year: 2024,
                month: 11,
                day: 22,
                hour: 14,
                minute: 30,
                second: 0,
                millisecond: 123,
                microsecond: 456,
                nanosecond: 789
            )
            let dt = try IETF.RFC.`3339`.DateTime(time: time, offset: .utc, precision: 15)
            let wire = String(dt)
            #expect(wire == "2024-11-22T14:30:00.123456789Z")
            _ = try IETF.RFC.`3339`.DateTime(wire)
        }

    }
}
