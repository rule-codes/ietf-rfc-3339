#if RFC_5322
    import Calendar
    import Calendar_Gregorian
    public import IETF_RFC_3339
    public import IETF_RFC_5322
    import Time

    extension IETF.RFC.`5322`.DateTime {

        public init(_ rfc3339: IETF.RFC.`3339`.DateTime) throws(Error) {
            let instant = Time.Instant(rfc3339).seconds
            let offset = Int64(rfc3339.offset.seconds)
            let localOffset: IETF.RFC.`5322`.DateTime.LocalOffset =
                rfc3339.offset.isLocalOffsetKnown ? .known : .unknown
            guard rfc3339.isLeapSecond else {
                self.init(
                    secondsSinceEpoch: instant,
                    timezoneOffsetSeconds: offset,
                    localOffset: localOffset
                )
                return
            }
            let before = IETF.RFC.`5322`.DateTime(
                secondsSinceEpoch: instant &- 1,
                timezoneOffsetSeconds: offset,
                localOffset: localOffset
            )
            try self.init(leapSecondAfter: before)
        }
    }

    extension IETF.RFC.`3339`.DateTime {

        public init(_ rfc5322: IETF.RFC.`5322`.DateTime) throws(Error) {
            var offset: IETF.RFC.`3339`.Offset
            if !rfc5322.isLocalOffsetKnown {
                offset = .unknownLocalOffset
            } else {
                do throws(IETF.RFC.`3339`.Offset.Error) {
                    offset = try IETF.RFC.`3339`.Offset(seconds: rfc5322.timezoneOffsetSeconds)
                } catch {
                    offset = .utc
                }
            }

            let local = Int128(rfc5322.secondsSinceEpoch) &+ Int128(offset.seconds)
            guard rfc5322.isLeapSecond else {
                try self.init(time: Calendar.Gregorian.Moment(secondsSinceEpoch: Int64(clamping: local)), offset: offset)
                return
            }
            try self.init(
                leapSecondAfter: Calendar.Gregorian.Moment(secondsSinceEpoch: Int64(clamping: local &- 1)),
                offset: offset
            )
        }
    }
#endif
