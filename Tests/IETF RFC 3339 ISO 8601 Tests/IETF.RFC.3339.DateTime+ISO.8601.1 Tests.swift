#if ISO_8601
    import Calendar_Gregorian
    import IETF_RFC_3339
    import ISO_8601_1
    import Testing
    import Time

    @testable import IETF_RFC_3339_ISO_8601

    @Suite
    struct `IETF.RFC.3339.DateTime+ISO.8601 Tests` {
        @Test
        func `a leap second becomes the second after it in ISO 8601`() throws {
            let leap = try IETF.RFC.`3339`.DateTime("1990-12-31T23:59:60.5Z")
            let next = try IETF.RFC.`3339`.DateTime("1991-01-01T00:00:00.5Z")

            #expect(try ISO.`8601`.`1`.DateTime(leap) == ISO.`8601`.`1`.DateTime(next))
        }

        @Test
        func `the leap second that ends the year 9999 has no second after it in ISO 8601`() throws {
            let leap = try IETF.RFC.`3339`.DateTime("9999-12-31T23:59:60Z")

            #expect {
                try ISO.`8601`.`1`.DateTime(leap)
            } throws: { error in
                guard case .dateTime = error as? ISO.`8601`.`1`.DateTime.Conversion.Error else { return false }
                return true
            }
        }

        @Test
        func `convert RFC3339 To ISO8601`() throws {
            let time = try Calendar.Gregorian.Moment(
                year: 2024,
                month: 1,
                day: 15,
                hour: 12,
                minute: 30,
                second: 45,
                millisecond: 123,
                microsecond: 456,
                nanosecond: 789
            )
            let rfc3339 = try IETF.RFC.`3339`.DateTime(time: time, offset: .utc)

            let iso8601 = try ISO.`8601`.`1`.DateTime(rfc3339)

            #expect(
                iso8601
                    == (try ISO.`8601`.`1`.DateTime(
                        year: 2024,
                        month: 1,
                        day: 15,
                        hour: 12,
                        minute: 30,
                        second: 45,
                        nanoseconds: 123_456_789
                    ))
            )
            #expect(iso8601.offset.seconds == 0)
        }

        @Test
        func `convert RFC3339 With Timezone To ISO8601`() throws {
            let time = try Calendar.Gregorian.Moment(year: 2024, month: 1, day: 15, hour: 12, minute: 30, second: 0)
            let offset = try IETF.RFC.`3339`.Offset(seconds: 19800)
            let rfc3339 = try IETF.RFC.`3339`.DateTime(time: time, offset: offset)

            let iso8601 = try ISO.`8601`.`1`.DateTime(rfc3339)

            #expect(iso8601.offset.seconds == 19800)
        }

        @Test(arguments: [(0, 1, 1), (9999, 12, 31)])
        func `The first and last years of ISO 8601 are converted`(year: Int, month: Int, day: Int) throws {
            let iso8601 = try ISO.`8601`.`1`.DateTime(year: year, month: month, day: day)

            #expect(try Int(IETF.RFC.`3339`.DateTime(iso8601).time.year) == year)
        }

        @Test
        func `convert ISO8601 To RFC3339`() throws {
            let iso8601 = try ISO.`8601`.`1`.DateTime(
                year: 2024,
                month: 1,
                day: 15,
                hour: 12,
                minute: 30,
                second: 45,
                nanoseconds: 123_456_789,
                offset: ISO.`8601`.`1`.Timezone.Offset(seconds: 0)
            )

            let rfc3339 = try IETF.RFC.`3339`.DateTime(iso8601)

            #expect(
                rfc3339.time
                    == (try Calendar.Gregorian.Moment(
                        year: 2024,
                        month: 1,
                        day: 15,
                        hour: 12,
                        minute: 30,
                        second: 45,
                        millisecond: 123,
                        microsecond: 456,
                        nanosecond: 789
                    ))
            )
            #expect(rfc3339.offset == .utc)
        }

        @Test
        func `convert ISO8601 With Timezone To RFC3339`() throws {
            let iso8601 = try ISO.`8601`.`1`.DateTime(
                year: 2024,
                month: 1,
                day: 15,
                hour: 12,
                minute: 30,
                second: 0,
                nanoseconds: 0,
                offset: ISO.`8601`.`1`.Timezone.Offset(seconds: -18000)
            )

            let rfc3339 = try IETF.RFC.`3339`.DateTime(iso8601)

            #expect(rfc3339.offset.seconds == -18000)
        }

        @Test
        func `round Trip RFC3339 To ISO8601`() throws {
            let time = try Calendar.Gregorian.Moment(
                year: 2024,
                month: 1,
                day: 15,
                hour: 12,
                minute: 30,
                second: 45,
                millisecond: 500,
                microsecond: 0,
                nanosecond: 0
            )
            let offset = try IETF.RFC.`3339`.Offset(seconds: 3600)
            let original = try IETF.RFC.`3339`.DateTime(time: time, offset: offset)

            let iso8601 = try ISO.`8601`.`1`.DateTime(original)
            let restored = try IETF.RFC.`3339`.DateTime(iso8601)

            #expect(restored.time == original.time)
            #expect(restored.offset.seconds == original.offset.seconds)
        }

        @Test
        func `unknown Local Offset Handling`() throws {
            let time = try Calendar.Gregorian.Moment(year: 2024, month: 1, day: 15, hour: 12, minute: 0, second: 0)
            let rfc3339 = try IETF.RFC.`3339`.DateTime(time: time, offset: .unknownLocalOffset)

            let iso8601 = try ISO.`8601`.`1`.DateTime(rfc3339)
            #expect(iso8601.offset.seconds == 0)
        }
    }
#endif
