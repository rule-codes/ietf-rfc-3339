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

        public init(_ iso8601: ISO.`8601`.`1`.DateTime) throws(Error) {
            guard iso8601.offset != .utc else {
                try self.init(iso8601.instant)
                return
            }
            let offset: IETF.RFC.`3339`.Offset
            do throws(IETF.RFC.`3339`.Offset.Error) {
                offset = try IETF.RFC.`3339`.Offset(seconds: iso8601.offset.seconds)
            } catch {
                throw .invalidOffset(error.description)
            }
            try self.init(iso8601.instant, offset: offset)
        }
    }
#endif
