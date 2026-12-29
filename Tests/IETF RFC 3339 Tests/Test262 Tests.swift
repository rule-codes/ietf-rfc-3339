import IETF_RFC_3339
import Testing

@Suite
struct `Test262 Tests` {
    @Test
    func `the strings read as a full-date`() throws {
        let read = try Test262.cases().map(\.string).filter { IETF.RFC.`3339`.FullDate(rawValue: $0) != nil }
        #expect(read == ["2020-01-01", "2019-10-01", "1976-11-18"])
    }

    @Test
    func `the strings read as a partial-time`() throws {
        let read = try Test262.cases().map(\.string).filter { IETF.RFC.`3339`.PartialTime(rawValue: $0) != nil }
        #expect(
            read == ["00:00:00.1234567891", "00:00:00.1234567890", "23:59:60", "12:30:60", "23:59:60.170"]
        )
    }

    @Test
    func `the strings read as a full-time`() throws {
        let read = try Test262.cases().map(\.string).filter { IETF.RFC.`3339`.FullTime(rawValue: $0) != nil }
        #expect(read == ["12:34:56.987654321+00:00", "09:00:00Z"])
    }

    @Test
    func `the strings read as a date-time`() throws {
        let read = try Test262.cases().map(\.string).filter { IETF.RFC.`3339`.DateTime(rawValue: $0) != nil }
        #expect(
            read == [
                "1970-01-01T00:00:00.1234567891Z",
                "1970-01-01T00:00:00.1234567890Z",
                "2019-10-01T09:00:00Z",
                "1976-11-18T12:34:56.987654321+00:00",
            ]
        )
    }

    @Test
    func `every string whose verdict differs from Temporal's has a reason`() throws {
        let cases = try Test262.cases()
        let differing = cases.filter { isRead($0.string) != $0.isReadByTemporal }.map(\.string)
        let explained = try Test262.differences().flatMap(\.strings)

        #expect(cases.count == 369)
        #expect(differing.count == 160)
        #expect(differing.sorted() == explained.sorted())
    }

    private func isRead(_ string: String) -> Bool {
        IETF.RFC.`3339`.FullDate(rawValue: string) != nil
            || IETF.RFC.`3339`.PartialTime(rawValue: string) != nil
            || IETF.RFC.`3339`.FullTime(rawValue: string) != nil
            || IETF.RFC.`3339`.DateTime(rawValue: string) != nil
    }
}
