import Foundation

enum Test262 {
    static let repository = "https://github.com/tc39/test262"
    static let commit = "3bdf15a6e251c469fea90cc613486b84272785a7"
    static let tables = "test/built-ins/Temporal/**/argument-string-*.js"
    static let licence = "BSD-3-Clause, a copy in Tests/Fixtures/test262/LICENSE"
}

extension Test262 {
    struct Case: Decodable {
        let string: String
        let read: [String]
        let refused: [String]
        let files: [String]

        var isReadByTemporal: Bool { !read.isEmpty }
    }

    struct Difference: Decodable {
        let reason: String
        let strings: [String]
    }

    static func cases() throws -> [Case] {
        try decoded([Case].self, from: "strings.json")
    }

    static func differences() throws -> [Difference] {
        try decoded([Difference].self, from: "differences.json")
    }

    private static func decoded<Value: Decodable>(_ type: Value.Type, from file: String) throws -> Value {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let url = tests.appendingPathComponent("Fixtures/test262").appendingPathComponent(file)
        return try JSONDecoder().decode(type, from: Data(contentsOf: url))
    }
}
