public import ASCII
public import Binary
public import Calendar
public import Calendar_Gregorian

extension IETF.RFC.`3339` {

    public struct DateTime {

        public let time: Calendar.Gregorian.Moment

        public let offset: Offset

        public let precision: Int?

        public let isLeapSecond: Bool

        private init(
            __unchecked: Void,
            time: Calendar.Gregorian.Moment,
            offset: Offset,
            precision: Int?,
            isLeapSecond: Bool
        ) {
            self.time = time
            self.offset = offset
            self.precision = precision
            self.isLeapSecond = isLeapSecond
        }

        public init(time: Calendar.Gregorian.Moment, offset: Offset = .utc, precision: Cardinal? = nil) {
            self.init(
                __unchecked: (),
                time: time,
                offset: offset,
                precision: precision.map { Int(bitPattern: Swift.min($0, 9)) },
                isLeapSecond: false
            )
        }

        public init(
            leapSecondAfter second: Calendar.Gregorian.Moment,
            offset: Offset = .utc,
            precision: Cardinal? = nil
        ) throws(Error) {
            guard let time = Self.momentAfterLeapSecond(following: second, offset: offset) else {
                let refused = Self(time: second, offset: offset, precision: precision)
                throw Error.misplacedLeapSecond(refused.description)
            }
            self.init(
                __unchecked: (),
                time: time,
                offset: offset,
                precision: precision.map { Int(bitPattern: Swift.min($0, 9)) },
                isLeapSecond: true
            )
        }
    }
}

extension IETF.RFC.`3339`.DateTime {

    private static func momentAfterLeapSecond(
        following second: Calendar.Gregorian.Moment,
        offset: IETF.RFC.`3339`.Offset
    ) -> Calendar.Gregorian.Moment? {
        let next = second.seconds + 1
        let utc = next - Int128(offset.seconds)
        guard utc % 86_400 == 0, Calendar.Gregorian.Moment(secondsSinceEpoch: Int(utc)).day == 1 else {
            return nil
        }
        return Calendar.Gregorian.Moment(
            Time.Instant(
                _unchecked: (),
                secondsSinceUnixEpoch: Int64(next),
                nanosecondFraction: Int32(second.totalNanoseconds)
            )
        )
    }
}

extension IETF.RFC.`3339`.DateTime: Hashable {}

extension IETF.RFC.`3339`.DateTime: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        writeMoment(of: value) { buffer.append($0) }
        IETF.RFC.`3339`.Offset.serialize(value.offset, into: &buffer)
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        writeMoment(of: value) { buffer.append($0.byte) }
        IETF.RFC.`3339`.Offset.serialize(value.offset, into: &buffer)
    }
}

extension IETF.RFC.`3339`.DateTime: ASCII.Parseable {

    public init(_ string: some StringProtocol) throws(Error) {
        guard string.utf8.count >= 20 else {
            throw Error.invalidFormat(String(string))
        }
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {

        guard bytes.count >= 20 else {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }

        let contiguous = bytes.withContiguousStorageIfAvailable { buffer in unsafe Codes(buffer) }
        guard let codes = contiguous ?? Codes(bytes) else {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }
        var index = 0

        let year = try Self.parseYear(codes, index: &index) { String(decoding: bytes.dropFirst($0), as: UTF8.self) }
        try Self.expect(codes, index: &index, code: ASCII.Code.hyphen)
        let month = try Self.parseMonth(codes, index: &index)
        try Self.expect(codes, index: &index, code: ASCII.Code.hyphen)
        let day = try Self.parseDay(codes, index: &index, month: month, year: year)

        try Self.expectEither(codes, index: &index, code1: ASCII.Code.T, code2: ASCII.Code.t)

        let hour = try Self.parseHour(codes, index: &index)
        try Self.expect(codes, index: &index, code: ASCII.Code.colon)
        let minute = try Self.parseMinute(codes, index: &index)
        try Self.expect(codes, index: &index, code: ASCII.Code.colon)
        let second = try Self.parseSecond(codes, index: &index)
        let isLeapSecond = second == 60

        var millisecond = 0
        var microsecond = 0
        var nanosecond = 0

        if index < codes.count && codes[index] == ASCII.Code.period {
            index += 1
            (millisecond, microsecond, nanosecond) = try Self.parseFraction(codes, index: &index)
        }

        let dropped = codes.dropped
        let offset = try Self.parseOffset(codes, index: &index) {
            String(decoding: bytes.dropFirst($0 + dropped), as: UTF8.self)
        }

        guard index == codes.count && !codes.isTruncated else {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }

        let time: Calendar.Gregorian.Moment
        do throws(Calendar.Gregorian.Moment.Error) {
            time = try Calendar.Gregorian.Moment(
                year: year,
                month: month,
                day: day,
                hour: hour,
                minute: minute,
                second: Swift.min(second, 59),
                millisecond: millisecond,
                microsecond: microsecond,
                nanosecond: nanosecond
            )
        } catch {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }

        guard isLeapSecond else {
            self.init(__unchecked: (), time: time, offset: offset, precision: nil, isLeapSecond: false)
            return
        }
        guard let following = Self.momentAfterLeapSecond(following: time, offset: offset) else {
            throw Error.misplacedLeapSecond(String(decoding: bytes, as: UTF8.self))
        }
        self.init(__unchecked: (), time: following, offset: offset, precision: nil, isLeapSecond: true)
    }
}

extension IETF.RFC.`3339`.DateTime: Swift::RawRepresentable {

