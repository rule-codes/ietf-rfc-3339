public import ASCII
public import Binary
public import Calendar
public import Cardinal
@_spi(Internal) internal import Time

extension IETF.RFC.`3339` {

    public struct PartialTime: Hashable {

        public let time: Calendar.Day.Time

        public let precision: Int?

        public let isLeapSecond: Bool
    }
}

extension IETF.RFC.`3339`.PartialTime {

    public init(_ time: Calendar.Day.Time, precision: Cardinal? = nil) {
        self.init(time: time, precision: Self.digits(precision), isLeapSecond: false)
    }

    public init(leapSecondAfter second: Calendar.Day.Time, precision: Cardinal? = nil) throws(Error) {
        guard second.minute.value == 59, second.second.value == 59 else {
            throw Error.misplacedLeapSecond(Self(second, precision: precision).description)
        }
        self.init(time: second, precision: Self.digits(precision), isLeapSecond: true)
    }
}

extension IETF.RFC.`3339`.PartialTime: ASCII.Parseable {

    public typealias Error = IETF.RFC.`3339`.DateTime.Error

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`3339`.Reader(bytes)
        let value = try Self.read(&reader)
        guard reader.isAtEnd else {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }
        guard !value.isLeapSecond || value.time.minute.value == 59 else {
            throw Error.misplacedLeapSecond(String(decoding: bytes, as: UTF8.self))
        }
        self = value
    }
}

extension IETF.RFC.`3339`.PartialTime: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        value.write { buffer.append($0) }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        value.write { buffer.append($0.byte) }
    }
}

extension IETF.RFC.`3339`.PartialTime: Swift::RawRepresentable {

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

extension IETF.RFC.`3339`.PartialTime: CustomStringConvertible {

    public var description: String {
        var text = ""
        write { text.unicodeScalars.append(Unicode.Scalar($0.underlying)) }
        return text
    }
}

extension IETF.RFC.`3339`.PartialTime {

    static func digits(_ precision: Cardinal?) -> Int? {
        precision.map { Int(bitPattern: Swift.min($0, 9)) }
    }

    @inlinable
    static func read<Bytes>(
        _ reader: inout IETF.RFC.`3339`.Reader<Bytes>
    ) throws(Error) -> Self {
        let hour = try reader.twoDigits()
        guard hour <= 23 else {
            throw Error.invalidHour("\(hour)")
        }
        try reader.expect(ASCII.Code.colon)
        let minute = try reader.twoDigits()
        guard minute <= 59 else {
            throw Error.invalidMinute("\(minute)")
        }
        try reader.expect(ASCII.Code.colon)
        let second = try reader.twoDigits()
        guard second <= 60 else {
            throw Error.invalidSecond("\(second)")
        }

        var nanoseconds = 0
        if reader.take(ASCII.Code.period) {
            var digits = 0
            while let digit = reader.digit() {
                if digits < 9 {
                    nanoseconds = nanoseconds &* 10 &+ digit
                }
                digits += 1
            }
            guard digits > 0 else {
                throw Error.invalidFraction("empty fraction")
            }
            while digits < 9 {
                nanoseconds &*= 10
                digits += 1
            }
        }

        return reading(hour: hour, minute: minute, second: second, nanoseconds: nanoseconds)
    }

    @usableFromInline
    static func reading(hour: Int, minute: Int, second: Int, nanoseconds: Int) -> Self {
        let time = Calendar.Day.Time(
            hour: Time.Day.Hour(unchecked: Cardinal(UInt(bitPattern: hour))),
            minute: Time.Hour.Minute(unchecked: Cardinal(UInt(bitPattern: minute))),
            second: Time.Minute.Second(unchecked: Cardinal(UInt(bitPattern: Swift.min(second, 59)))),
            millisecond: Time.Second.Millisecond(unchecked: Cardinal(UInt(bitPattern: nanoseconds / 1_000_000))),
            microsecond: Time.Millisecond.Microsecond(unchecked: Cardinal(UInt(bitPattern: nanoseconds / 1_000 % 1_000))),
            nanosecond: Time.Microsecond.Nanosecond(unchecked: Cardinal(UInt(bitPattern: nanoseconds % 1_000)))
        )

        return Self(time: time, precision: nil, isLeapSecond: second == 60)
    }

    func write(_ append: (ASCII.Code) -> Void) {
        IETF.RFC.`3339`.write(time.hour.value, width: 2, append)
        append(ASCII.Code.colon)
        IETF.RFC.`3339`.write(time.minute.value, width: 2, append)
        append(ASCII.Code.colon)
        IETF.RFC.`3339`.write(isLeapSecond ? 60 : Int(time.second.value), width: 2, append)

        var fraction = time.totalNanoseconds
        var width = 9
        if let precision {
            guard precision > 0 && precision <= 9 else { return }
            for _ in precision..<9 {
                fraction /= 10
            }
            width = precision
        } else {
            guard fraction > 0 else { return }
            while fraction % 10 == 0 {
                fraction /= 10
                width -= 1
            }
        }

        append(ASCII.Code.period)
        IETF.RFC.`3339`.write(fraction, width: width, append)
    }
}
