public import ASCII
public import Binary
public import Calendar
public import Calendar_Gregorian

extension IETF.RFC.`3339` {

    public struct FullDate: Hashable {

        public let date: Calendar.Gregorian.Date

        public init(_ date: Calendar.Gregorian.Date) throws(Error) {
            guard Self.yearDomain.contains(Int(date.year)) else {
                throw Error.invalidYear(date.year.description)
            }
            self.date = date
        }
    }
}

extension IETF.RFC.`3339`.FullDate: ASCII.Parseable {

    public typealias Error = IETF.RFC.`3339`.DateTime.Error

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`3339`.Reader(bytes)
        let date = try Self.read(&reader)
        guard reader.isAtEnd else {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }
        try self.init(date)
    }
}

extension IETF.RFC.`3339`.FullDate: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        write(value.date) { buffer.append($0) }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        write(value.date) { buffer.append($0.byte) }
    }
}

extension IETF.RFC.`3339`.FullDate: Swift::RawRepresentable {

    public var rawValue: String {
        description
    }

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`3339`.FullDate: CustomStringConvertible {
    public var description: String {
        var text = ""
        Self.write(date) { text.unicodeScalars.append(Unicode.Scalar($0.underlying)) }
        return text
    }
}

extension IETF.RFC.`3339`.FullDate: Comparable {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.date < rhs.date
    }
}

extension IETF.RFC.`3339`.FullDate {

    static var yearDomain: ClosedRange<Int> { 0...9999 }

    @inlinable
    static func read<Bytes>(
        _ reader: inout IETF.RFC.`3339`.Reader<Bytes>
    ) throws(Error) -> Calendar.Gregorian.Date {
        let start = reader
        guard let year = reader.number(digits: 4) else {
            throw Error.invalidYear(start.text)
        }
        try reader.expect(ASCII.Code.hyphen)
        let month = try Self.month(try reader.twoDigits())
        try reader.expect(ASCII.Code.hyphen)
        let day = try reader.twoDigits()
        return try gregorian(year: year, month: month, day: day)
    }

    @usableFromInline
    static func month(_ number: Int) throws(Error) -> Calendar.Gregorian.Month {
        do throws(Calendar.Gregorian.Month.Error) {
            return try Calendar.Gregorian.Month(number)
        } catch {
            throw Error.invalidMonth("\(number)")
        }
    }

    @usableFromInline
    static func gregorian(
        year: Int,
        month: Calendar.Gregorian.Month,
        day: Int
    ) throws(Error) -> Calendar.Gregorian.Date {
        do throws(Calendar.Gregorian.Month.Day.Error) {
            return try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(rawValue: year), month: month, day: day)
        } catch {
            throw Error.invalidDay("\(day) for month \(Int(month)), year \(year)")
        }
    }

    static func write(_ date: Calendar.Gregorian.Date, _ append: (ASCII.Code) -> Void) {
        IETF.RFC.`3339`.write(Int(date.year), width: 4, append)
        append(ASCII.Code.hyphen)
        IETF.RFC.`3339`.write(Int(date.month), width: 2, append)
        append(ASCII.Code.hyphen)
        IETF.RFC.`3339`.write(Int(date.day), width: 2, append)
    }
}