    public var rawValue: String {
        text
    }

    public init?(rawValue: String) {
        guard rawValue.utf8.count >= 20 else {
            return nil
        }
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`3339`.DateTime: CustomStringConvertible {

    public var description: String {
        text
    }
}

extension Time.Instant {

    public init(_ dateTime: IETF.RFC.`3339`.DateTime) {
        self.init(
            _unchecked: (),
            secondsSinceUnixEpoch: Int64(dateTime.time.seconds - Int128(dateTime.offset.seconds)),
            nanosecondFraction: Int32(dateTime.time.totalNanoseconds)
        )
    }
}

extension IETF.RFC.`3339`.DateTime {

    private static var yearDomain: ClosedRange<Int> { 0...9999 }

    private static var longest: Int { 35 }

    private var text: String {
        var text = ""
        text.reserveCapacity(Self.longest)
        Self.writeMoment(of: self) { text.unicodeScalars.append(Unicode.Scalar($0.underlying)) }
        text += offset.description
        return text
    }

    private static func writeMoment(of value: Self, _ append: (ASCII.Code) -> Void) {
        let time =
            value.isLeapSecond
            ? Calendar.Gregorian.Moment(secondsSinceEpoch: Int(value.time.seconds) - 1)
            : value.time
        let year = min(max(Int(time.year), yearDomain.lowerBound), yearDomain.upperBound)

        write(year, width: 4, append)
        append(ASCII.Code.hyphen)
        write(Int(time.month), width: 2, append)
        append(ASCII.Code.hyphen)
        write(Int(time.day), width: 2, append)

        append(ASCII.Code.T)

        write(time.hour.value, width: 2, append)
        append(ASCII.Code.colon)
        write(time.minute.value, width: 2, append)
        append(ASCII.Code.colon)
        write(value.isLeapSecond ? 60 : Int(time.second.value), width: 2, append)

        var fraction = value.time.totalNanoseconds
        var width = 9
        if let precision = value.precision {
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
        write(fraction, width: width, append)
    }

    private static func write(_ value: Int, width: Int, _ append: (ASCII.Code) -> Void) {
        var divisor = 1
        var digits = 1
        while value / divisor >= 10 {
            divisor *= 10
            digits += 1
        }
        while digits < width {
            append(ASCII.Code.`0`)
            digits += 1
        }
        while divisor > 0 {
            append(ASCII.Code(unchecked: Byte(0x30 + UInt8(value / divisor % 10))))
            divisor /= 10
        }
    }
}

extension IETF.RFC.`3339`.DateTime {

    fileprivate struct Codes {
        private var storage = InlineArray<35, ASCII.Code>(repeating: ASCII.Code.Z)
        private(set) var count = 0
        private(set) var dropped = 0
        private(set) var isTruncated = false
        private var isInFraction = false
        private var fractionDigits = 0

        init?(_ bytes: some Swift::Sequence<Byte>) {
            for byte in bytes {
                do throws(ASCII.Code.Error) {
                    append(try ASCII.Code(byte))
                } catch {
                    return nil
                }
            }
        }
    }
}

extension IETF.RFC.`3339`.DateTime.Codes {

    private mutating func append(_ code: ASCII.Code) {
        if isInFraction {
            if code.isDigit {
                fractionDigits += 1
                guard fractionDigits <= 9 else {
                    dropped += 1
                    return
                }
            } else {
                isInFraction = false
            }
        } else if count == 19 && code == ASCII.Code.period {
            isInFraction = true
        }

        guard count < storage.count else {
            isTruncated = true
            return
        }
        storage[count] = code
        count += 1
    }

    subscript(index: Int) -> ASCII.Code {
        storage[index]
    }
}

extension IETF.RFC.`3339`.DateTime {

    private static func parseYear(
        _ codes: Codes,
        index: inout Int,
        rest: (Int) -> String
    ) throws(Error) -> Int {
        guard index + 4 <= codes.count else {
            throw Error.invalidYear(rest(index))
        }

        var year = 0
        for _ in 0..<4 {
            guard let digit = digitValue(codes[index]) else {
                throw Error.invalidYear(rest(index))
            }
            year = year * 10 + digit
            index += 1
        }

        return year
    }

    private static func parseMonth(_ codes: Codes, index: inout Int) throws(Error) -> Int {
        let month = try parseTwoDigits(codes, index: &index)
        guard month >= 1 && month <= 12 else {
            throw Error.invalidMonth("\(month)")
        }

        return month
    }

    private static func parseDay(
        _ codes: Codes,
        index: inout Int,
        month: Int,
        year: Int
    ) throws(Error) -> Int {
        let day = try parseTwoDigits(codes, index: &index)

        let y = Calendar.Gregorian.Year(year)
        let m: Calendar.Gregorian.Month
        do throws(Calendar.Gregorian.Month.Error) {
            m = try Calendar.Gregorian.Month(month)
        } catch {
            throw Error.invalidDay("\(day) for month \(month), year \(year)")
        }

        do throws(Calendar.Gregorian.Month.Day.Error) {
            _ = try Calendar.Gregorian.Month.Day(day, in: m, year: y)
        } catch {
            throw Error.invalidDay("\(day) for month \(month), year \(year)")
        }

        return day
    }

    private static func parseHour(_ codes: Codes, index: inout Int) throws(Error) -> Int {
        let hour = try parseTwoDigits(codes, index: &index)
        guard hour >= 0 && hour <= 23 else {
            throw Error.invalidHour("\(hour)")
        }

        return hour
    }

    private static func parseMinute(_ codes: Codes, index: inout Int) throws(Error) -> Int {
        let minute = try parseTwoDigits(codes, index: &index)
        guard minute >= 0 && minute <= 59 else {
            throw Error.invalidMinute("\(minute)")
        }

        return minute
    }

    private static func parseSecond(_ codes: Codes, index: inout Int) throws(Error) -> Int {
        let second = try parseTwoDigits(codes, index: &index)
        guard second >= 0 && second <= 60 else {
            throw Error.invalidSecond("\(second)")
        }

        return second
    }

    private static func parseFraction(
        _ codes: Codes,
        index: inout Int
    ) throws(Error) -> (Int, Int, Int) {
        var totalNanos = 0
        var digits = 0

        while index < codes.count, let digit = digitValue(codes[index]) {
            totalNanos = totalNanos * 10 + digit
            digits += 1
            index += 1
        }

        guard digits > 0 else {
            throw Error.invalidFraction("empty fraction")
        }

        for _ in digits..<9 {
            totalNanos *= 10
        }

        let millisecond = totalNanos / 1_000_000
        let microsecond = (totalNanos % 1_000_000) / 1_000
        let nanosecond = totalNanos % 1_000

        return (millisecond, microsecond, nanosecond)
    }

    private static func parseOffset(
        _ codes: Codes,
        index: inout Int,
        rest: (Int) -> String
    ) throws(Error) -> IETF.RFC.`3339`.Offset {
        guard index < codes.count else {
            throw Error.invalidOffset("missing offset")
        }

        if codes[index] == ASCII.Code.Z || codes[index] == ASCII.Code.z {
            index += 1
            return .utc
        }

        guard index + 6 <= codes.count else {
            throw Error.invalidOffset(rest(index))
        }

        let sign: Int
        if codes[index] == ASCII.Code.plus {
            sign = 1
        } else if codes[index] == ASCII.Code.hyphen {
            sign = -1
        } else {
            throw Error.invalidOffset("expected '+', '-', or 'Z'")
        }
        index += 1

        let offsetHour = try parseTwoDigits(codes, index: &index)
        try expect(codes, index: &index, code: ASCII.Code.colon)
        let offsetMinute = try parseTwoDigits(codes, index: &index)

        guard offsetHour >= 0 && offsetHour <= 23 else {
            throw Error.invalidOffset("hour out of range: \(offsetHour)")
        }
        guard offsetMinute >= 0 && offsetMinute <= 59 else {
            throw Error.invalidOffset("minute out of range: \(offsetMinute)")
        }

        let offsetSeconds = sign * (offsetHour * 3600 + offsetMinute * 60)

        if offsetSeconds == 0 && sign == -1 {
            return .unknownLocalOffset
        }

        do throws(IETF.RFC.`3339`.Offset.Error) {
            return try IETF.RFC.`3339`.Offset(seconds: offsetSeconds)
        } catch {
            throw Error.invalidOffset("offset out of range: \(offsetSeconds)")
        }
    }

    private static func parseTwoDigits(_ codes: Codes, index: inout Int) throws(Error) -> Int {
        guard index + 2 <= codes.count,
            let d1 = digitValue(codes[index]),
            let d2 = digitValue(codes[index + 1])
        else {
            throw Error.invalidFormat("expected two digits")
        }

        index += 2
        return d1 * 10 + d2
    }

    private static func digitValue(_ code: ASCII.Code) -> Int? {
        ASCII.Decimal.value(code).map(Int.init)
    }

    private static func expect(
        _ codes: Codes,
        index: inout Int,
        code expected: ASCII.Code
    ) throws(Error) {
        guard index < codes.count && codes[index] == expected else {
            throw Error.invalidFormat("expected '\(Character(UnicodeScalar(expected.underlying)))'")
        }
        index += 1
    }

    private static func expectEither(
        _ codes: Codes,
        index: inout Int,
        code1: ASCII.Code,
        code2: ASCII.Code
    ) throws(Error) {
        guard index < codes.count && (codes[index] == code1 || codes[index] == code2) else {
            throw Error.invalidFormat(
                "expected '\(Character(UnicodeScalar(code1.underlying)))' or '\(Character(UnicodeScalar(code2.underlying)))'"
            )
        }
        index += 1
    }
}
