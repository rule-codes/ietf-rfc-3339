#if RFC_5322
    import Calendar
    import Calendar_Gregorian
    public import IETF_RFC_3339
    public import RFC_5322
    import Time

    extension IETF.RFC.`5322`.DateTime {

        public init(_ rfc3339: IETF.RFC.`3339`.DateTime) {
            self.init(
                secondsSinceEpoch: Int(Time.Instant(rfc3339).secondsSinceUnixEpoch),
                timezoneOffsetSeconds: rfc3339.offset.seconds
            )
        }
    }

    extension IETF.RFC.`3339`.DateTime {

        public init(_ rfc5322: IETF.RFC.`5322`.DateTime) {
            let offset: IETF.RFC.`3339`.Offset
            if rfc5322.timezoneOffsetSeconds == 0 {
                offset = .utc
            } else {

                do throws(IETF.RFC.`3339`.Offset.Error) {
                    offset = try IETF.RFC.`3339`.Offset(seconds: rfc5322.timezoneOffsetSeconds)
                } catch {
                    offset = .utc
                }
            }

            self.init(
                time: Calendar.Gregorian.DateTime(secondsSinceEpoch: rfc5322.secondsSinceEpoch + offset.seconds),
                offset: offset
            )
        }
    }
#endif
