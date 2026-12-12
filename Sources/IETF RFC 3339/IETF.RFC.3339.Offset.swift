public import ASCII
public import Binary

extension IETF.RFC.`3339` {

    public enum Offset: Sendable, Equatable, Hashable, Codable {

        case utc

        case unknownLocalOffset

        case offset(seconds: Int)
    }
}

extension IETF.RFC.`3339`.Offset {

    public var seconds: Int {
        switch self {
        case .utc, .unknownLocalOffset:
            return 0

        case .offset(let seconds):
            return seconds
        }
    }

    public var isUTC: Bool {
        seconds == 0
    }
}

extension IETF.RFC.`3339`.Offset {

    public init(seconds: some BinaryInteger) throws(Error) {
        let seconds = Int(clamping: seconds)
        let maxOffset = 23 * 3600 + 59 * 60
        guard seconds >= -maxOffset && seconds <= maxOffset else {
            throw Error.offsetOutOfRange(seconds)
        }

        self =
            if seconds == 0 {
                .utc
            } else {
                .offset(seconds: seconds)
            }
    }
}

extension IETF.RFC.`3339`.Offset: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        switch value {
        case .utc:
            buffer.append(ASCII.Code.Z)

        case .unknownLocalOffset:
            buffer.append(ASCII.Code.hyphen)
            appendTwoDigits(&buffer, 0)
            buffer.append(ASCII.Code.colon)
            appendTwoDigits(&buffer, 0)

        case .offset(let seconds):

            let clamped = min(max(seconds, -Self.maxOffsetSeconds), Self.maxOffsetSeconds)
            let sign: ASCII.Code = clamped >= 0 ? .plus : .hyphen
            let absSeconds = abs(clamped)
            let hours = absSeconds / 3600
            let minutes = (absSeconds % 3600) / 60

            buffer.append(sign)
            appendTwoDigits(&buffer, hours)
            buffer.append(ASCII.Code.colon)
            appendTwoDigits(&buffer, minutes)
        }
    }

    private static var maxOffsetSeconds: Int { 23 * 3600 + 59 * 60 }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        serializeBytes(value, into: &buffer)
    }

    private static func serializeBytes<Buffer: RangeReplaceableCollection>(
        _ offset: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        switch offset {
        case .utc:
            buffer.append(ASCII.Code.Z.byte)

        case .unknownLocalOffset:
            buffer.append(ASCII.Code.hyphen.byte)
            appendTwoDigits(&buffer, 0)
            buffer.append(ASCII.Code.colon.byte)
            appendTwoDigits(&buffer, 0)

        case .offset(let seconds):

            let clamped = min(max(seconds, -maxOffsetSeconds), maxOffsetSeconds)
            let sign: ASCII.Code = clamped >= 0 ? .plus : .hyphen
            let absSeconds = abs(clamped)
            let hours = absSeconds / 3600
            let minutes = (absSeconds % 3600) / 60

            buffer.append(sign.byte)
            appendTwoDigits(&buffer, hours)
            buffer.append(ASCII.Code.colon.byte)
            appendTwoDigits(&buffer, minutes)
        }
    }

    private static func appendTwoDigits<Buffer: RangeReplaceableCollection>(
        _ buffer: inout Buffer,
        _ value: Int
    ) where Buffer.Element == ASCII.Code {
        buffer.append(ASCII.Code(unchecked: Byte(0x30 + UInt8(value / 10))))
        buffer.append(ASCII.Code(unchecked: Byte(0x30 + UInt8(value % 10))))
    }
}

extension IETF.RFC.`3339`.Offset: ASCII.Parseable {

    public init(_ string: some StringProtocol) throws(Error) {
        switch Self.parse(string.utf8.lazy.map(Byte.init(bitPattern:))) {
        case .success(let offset): self = offset
        case .failure(let mismatch): throw mismatch.error(String(string))
        }
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        switch Self.parse(bytes) {
        case .success(let offset): self = offset
        case .failure(let mismatch): throw mismatch.error(String(decoding: bytes, as: UTF8.self))
        }
    }

    fileprivate enum Mismatch: Swift::Error {
        case empty
        case invalidFormat
        case offsetOutOfRange(Int)
    }

