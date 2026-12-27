import IETF_RFC_3339
import Testing
import Time

extension `IETF.RFC.3339.DateTime Tests`.Test {
    @Suite
    struct `From an instant` {
        @Test
        func `Section 5.8 instant is written at its local time`() throws {
            let instant = Time.Instant(secondsSinceUnixEpoch: 851_042_397)
            let offset = try IETF.RFC.`3339`.Offset(seconds: -8 * 3600)

            #expect(try IETF.RFC.`3339`.DateTime(instant).description == "1996-12-20T00:39:57Z")
            #expect(try IETF.RFC.`3339`.DateTime(instant, offset: offset).description == "1996-12-19T16:39:57-08:00")
        }

        @Test
        func `Precision writes the fraction of the instant`() throws {
            let instant = try Time.Instant(secondsSinceUnixEpoch: -1, nanosecondFraction: 250_000_000)

            #expect(try IETF.RFC.`3339`.DateTime(instant, precision: 3).description == "1969-12-31T23:59:59.250Z")
        }

        @Test(arguments: [
            (-62_167_219_200, "0000-01-01T00:00:00Z"),
            (-62_135_596_801, "0000-12-31T23:59:59Z"),
            (253_370_764_800, "9999-01-01T00:00:00Z"),
            (253_402_300_799, "9999-12-31T23:59:59Z"),
        ])
        func `First and last seconds of the years 0 and 9999 are written`(seconds: Int64, text: String) throws {
            let instant = Time.Instant(secondsSinceUnixEpoch: seconds)

            #expect(try IETF.RFC.`3339`.DateTime(instant).description == text)
        }

        @Test(arguments: [Int64.min, -62_167_219_201, 253_402_300_800, Int64.max])
        func `An instant outside the years 0 to 9999 is refused`(seconds: Int64) throws {
            let instant = Time.Instant(secondsSinceUnixEpoch: seconds)

            #expect(throws: IETF.RFC.`3339`.DateTime.Error.self) {
                try IETF.RFC.`3339`.DateTime(instant)
            }
        }

        @Test(arguments: [(-62_167_219_200, -60), (253_402_300_799, 60)])
        func `An offset alone moves the year over the edge`(seconds: Int64, offsetSeconds: Int) throws {
            let instant = Time.Instant(secondsSinceUnixEpoch: seconds)
            let offset = try IETF.RFC.`3339`.Offset(seconds: offsetSeconds)

            #expect(throws: IETF.RFC.`3339`.DateTime.Error.self) {
                try IETF.RFC.`3339`.DateTime(instant, offset: offset)
            }
        }

        @Test(arguments: [
            ("0000-01-01T00:00:00+23:59", -62_167_305_540), ("0000-01-01T00:00:00-23:59", -62_167_132_860),
            ("9999-12-31T23:59:59+23:59", 253_402_214_459), ("9999-12-31T23:59:59-23:59", 253_402_387_139),
        ])
        func `the first and last local times have their instant at the largest offsets`(text: String, seconds: Int64) throws {
            let value = try IETF.RFC.`3339`.DateTime(text)
            #expect(Time.Instant(value).seconds == seconds)
            #expect(try IETF.RFC.`3339`.DateTime(Time.Instant(value), offset: value.offset) == value)
        }
    }
}
