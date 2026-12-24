public import Calendar
public import Calendar_Gregorian

extension IETF.RFC.`3339` {

    public struct FullDate: Hashable, Sendable {

        public let date: Calendar.Gregorian.Date

        public init(_ date: Calendar.Gregorian.Date) throws(DateTime.Error) {
            guard Self.yearDomain.contains(Int(date.year)) else {
                throw DateTime.Error.invalidYear(date.year.description)
            }
            self.date = date
        }

        public init(_ string: some StringProtocol) throws(DateTime.Error) {
            guard string.utf8.count == 10 else {
                throw DateTime.Error.invalidFormat(String(string))
            }
            var dateTime = String(string)
            dateTime += "T00:00:00Z"
            self.date = try DateTime(dateTime).time.date
        }
    }
}

extension IETF.RFC.`3339`.FullDate {

    private static var yearDomain: ClosedRange<Int> { 0...9999 }
}

extension IETF.RFC.`3339`.FullDate: CustomStringConvertible {
    public var description: String {
        let midnight = IETF.RFC.`3339`.DateTime(time: Calendar.Gregorian.Moment(date: date))
        return String(midnight.description.prefix(10))
    }
}

extension IETF.RFC.`3339`.FullDate: Comparable {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.date < rhs.date
    }
}
