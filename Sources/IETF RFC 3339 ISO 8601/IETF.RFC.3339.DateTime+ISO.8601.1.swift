#if ISO_8601
    import Calendar
    import Calendar_Gregorian
    public import ISO_8601_1
    public import IETF_RFC_3339
    import Time

    extension ISO.`8601`.`1`.DateTime {

        public init(_ rfc3339: IETF.RFC.`3339`.DateTime) throws(ISO.`8601`.`1`.DateTime.Conversion.Error) {
            let offset: ISO.`8601`.`1`.Timezone.Offset
            do throws(ISO.`8601`.`1`.Timezone.Offset.Error) {
                offset = try ISO.`8601`.`1`.Timezone.Offset(seconds: rfc3339.offset.seconds)
            } catch {
                throw .offset(error)
            }
            do throws(ISO.`8601`.`1`.DateTime.Error) {
                try self.init(Time::Time.Instant(rfc3339), offset: offset)
            } catch {
                throw .dateTime(error)
            }
        }
    }

    extension IETF.RFC.`3339`.DateTime {

        public init(_ iso8601: ISO.`8601`.`1`.DateTime) {
            let offset: IETF.RFC.`3339`.Offset
            if iso8601.offset.seconds == 0 {
                offset = .utc
            } else {

                do throws(IETF.RFC.`3339`.Offset.Error) {
                    offset = try IETF.RFC.`3339`.Offset(seconds: iso8601.offset.seconds)
                } catch {
                    offset = .utc
                }
            }

            let local = Time.Instant(
                _unchecked: (),
                secondsSinceUnixEpoch: iso8601.instant.seconds + Int64(offset.seconds),
                nanosecondFraction: iso8601.instant.nanoseconds
            )

            do throws(IETF.RFC.`3339`.DateTime.Error) {
                try self.init(time: Calendar.Gregorian.Moment(local), offset: offset)
            } catch {
                preconditionFailure("ISO 8601 holds only the years that RFC 3339 writes")
            }
        }
    }
#endif
