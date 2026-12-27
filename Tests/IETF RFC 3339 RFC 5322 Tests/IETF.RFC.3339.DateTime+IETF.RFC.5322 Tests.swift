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
        func `a leap second stays one in RFC 5322 and back`() throws {
            let leap = try IETF.RFC.`3339`.DateTime("1990-12-31T15:59:60-08:00")

            let rfc5322 = try IETF.RFC.`5322`.DateTime(leap)

            #expect(rfc5322.isLeapSecond)
            #expect(rfc5322.description == "Mon, 31 Dec 1990 15:59:60 -0800")
            #expect(try IETF.RFC.`3339`.DateTime(rfc5322) == leap)
        }

        @Test
        func `convert RFC3339 To RFC5322`() throws {
            let time = try Calendar.Gregorian.Moment(year: 2024, month: 1, day: 15, hour: 12, minute: 30, second: 45)
            let rfc3339 = try IETF.RFC.`3339`.DateTime(time: time, offset: .utc)

            let rfc5322 = try IETF.RFC.`5322`.DateTime(rfc3339)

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
            let rfc3339 = try IETF.RFC.`3339`.DateTime(time: time, offset: .utc)

            let rfc5322 = try IETF.RFC.`5322`.DateTime(rfc3339)

            #expect(rfc5322.secondsSinceEpoch == time.seconds)
        }

        @Test
        func `An RFC 5322 year above 9999 is refused`() throws {
            let rfc5322 = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 253_402_300_800, timezoneOffsetSeconds: 0)

            #expect(throws: IETF.RFC.`3339`.DateTime.Error.invalidYear("10000")) {
                try IETF.RFC.`3339`.DateTime(rfc5322)
            }
        }

        @Test(arguments: [
            (Int64.max, Int64(86_340), "292277026596"),
            (Int64.max, -86_340, "292277026596"),
            (Int64.min, -86_340, "-292277022657"),
        ])
        func `An RFC 5322 date at the edge of its seconds is refused with its year`(
            seconds: Int64,
            offset: Int64,
            year: String
        ) throws {
            let rfc5322 = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: seconds, timezoneOffsetSeconds: offset)

            #expect(throws: IETF.RFC.`3339`.DateTime.Error.invalidYear(year)) {
                try IETF.RFC.`3339`.DateTime(rfc5322)
            }
        }

        @Test
        func `convert RFC5322 To RFC3339`() throws {
            let rfc5322 = IETF.RFC.`5322`.DateTime(
                secondsSinceEpoch: 1_705_324_245,
                timezoneOffsetSeconds: 0
            )

            let rfc3339 = try IETF.RFC.`3339`.DateTime(rfc5322)

            #expect(rfc3339.time.seconds == 1_705_324_245)
            #expect(rfc3339.offset.isLocalOffsetKnown)
            #expect(rfc3339.offset.seconds == 0)
            #expect(rfc3339.time.totalNanoseconds == 0)
        }

        @Test(arguments: [Int64(30), 86_400])
        func `an offset that RFC 3339 cannot write gives the same instant in UTC`(offset: Int64) throws {
            let rfc5322 = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_705_324_245, timezoneOffsetSeconds: offset)

            let rfc3339 = try IETF.RFC.`3339`.DateTime(rfc5322)

            #expect(rfc3339.offset == .utc)
            #expect(Time.Instant(rfc3339).seconds == 1_705_324_245)
        }

        @Test
        func `convert RFC5322 With Timezone To RFC3339`() throws {
            let rfc5322 = IETF.RFC.`5322`.DateTime(
                secondsSinceEpoch: 1_705_324_245,
                timezoneOffsetSeconds: -18000
            )

            let rfc3339 = try IETF.RFC.`3339`.DateTime(rfc5322)

            #expect(rfc3339.offset.seconds == -18000)
        }

        @Test
        func `round Trip RFC5322 To RFC3339`() throws {
            let original = IETF.RFC.`5322`.DateTime(
                secondsSinceEpoch: 1_705_324_245,
                timezoneOffsetSeconds: 3600
            )

            let rfc3339 = try IETF.RFC.`3339`.DateTime(original)
            let restored = try IETF.RFC.`5322`.DateTime(rfc3339)

            #expect(restored.secondsSinceEpoch == original.secondsSinceEpoch)
            #expect(restored.timezoneOffsetSeconds == original.timezoneOffsetSeconds)
        }

        @Test
        func `an unknown local offset stays unknown both ways`() throws {
            let time = try Calendar.Gregorian.Moment(year: 2024, month: 1, day: 15, hour: 12, minute: 0, second: 0)
            let rfc3339 = try IETF.RFC.`3339`.DateTime(time: time, offset: .unknownLocalOffset)

            let rfc5322 = try IETF.RFC.`5322`.DateTime(rfc3339)
            #expect(rfc5322.timezoneOffsetSeconds == 0)
            #expect(rfc5322.isLocalOffsetKnown == false)
            #expect(try IETF.RFC.`3339`.DateTime(rfc5322).offset == .unknownLocalOffset)
        }
    }
#endif
