import Binary
public import Calendar
public import Calendar_Gregorian

extension IETF.RFC.`3339` {

    public struct TimeWrapper {
        public let value: Calendar.Gregorian.Moment

        internal init(_ value: Calendar.Gregorian.Moment) {
            self.value = value
        }
    }
}

extension Calendar.Moment where Date == Calendar.Gregorian.Date {

    public var rfc3339: IETF.RFC.`3339`.TimeWrapper {
        IETF.RFC.`3339`.TimeWrapper(self)
    }
}

extension IETF.RFC.`3339`.TimeWrapper {

    public func format(offset: IETF.RFC.`3339`.Offset = .utc, precision: Cardinal? = nil) -> String {
        let dateTime = IETF.RFC.`3339`.DateTime(time: value, offset: offset, precision: precision)
        return dateTime.description
    }
}

extension IETF.RFC.`3339`.TimeWrapper: Swift.Sendable {}
extension IETF.RFC.`3339`.TimeWrapper: Swift.Equatable {}
extension IETF.RFC.`3339`.TimeWrapper: Swift.Hashable {}