    private static func parse<Bytes: Swift::Collection>(_ bytes: Bytes) -> Result<Self, Mismatch>
    where Bytes.Element == Byte {
        var count = 0
        var codes: (ASCII.Code, ASCII.Code, ASCII.Code, ASCII.Code, ASCII.Code, ASCII.Code) = (.Z, .Z, .Z, .Z, .Z, .Z)
        for byte in bytes {
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                return .failure(.invalidFormat)
            }
            switch count {
            case 0: codes.0 = code
            case 1: codes.1 = code
            case 2: codes.2 = code
            case 3: codes.3 = code
            case 4: codes.4 = code
            case 5: codes.5 = code
            default: break
            }
            count += 1
        }

        guard count > 0 else {
            return .failure(.empty)
        }

        if count == 1 && (codes.0 == ASCII.Code.Z || codes.0 == ASCII.Code.z) {
            return .success(.utc)
        }

        guard count >= 6 else {
            return .failure(.invalidFormat)
        }

        let sign: Int
        if codes.0 == ASCII.Code.plus {
            sign = 1
        } else if codes.0 == ASCII.Code.hyphen {
            sign = -1
        } else {
            return .failure(.invalidFormat)
        }

        guard let h1 = Self.digitValue(codes.1),
            let h2 = Self.digitValue(codes.2),
            codes.3 == ASCII.Code.colon,
            let m1 = Self.digitValue(codes.4),
            let m2 = Self.digitValue(codes.5)
        else {
            return .failure(.invalidFormat)
        }

        let hours = h1 * 10 + h2
        let minutes = m1 * 10 + m2

        guard hours <= 23 && minutes <= 59 else {
            return .failure(.invalidFormat)
        }

        let offsetSeconds = sign * (hours * 3600 + minutes * 60)

        if offsetSeconds == 0 {
            return .success(sign == -1 ? .unknownLocalOffset : .utc)
        }

        let maxOffset = 23 * 3600 + 59 * 60
        guard offsetSeconds >= -maxOffset && offsetSeconds <= maxOffset else {
            return .failure(.offsetOutOfRange(offsetSeconds))
        }

        return .success(.offset(seconds: offsetSeconds))
    }

    private static func digitValue(_ code: ASCII.Code) -> Int? {
        ASCII.Decimal.value(code).map(Int.init)
    }

    private static func appendTwoDigits<Buffer: RangeReplaceableCollection>(
        _ buffer: inout Buffer,
        _ value: Int
    ) where Buffer.Element == Byte {
        buffer.append(Byte(0x30 + UInt8(value / 10)))
        buffer.append(Byte(0x30 + UInt8(value % 10)))
    }
}

extension IETF.RFC.`3339`.Offset: Swift::RawRepresentable {

    public var rawValue: String {
        text
    }

    public init?(rawValue: String) {
        guard case .success(let offset) = Self.parse(rawValue.utf8.lazy.map(Byte.init(bitPattern:))) else {
            return nil
        }
        self = offset
    }
}

extension IETF.RFC.`3339`.Offset: CustomStringConvertible {

    public var description: String {
        text
    }
}

extension IETF.RFC.`3339`.Offset {

    private var text: String {
        switch self {
        case .utc:
            return "Z"

        case .unknownLocalOffset:
            return "-00:00"

        case .offset(let seconds):
            let clamped = min(max(seconds, -Self.maxOffsetSeconds), Self.maxOffsetSeconds)
            let absSeconds = abs(clamped)
            let hours = absSeconds / 3600
            let minutes = (absSeconds % 3600) / 60
            var text = clamped >= 0 ? "+" : "-"
            text.unicodeScalars.append(Unicode.Scalar(UInt8(0x30 + hours / 10)))
            text.unicodeScalars.append(Unicode.Scalar(UInt8(0x30 + hours % 10)))
            text += ":"
            text.unicodeScalars.append(Unicode.Scalar(UInt8(0x30 + minutes / 10)))
            text.unicodeScalars.append(Unicode.Scalar(UInt8(0x30 + minutes % 10)))
            return text
        }
    }
}

extension IETF.RFC.`3339`.Offset.Mismatch {

    fileprivate func error(_ text: String) -> IETF.RFC.`3339`.Offset.Error {
        switch self {
        case .empty: .empty
        case .invalidFormat: .invalidFormat(text)
        case .offsetOutOfRange(let seconds): .offsetOutOfRange(seconds)
        }
    }
}
