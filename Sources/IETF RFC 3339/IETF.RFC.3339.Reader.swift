public import ASCII
internal import Binary

extension IETF.RFC.`3339` {

    @usableFromInline
    struct Reader<Bytes: Swift::Collection> where Bytes.Element == Byte {
        @usableFromInline
        var rest: Bytes.SubSequence

        @inlinable
        init(_ bytes: Bytes) {
            rest = bytes[bytes.startIndex...]
        }
    }
}

extension IETF.RFC.`3339`.Reader {

    @inlinable
    var isAtEnd: Bool { rest.isEmpty }

    @inlinable
    var text: String { String(decoding: rest, as: UTF8.self) }

    @inlinable
    mutating func take(_ code: ASCII.Code) -> Bool {
        guard rest.first == code.byte else { return false }
        rest = rest.dropFirst()
        return true
    }

    @inlinable
    mutating func digit() -> Int? {
        guard let byte = rest.first else { return nil }
        let code: ASCII.Code
        do throws(ASCII.Code.Error) {
            code = try ASCII.Code(byte)
        } catch {
            return nil
        }
        guard let value = ASCII.Decimal.value(code) else { return nil }
        rest = rest.dropFirst()
        return Int(value)
    }

    @inlinable
    mutating func number(digits count: Int) -> Int? {
        var number = 0
        for _ in 0..<count {
            guard let value = digit() else { return nil }
            number = number * 10 + value
        }
        return number
    }

    @inlinable
    mutating func twoDigits() throws(IETF.RFC.`3339`.DateTime.Error) -> Int {
        guard let number = number(digits: 2) else {
            throw .invalidFormat("expected two digits")
        }
        return number
    }

    @inlinable
    mutating func expect(_ code: ASCII.Code) throws(IETF.RFC.`3339`.DateTime.Error) {
        guard take(code) else {
            throw .invalidFormat("expected '\(Character(UnicodeScalar(code.underlying)))'")
        }
    }
}

extension IETF.RFC.`3339` {

    static func write(_ value: Int, width: Int, _ append: (ASCII.Code) -> Void) {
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
