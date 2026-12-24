import Testing

@testable import IETF_RFC_3339

extension `IETF.RFC.3339.DateTime Tests`.Test {
    @Suite
    struct `Serialization Totality` {
        @Test
        func `Year above 9999 serializes to parseable output`() throws {
            let time = try Calendar.Gregorian.Moment(year: 12345, month: 1, day: 2, hour: 3, minute: 4, second: 5)
            let dt = IETF.RFC.`3339`.DateTime(time: time, offset: .utc)
            let wire = String(dt)
            let reparsed = try IETF.RFC.`3339`.DateTime(wire)
            #expect(wire == "9999-01-02T03:04:05Z")
            #expect(reparsed.time.year == 9999)
        }

        @Test
        func `Negative year serializes to parseable output`() throws {
            let time = try Calendar.Gregorian.Moment(year: -1, month: 1, day: 2, hour: 3, minute: 4, second: 5)
            let dt = IETF.RFC.`3339`.DateTime(time: time, offset: .utc)
            let wire = String(dt)
            let reparsed = try IETF.RFC.`3339`.DateTime(wire)
            #expect(wire == "0000-01-02T03:04:05Z")
            #expect(reparsed.time.year == 0)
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
            let dt = IETF.RFC.`3339`.DateTime(time: time, offset: .utc, precision: 15)
            let wire = String(dt)
            #expect(wire == "2024-11-22T14:30:00.123456789Z")
            _ = try IETF.RFC.`3339`.DateTime(wire)
        }

    }
}
