#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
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

        @Test
        func `FullDate init of an invalid text by hand`() {
            // CEILING: The error carries the refused text, decoded from a view of the string that is not contiguous.
            Self.record("IETF.RFC.`3339`.FullDate.init(_: some StringProtocol)", expected: 1) {
                do throws(IETF.RFC.`3339`.DateTime.Error) {
                    Benchmark.consume(try IETF.RFC.`3339`.FullDate("a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `FullDate init of an invalid raw value by hand`() {
            // CEILING: The refusal inside makes an error that carries the text, as for a string, and then drops it.
            Self.record("IETF.RFC.`3339`.FullDate.init(rawValue:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`3339`.FullDate(rawValue: "a"))
            }
        }

        @Test
        func `DateTime init of a misplaced leap second by hand`() throws {
            let second = try IETF.RFC.`3339`.DateTime(Self.text).time
            // CEILING: The error carries the text of the second before, which is longer than a string keeps in place.
            Self.record("IETF.RFC.`3339`.DateTime.init(leapSecondAfter:offset:precision:)", expected: 1) {
                do throws(IETF.RFC.`3339`.DateTime.Error) {
                    Benchmark.consume(try IETF.RFC.`3339`.DateTime(leapSecondAfter: second))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        static let text: String = "2031-12-31T18:37:07Z"

        @Test
        func `DateTime init of a text by hand`() {
            Self.record("IETF.RFC.`3339`.DateTime.init(_:)", expected: 0) {
                do throws(IETF.RFC.`3339`.DateTime.Error) {
                    Benchmark.consume(try IETF.RFC.`3339`.DateTime(Self.text))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `DateTime init ascii of a text by hand`() {
            let bytes = [Byte](utf8: Self.text)
            Self.record("IETF.RFC.`3339`.DateTime.init(ascii:)", expected: 0) {
                do throws(IETF.RFC.`3339`.DateTime.Error) {
                    Benchmark.consume(try IETF.RFC.`3339`.DateTime(ascii: bytes))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Offset init ascii of a text by hand`() {
            let bytes = [Byte](utf8: "+05:30")
            Self.record("IETF.RFC.`3339`.Offset.init(ascii:)", expected: 0) {
                do throws(IETF.RFC.`3339`.Offset.Error) {
                    Benchmark.consume(try IETF.RFC.`3339`.Offset(ascii: bytes))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `DateTime serialize into codes by hand`() throws {
            let value = try IETF.RFC.`3339`.DateTime(Self.text)
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`3339`.DateTime.serialize(_: IETF.RFC.`3339`.DateTime, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`3339`.DateTime.serialize(value, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `DateTime serialize into bytes by hand`() throws {
            let value = try IETF.RFC.`3339`.DateTime(Self.text)
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`3339`.DateTime.serialize(_: IETF.RFC.`3339`.DateTime, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`3339`.DateTime.serialize(value, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }
    }
#endif
