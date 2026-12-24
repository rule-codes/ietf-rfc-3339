public import ASCII
public import Binary

extension IETF.RFC.`3339` {

    public struct Offset: Equatable, Hashable {

        private let form: Form
    }
}

extension IETF.RFC.`3339`.Offset {

    private enum Form: Equatable, Hashable {

        case zulu

        case unknownLocalOffset

        case numeric(minutes: Int)
    }
}

extension IETF.RFC.`3339`.Offset {

    public static var utc: Self { Self(form: .zulu) }

    public static var unknownLocalOffset: Self { Self(form: .unknownLocalOffset) }

    public var seconds: Int {
        switch form {
        case .zulu, .unknownLocalOffset:
            return 0

        case .numeric(let minutes):
            return minutes * 60
        }
    }

    public var isUTC: Bool {
        seconds == 0
    }

    public var isLocalOffsetKnown: Bool {
        switch form {
        case .zulu, .unknownLocalOffset:
            return false

        case .numeric:
            return true
        }
    }
}

extension IETF.RFC.`3339`.Offset {

    public init(seconds: some BinaryInteger) throws(Error) {
        let seconds = Int(clamping: seconds)
        let maxOffset = 23 * 3600 + 59 * 60
        guard seconds >= -maxOffset && seconds <= maxOffset else {
            throw Error.offsetOutOfRange(seconds)
        }
        guard seconds.isMultiple(of: 60) else {
            throw Error.notWholeMinutes(seconds)
        }

        self.init(form: .numeric(minutes: seconds / 60))
    }
}

extension IETF.RFC.`3339`.Offset: ASCII.Serializable, Binary.Serializable {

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

    private func write(_ append: (ASCII.Code) -> Void) {
        switch form {
        case .zulu:
            append(ASCII.Code.Z)

        case .unknownLocalOffset:
            Self.write(sign: .hyphen, minutes: 0, append)

        case .numeric(let minutes):
            Self.write(sign: minutes >= 0 ? .plus : .hyphen, minutes: abs(minutes), append)
        }
    }

    private static func write(sign: ASCII.Code, minutes: Int, _ append: (ASCII.Code) -> Void) {
        append(sign)
        writeTwoDigits(minutes / 60, append)
        append(ASCII.Code.colon)
        writeTwoDigits(minutes % 60, append)
    }

    private static func writeTwoDigits(_ value: Int, _ append: (ASCII.Code) -> Void) {
        append(ASCII.Code(unchecked: Byte(0x30 + UInt8(value / 10))))
        append(ASCII.Code(unchecked: Byte(0x30 + UInt8(value % 10))))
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
        let contiguous = bytes.withContiguousStorageIfAvailable { buffer in unsafe Self.parse(buffer) }
        switch contiguous ?? Self.parse(bytes) {
        case .success(let offset): self = offset
        case .failure(let mismatch): throw mismatch.error(String(decoding: bytes, as: UTF8.self))
        }
    }

    fileprivate enum Mismatch: Swift::Error {
        case empty
        case invalidFormat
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

        guard count == 6 else {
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

        let total = sign * (hours * 60 + minutes)

        if total == 0 && sign == -1 {
            return .success(.unknownLocalOffset)
        }

        return .success(Self(form: .numeric(minutes: total)))
    }

    private static func digitValue(_ code: ASCII.Code) -> Int? {
        ASCII.Decimal.value(code).map(Int.init)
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
        var text = ""
        write { text.unicodeScalars.append(Unicode.Scalar($0.underlying)) }
        return text
    }
}

extension IETF.RFC.`3339`.Offset.Mismatch {

    fileprivate func error(_ text: String) -> IETF.RFC.`3339`.Offset.Error {
        switch self {
        case .empty: .empty
        case .invalidFormat: .invalidFormat(text)
        }
    }
}
