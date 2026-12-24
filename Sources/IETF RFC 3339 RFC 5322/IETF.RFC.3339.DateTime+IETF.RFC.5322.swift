#if RFC_5322
    import Calendar
    import Calendar_Gregorian
    public import IETF_RFC_3339
    public import IETF_RFC_5322
    import Time

    extension IETF.RFC.`5322`.DateTime {

        public init(_ rfc3339: IETF.RFC.`3339`.DateTime) {
            let instant = Int(Time.Instant(rfc3339).seconds)
            let offset = rfc3339.offset.seconds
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
                secondsSinceEpoch: instant - 1,
                timezoneOffsetSeconds: offset,
                localOffset: localOffset
            )
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                try self.init(leapSecondAfter: before)
            } catch {
                preconditionFailure("RFC 3339 holds a leap second only where RFC 5322 does")
            }
        }
    }

    extension IETF.RFC.`3339`.DateTime {

        public init(_ rfc5322: IETF.RFC.`5322`.DateTime) {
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

            if rfc5322.isLeapSecond {
                let before = Calendar.Gregorian.Moment(
                    secondsSinceEpoch: rfc5322.secondsSinceEpoch - 1 + offset.seconds
                )
                do throws(IETF.RFC.`3339`.DateTime.Error) {
                    try self.init(leapSecondAfter: before, offset: offset)
                    return
                } catch {
                    preconditionFailure("RFC 5322 holds a leap second only where RFC 3339 does")
                }
            }

            self.init(
                time: Calendar.Gregorian.Moment(secondsSinceEpoch: rfc5322.secondsSinceEpoch + offset.seconds),
                offset: offset
            )
        }
    }
#endif
