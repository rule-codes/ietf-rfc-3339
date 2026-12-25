public import ASCII
public import Binary
public import Calendar
public import Cardinal

extension IETF.RFC.`3339` {

    public struct FullTime: Hashable, Sendable {

        public let partialTime: PartialTime

        public let offset: Offset

        @usableFromInline
        internal init(partialTime: PartialTime, offset: Offset) {
            self.partialTime = partialTime
            self.offset = offset
        }
    }
}

extension IETF.RFC.`3339`.FullTime {

    public init(
        _ partialTime: IETF.RFC.`3339`.PartialTime,
        offset: IETF.RFC.`3339`.Offset = .utc
    ) throws(Error) {
        self.init(partialTime: partialTime, offset: offset)
        guard !partialTime.isLeapSecond || Self.isLeapSecondPlace(after: partialTime.time, offset: offset) else {
            throw Error.misplacedLeapSecond(description)
        }
    }

    public init(
        leapSecondAfter second: Calendar.Day.Time,
        offset: IETF.RFC.`3339`.Offset = .utc,
        precision: Cardinal? = nil
    ) throws(Error) {
        try self.init(
            IETF.RFC.`3339`.PartialTime(
                time: second,
                precision: IETF.RFC.`3339`.PartialTime.digits(precision),
                isLeapSecond: true
            ),
            offset: offset
        )
    }
}

extension IETF.RFC.`3339`.FullTime: ASCII.Parseable {

    public typealias Error = IETF.RFC.`3339`.DateTime.Error

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`3339`.Reader(bytes)
        let (partialTime, offset) = try Self.read(&reader)
        guard !partialTime.isLeapSecond || Self.isLeapSecondPlace(after: partialTime.time, offset: offset) else {
            throw Error.misplacedLeapSecond(String(decoding: bytes, as: UTF8.self))
        }
        self.init(partialTime: partialTime, offset: offset)
    }
}

extension IETF.RFC.`3339`.FullTime: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        value.partialTime.write { buffer.append($0) }
        IETF.RFC.`3339`.Offset.serialize(value.offset, into: &buffer)
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        value.partialTime.write { buffer.append($0.byte) }
        IETF.RFC.`3339`.Offset.serialize(value.offset, into: &buffer)
    }
}

extension IETF.RFC.`3339`.FullTime: Swift::RawRepresentable {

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

extension IETF.RFC.`3339`.FullTime: CustomStringConvertible {

    public var description: String {
        partialTime.description + offset.description
    }
}

extension IETF.RFC.`3339`.FullTime {

    @usableFromInline
    static func isLeapSecondPlace(after second: Calendar.Day.Time, offset: IETF.RFC.`3339`.Offset) -> Bool {
        let local = second.hour.value * 3600 + second.minute.value * 60 + Int(second.second.value)
        return (local + 1 - offset.seconds) % 86_400 == 0
    }

    @inlinable
    static func read<Bytes>(
        _ reader: inout IETF.RFC.`3339`.Reader<Bytes>
    ) throws(Error) -> (IETF.RFC.`3339`.PartialTime, IETF.RFC.`3339`.Offset) {
        let partialTime = try IETF.RFC.`3339`.PartialTime.read(&reader)
        guard !reader.isAtEnd else {
            throw Error.invalidOffset("missing offset")
        }
        do throws(IETF.RFC.`3339`.Offset.Error) {
            return (partialTime, try IETF.RFC.`3339`.Offset(ascii: reader.rest))
        } catch {
            throw Error.invalidOffset(reader.text)
        }
    }
}
