import IETF_RFC_3339
import Testing

@Suite
struct `IETF.RFC.3339.FullDate Tests` {

    @Test(arguments: ["0000-01-01", "2004-06-28", "2024-02-29", "9999-12-31"])
    func `a full-date reads and writes back`(text: String) throws {
        #expect(try IETF.RFC.`3339`.FullDate(text).description == text)
    }

    @Test(arguments: ["2004-6-28", "2004-06-31", "2023-02-29", "2004/06/28", "2004-06-28Z", ""])
    func `a text that is no full-date is refused`(text: String) {
        #expect(throws: IETF.RFC.`3339`.DateTime.Error.self) {
            try IETF.RFC.`3339`.FullDate(text)
        }
    }

    @Test
    func `an earlier date compares lower`() throws {
        let earlier = try IETF.RFC.`3339`.FullDate("2004-06-28")
        let later = try IETF.RFC.`3339`.FullDate("2005-01-01")
        #expect(earlier < later)
    }
}
