extension IETF.RFC.`3339`.Offset {

    @usableFromInline
    internal enum Mismatch: Swift::Error {
        case empty
        case invalidFormat
    }
}

extension IETF.RFC.`3339`.Offset.Mismatch {

    @usableFromInline
    internal func error(_ text: String) -> IETF.RFC.`3339`.Offset.Error {
        switch self {
        case .empty: .empty
        case .invalidFormat: .invalidFormat(text)
        }
    }
}
