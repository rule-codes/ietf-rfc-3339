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
                do throws(IETF.RFC.`3339`.DateTime.Error) {
                    Benchmark.consume(try IETF.RFC.`3339`.DateTime(ascii: Self.invalid))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Offset init ascii of an invalid text by hand`() {
            Self.record("IETF.RFC.`3339`.Offset.init(ascii:)", expected: 4) {
                do throws(IETF.RFC.`3339`.Offset.Error) {
                    Benchmark.consume(try IETF.RFC.`3339`.Offset(ascii: Self.invalid))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }
#endif
