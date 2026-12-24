#if RFC_5322
    import Calendar_Gregorian
    import IETF_RFC_3339
    import IETF_RFC_5322
    import Testing
    import Time

    @testable import IETF_RFC_3339_RFC_5322

    @Suite
    struct `IETF.RFC.3339.DateTime+IETF.RFC.5322 Tests` {
        @Test
        func `a leap second becomes the second after it in RFC 5322`() throws {
            let leap = try IETF.RFC.`3339`.DateTime("1990-12-31T15:59:60-08:00")
            let next = try IETF.RFC.`3339`.DateTime("1990-12-31T16:00:00-08:00")

            #expect(IETF.RFC.`5322`.DateTime(leap) == IETF.RFC.`5322`.DateTime(next))
        }

        @Test
        func `convert RFC3339 To RFC5322`() throws {
            let time = try Calendar.Gregorian.Moment(year: 2024, month: 1, day: 15, hour: 12, minute: 30, second: 45)
            let rfc3339 = IETF.RFC.`3339`.DateTime(time: time, offset: .utc)

            let rfc5322 = IETF.RFC.`5322`.DateTime(rfc3339)

            #expect(rfc5322.secondsSinceEpoch == time.seconds)
            #expect(rfc5322.timezoneOffsetSeconds == 0)
        }

        @Test
        func `convert RFC3339 To RFC5322 Loses Sub Second Precision`() throws {
            let time = try Calendar.Gregorian.Moment(
                year: 2024,
                month: 1,
                day: 15,
                hour: 12,
                minute: 30,
                second: 45,
                millisecond: 999,
                microsecond: 999,
                nanosecond: 999
            )
            let rfc3339 = IETF.RFC.`3339`.DateTime(time: time, offset: .utc)

            let rfc5322 = IETF.RFC.`5322`.DateTime(rfc3339)

            #expect(rfc5322.secondsSinceEpoch == time.seconds)
        }

        @Test
        func `convert RFC5322 To RFC3339`() throws {
            let rfc5322 = IETF.RFC.`5322`.DateTime(
                secondsSinceEpoch: 1_705_324_245,
                timezoneOffsetSeconds: 0
            )

            let rfc3339 = IETF.RFC.`3339`.DateTime(rfc5322)

            #expect(rfc3339.time.seconds == 1_705_324_245)
            #expect(rfc3339.offset == .utc)
            #expect(rfc3339.time.totalNanoseconds == 0)
        }

        @Test
        func `convert RFC5322 With Timezone To RFC3339`() throws {
            let rfc5322 = IETF.RFC.`5322`.DateTime(
                secondsSinceEpoch: 1_705_324_245,
                timezoneOffsetSeconds: -18000
            )

            let rfc3339 = IETF.RFC.`3339`.DateTime(rfc5322)

            #expect(rfc3339.offset.seconds == -18000)
        }

        @Test
        func `round Trip RFC5322 To RFC3339`() throws {
            let original = IETF.RFC.`5322`.DateTime(
                secondsSinceEpoch: 1_705_324_245,
                timezoneOffsetSeconds: 3600
            )

            let rfc3339 = IETF.RFC.`3339`.DateTime(original)
            let restored = IETF.RFC.`5322`.DateTime(rfc3339)

            #expect(restored.secondsSinceEpoch == original.secondsSinceEpoch)
            #expect(restored.timezoneOffsetSeconds == original.timezoneOffsetSeconds)
        }

        @Test
        func `unknown Local Offset Becomes Zero In RFC 5322`() throws {
            let time = try Calendar.Gregorian.Moment(year: 2024, month: 1, day: 15, hour: 12, minute: 0, second: 0)
            let rfc3339 = IETF.RFC.`3339`.DateTime(time: time, offset: .unknownLocalOffset)

            let rfc5322 = IETF.RFC.`5322`.DateTime(rfc3339)
            #expect(rfc5322.timezoneOffsetSeconds == 0)
        }
    }
#endif
