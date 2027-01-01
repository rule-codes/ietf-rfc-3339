import Testing

@testable import IETF_RFC_3339

enum `IETF.RFC.3339.Offset Tests` {}

extension `IETF.RFC.3339.Offset Tests` {
    @Suite
    struct Test {
        @Test
        func `Create offset from valid seconds`() throws {
            let offset = try IETF.RFC.`3339`.Offset(seconds: -28800)
            #expect(try offset == .init(seconds: -28800))
            #expect(offset.seconds == -28800)
        }

        @Test
        func `Create offset from zero seconds is +00:00 and not Z`() throws {
            let offset = try IETF.RFC.`3339`.Offset(seconds: 0)
            #expect(offset != .utc)
            #expect(offset.description == "+00:00")
            #expect(offset.seconds == 0)
        }

        @Test
        func `Maximum valid offset`() throws {
            let maxSeconds = 23 * 3600 + 59 * 60
            let offset = try IETF.RFC.`3339`.Offset(seconds: maxSeconds)
            #expect(try offset == .init(seconds: 86340))
        }

        @Test
        func `Minimum valid offset`() throws {
            let minSeconds = -(23 * 3600 + 59 * 60)
            let offset = try IETF.RFC.`3339`.Offset(seconds: minSeconds)
            #expect(try offset == .init(seconds: -86340))
        }

        @Test
        func `Offset beyond maximum throws error`() throws {
            let tooLarge = 24 * 3600
            #expect(throws: IETF.RFC.`3339`.Offset.Error.self) {
                _ = try IETF.RFC.`3339`.Offset(seconds: tooLarge)
            }
        }

        @Test
        func `Offset beyond minimum throws error`() throws {
            let tooSmall = -(24 * 3600)
            #expect(throws: IETF.RFC.`3339`.Offset.Error.self) {
                _ = try IETF.RFC.`3339`.Offset(seconds: tooSmall)
            }
        }
    }

}

extension `IETF.RFC.3339.Offset Tests`.Test {
    @Suite
    struct `Offset Semantics` {
        @Test
        func `UTC has zero seconds`() {
            let offset = IETF.RFC.`3339`.Offset.utc
            #expect(offset.seconds == 0)
            #expect(offset.isUTC)
        }

        @Test
        func `Unknown local offset has zero seconds`() {
            let offset = IETF.RFC.`3339`.Offset.unknownLocalOffset
            #expect(offset.seconds == 0)
            #expect(offset.isUTC)
        }

        @Test(.tags(.`section 4.3`))
        func `UTC and unknown local offset are different`() {
            let utc = IETF.RFC.`3339`.Offset.utc
            let unknown = IETF.RFC.`3339`.Offset.unknownLocalOffset

            #expect(utc != unknown)
            #expect(utc.seconds == unknown.seconds)
            #expect(utc.isUTC && unknown.isUTC)
        }

        @Test
        func `Numeric offset with zero seconds is apart from both unknown forms`() throws {
            let offset = try IETF.RFC.`3339`.Offset(seconds: 0)
            #expect(offset != .utc)
            #expect(offset != .unknownLocalOffset)
        }
    }

    @Suite
    struct `Offset Equality` {
        @Test
        func `UTC equals itself`() {
            #expect(IETF.RFC.`3339`.Offset.utc == .utc)
        }

        @Test
        func `Unknown local offset equals itself`() {
            #expect(IETF.RFC.`3339`.Offset.unknownLocalOffset == .unknownLocalOffset)
        }

        @Test
        func `Same numeric offsets are equal`() throws {
            let offset1 = try IETF.RFC.`3339`.Offset(seconds: -28800)
            let offset2 = try IETF.RFC.`3339`.Offset(seconds: -28800)
            #expect(offset1 == offset2)
        }

        @Test
        func `Different numeric offsets are not equal`() throws {
            let offset1 = try IETF.RFC.`3339`.Offset(seconds: -28800)
            let offset2 = try IETF.RFC.`3339`.Offset(seconds: 19800)
            #expect(offset1 != offset2)
        }
    }

    @Suite
    struct `Offset Properties` {
        @Test
        func `isUTC true for UTC`() {
            #expect(IETF.RFC.`3339`.Offset.utc.isUTC)
        }

        @Test
        func `isUTC true for unknown local offset`() {
            #expect(IETF.RFC.`3339`.Offset.unknownLocalOffset.isUTC)
        }

        @Test
        func `isUTC false for non-zero offsets`() throws {
            let offset = try IETF.RFC.`3339`.Offset(seconds: -28800)
            #expect(!offset.isUTC)
        }

        @Test
        func `Seconds property for various offsets`() throws {
            #expect(IETF.RFC.`3339`.Offset.utc.seconds == 0)
            #expect(IETF.RFC.`3339`.Offset.unknownLocalOffset.seconds == 0)
            #expect(try IETF.RFC.`3339`.Offset(seconds: 3600).seconds == 3600)
            #expect(try IETF.RFC.`3339`.Offset(seconds: -28800).seconds == -28800)
        }
    }

    @Suite
    struct `Common Timezone` {
        @Test
        func `Common timezone offsets`() throws {
            let timezones: [(name: String, seconds: Int)] = [
                ("UTC-12", -43200),
                ("PST (UTC-8)", -28800),
                ("EST (UTC-5)", -18000),
                ("UTC+0", 0),
                ("CET (UTC+1)", 3600),
                ("IST (UTC+5:30)", 19800),
                ("JST (UTC+9)", 32400),
                ("UTC+12", 43200),
            ]

            for (name, seconds) in timezones {
                let offset = try IETF.RFC.`3339`.Offset(seconds: seconds)
                #expect(offset.seconds == seconds, "Failed for \(name)")
                #expect(offset.isLocalOffsetKnown, "Failed for \(name)")
            }
        }
    }
}
