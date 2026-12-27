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

        @usableFromInline
        internal init(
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

        public init(time: Calendar.Gregorian.Moment, offset: Offset = .utc, precision: Cardinal? = nil) throws(Error) {
            guard IETF.RFC.`3339`.FullDate.yearDomain.contains(Int(time.year)) else {
                throw Error.invalidYear(time.year.description)
            }
            self.init(
                __unchecked: (),
                time: time,
                offset: offset,
                precision: IETF.RFC.`3339`.PartialTime.digits(precision),
                isLeapSecond: false
            )
        }

        public init(_ instant: Time.Instant, offset: Offset = .utc, precision: Cardinal? = nil) throws(Error) {
            let local = Int128(instant.seconds) + Int128(offset.seconds)
            guard Self.writableSeconds.contains(local) else {
                throw Error.invalidYear(Self.outOfYears(local))
            }
            try self.init(
                time: Calendar.Gregorian.Moment(Self.instant(seconds: local, nanoseconds: Int(instant.nanoseconds))),
                offset: offset,
                precision: precision
            )
        }

        public init(
            leapSecondAfter second: Calendar.Gregorian.Moment,
            offset: Offset = .utc,
            precision: Cardinal? = nil
        ) throws(Error) {
            let preceding = try Self(time: second, offset: offset, precision: precision)
            guard let time = Self.momentAfterLeapSecond(following: second, offset: offset) else {
                throw Error.misplacedLeapSecond(preceding.description)
            }
            self.init(
                __unchecked: (),
                time: time,
                offset: offset,
                precision: IETF.RFC.`3339`.PartialTime.digits(precision),
                isLeapSecond: true
            )
        }
    }
}

extension IETF.RFC.`3339`.DateTime {

    private static var writableSeconds: ClosedRange<Int128> { -62_167_219_200...253_402_300_799 }

    private static func outOfYears(_ local: Int128) -> String {
        var text = local.description
        text += " seconds from 1970-01-01T00:00:00 local time, outside the years 0000 to 9999"
        return text
    }

    @usableFromInline
    internal static func momentAfterLeapSecond(
        following second: Calendar.Gregorian.Moment,
        offset: IETF.RFC.`3339`.Offset
    ) -> Calendar.Gregorian.Moment? {
        let next = second.seconds &+ 1
        let utc = next &- Int128(offset.seconds)
        guard IETF.RFC.`3339`.FullTime.isLeapSecondPlace(after: Calendar.Day.Time(second), offset: offset),
            Calendar.Gregorian.Moment(secondsSinceEpoch: Int64(truncatingIfNeeded: utc)).day == 1
        else {
            return nil
        }
        return Calendar.Gregorian.Moment(instant(seconds: next, nanoseconds: second.totalNanoseconds))
    }

    fileprivate static func instant(seconds: Int128, nanoseconds: Int) -> Time.Instant {
        Time.Instant(
            _unchecked: (),
            secondsSinceUnixEpoch: Int64(truncatingIfNeeded: seconds),
            nanosecondFraction: Int32(bitPattern: UInt32(truncatingIfNeeded: nanoseconds) % 1_000_000_000)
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

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        guard string.utf8.count >= 20 else {
            throw Error.invalidFormat(String(string))
        }
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {

        guard bytes.count >= 20 else {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }

        var reader = IETF.RFC.`3339`.Reader(bytes)
        let date = try IETF.RFC.`3339`.FullDate.read(&reader)
        guard reader.take(ASCII.Code.T) || reader.take(ASCII.Code.t) else {
            throw Error.invalidFormat("expected 'T' or 't'")
        }
        let (partialTime, offset) = try IETF.RFC.`3339`.FullTime.read(&reader)
        let time = partialTime.time.on(date)

        guard partialTime.isLeapSecond else {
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
        self = IETF.RFC.`3339`.DateTime.instant(
            seconds: dateTime.time.seconds &- Int128(dateTime.offset.seconds),
            nanoseconds: dateTime.time.totalNanoseconds
        )
    }
}

extension IETF.RFC.`3339`.DateTime {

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
            ? Calendar.Gregorian.Moment(secondsSinceEpoch: Int64(truncatingIfNeeded: value.time.seconds) &- 1)
            : value.time

        IETF.RFC.`3339`.FullDate.write(time.date, append)
        append(ASCII.Code.T)
        IETF.RFC.`3339`.PartialTime(
            time: Calendar.Day.Time(
                hour: time.hour,
                minute: time.minute,
                second: time.second,
                millisecond: value.time.millisecond,
                microsecond: value.time.microsecond,
                nanosecond: value.time.nanosecond
            ),
            precision: value.precision,
            isLeapSecond: value.isLeapSecond
        ).write(append)
    }
}
