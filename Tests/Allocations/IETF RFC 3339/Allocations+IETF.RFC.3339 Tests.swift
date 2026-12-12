#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_3339
    import Testing

    extension Allocations {
        static let invalid: [Byte] = [Byte(bitPattern: 1)]

        @Test
        func `DateTime init ascii of an invalid text by hand`() {
            Self.record("IETF.RFC.`3339`.DateTime.init(ascii:)", expected: 3) {
                Benchmark.consume(try? IETF.RFC.`3339`.DateTime(ascii: Self.invalid))
            }
        }

        @Test
        func `Offset init ascii of an invalid text by hand`() {
            Self.record("IETF.RFC.`3339`.Offset.init(ascii:)", expected: 4) {
                Benchmark.consume(try? IETF.RFC.`3339`.Offset(ascii: Self.invalid))
            }
        }
    }
#endif
