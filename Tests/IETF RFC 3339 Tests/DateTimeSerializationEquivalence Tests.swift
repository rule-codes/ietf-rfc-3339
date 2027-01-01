import IETF_RFC_3339
import Testing

enum `IETF.RFC.3339.DateTime Tests` {}

extension `IETF.RFC.3339.DateTime Tests` {
    @Suite
    struct Test {

        @Test
        func `ASCII verb output equals Binary witness output`() throws {

            let time = try Calendar.Gregorian.Moment(
                year: 2024,
                month: 11,
                day: 22,
                hour: 14,
                minute: 30,
                second: 5,
                millisecond: 123,
                microsecond: 0,
                nanosecond: 0
            )
            let dateTime = try IETF.RFC.`3339`.DateTime(
                time: time,
                offset: try .init(seconds: 19800)
            )

            let viaASCII: [Byte] = dateTime.serialized

            var viaBinary: [Byte] = []
            IETF.RFC.`3339`.DateTime.serialize(dateTime, into: &viaBinary)

            #expect(viaASCII == viaBinary)
        }

        @Test(.tags(.`section 5.6`, .`rule date-time`))
        func `ASCII verb output equals Binary witness output with explicit precision`() throws {

            let time = try Calendar.Gregorian.Moment(
                year: 2024,
                month: 1,
                day: 1,
                hour: 0,
                minute: 0,
                second: 0,
                millisecond: 123,
                microsecond: 456,
                nanosecond: 0
            )
            let dateTime = try IETF.RFC.`3339`.DateTime(
                time: time,
                offset: try .init(seconds: -28800),
                precision: 6
            )

            let viaASCII: [Byte] = dateTime.serialized

            var viaBinary: [Byte] = []
            IETF.RFC.`3339`.DateTime.serialize(dateTime, into: &viaBinary)

            #expect(viaASCII == viaBinary)
        }
    }
}
