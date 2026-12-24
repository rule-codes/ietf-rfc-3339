extension IETF.RFC.`3339`.DateTime {

    public enum Error: Swift::Error, Equatable {

        case invalidFormat(_ value: String)

        case invalidYear(_ value: String)

        case invalidMonth(_ value: String)

        case invalidDay(_ value: String)

        case invalidHour(_ value: String)

        case invalidMinute(_ value: String)

        case invalidSecond(_ value: String)

        case invalidFraction(_ value: String)

        case invalidOffset(_ value: String)

        case misplacedLeapSecond(_ value: String)
    }
}

extension IETF.RFC.`3339`.DateTime.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .invalidFormat(let value):
            return Self.message("Invalid RFC 3339 format: '", value, "'")

        case .invalidYear(let value):
            return Self.message("Invalid year: '", value, "'")

        case .invalidMonth(let value):
            return Self.message("Invalid month: '", value, "' (must be 01-12)")

        case .invalidDay(let value):
            return Self.message("Invalid day: '", value, "'")

        case .invalidHour(let value):
            return Self.message("Invalid hour: '", value, "' (must be 00-23)")

        case .invalidMinute(let value):
            return Self.message("Invalid minute: '", value, "' (must be 00-59)")

        case .invalidSecond(let value):
            return Self.message("Invalid second: '", value, "' (must be 00-60)")

        case .invalidFraction(let value):
            return Self.message("Invalid fractional seconds: '", value, "'")

        case .invalidOffset(let value):
            return Self.message("Invalid timezone offset: '", value, "'")

        case .misplacedLeapSecond(let value):
            return Self.message(
                "A leap second cannot stand here: '",
                value,
                "' (second 60 is read at 23:59:60 UTC on the last day of a month, without a date at 23:59:60 UTC, "
                    + "and in a partial-time, which has no offset, at minute 59)"
            )
        }
    }

    private static func message(_ head: String, _ value: String, _ tail: String) -> String {
        var text = String()
        text.reserveCapacity(head.utf8.count + value.utf8.count + tail.utf8.count)
        text += head
        text += value
        text += tail
        return text
    }
}

extension IETF.RFC.`3339`.DateTime.Error: Swift.Hashable {}
