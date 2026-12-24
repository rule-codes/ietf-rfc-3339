extension IETF.RFC.`3339`.Offset {

    public enum Error: Swift::Error, Equatable {

        case empty

        case invalidFormat(_ value: String)

        case offsetOutOfRange(_ seconds: Int)

        case notWholeMinutes(_ seconds: Int)
    }
}

extension IETF.RFC.`3339`.Offset.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "Offset cannot be empty"

        case .invalidFormat(let value):
            return "Invalid offset format: '\(value)'"

        case .offsetOutOfRange(let seconds):
            return "Offset \(seconds) seconds is out of range (±23:59)"

        case .notWholeMinutes(let seconds):
            return "Offset \(seconds) seconds is not a whole number of minutes"
        }
    }
}

extension IETF.RFC.`3339`.Offset.Error: Swift.Hashable {}
