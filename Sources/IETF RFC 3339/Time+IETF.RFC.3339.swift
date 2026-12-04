import Binary
public import Calendar
public import Calendar_Gregorian

extension IETF.RFC.`3339` {

    public struct TimeWrapper {
        public let value: Calendar.Gregorian.DateTime

        internal init(_ value: Calendar.Gregorian.DateTime) {
            self.value = value
        }
    }
}

extension Calendar::DateTime where Date == Calendar.Gregorian.Date {

    public var rfc3339: IETF.RFC.`3339`.TimeWrapper {
        IETF.RFC.`3339`.TimeWrapper(self)
    }
}

extension IETF.RFC.`3339`.TimeWrapper {

    public func format(offset: IETF.RFC.`3339`.Offset = .utc, precision: Cardinal? = nil) -> String {
        let dateTime = IETF.RFC.`3339`.DateTime(time: value, offset: offset, precision: precision)
        return dateTime.description
    }

    @available(
        *,
        deprecated,
        message: "rewrite: format(offset: $0, precision: $1.map(UInt.init(clamping:)).map(Cardinal.init))"
    )
    @_disfavoredOverload
    public func format(offset: IETF.RFC.`3339`.Offset = .utc, precision: Int? = nil) -> String {
        format(offset: offset, precision: precision.map(UInt.init(clamping:)).map(Cardinal.init))
    }
}
