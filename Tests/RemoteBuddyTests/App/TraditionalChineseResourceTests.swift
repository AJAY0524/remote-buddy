import Foundation
import Testing
@testable import RemoteBuddy

/// Fails when upstream adds strings that zh-Hant does not have yet.
/// Regenerate with `python3 scripts/fork/zh-hant.py`.
@Suite struct TraditionalChineseResourceTests {
    private func table(_ language: String) throws -> [String: String] {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let url = root.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
        return try #require(NSDictionary(contentsOf: url) as? [String: String])
    }

    @Test func traditionalKeysMatchSimplified() throws {
        #expect(try Set(table("zh-Hant").keys) == Set(table("zh-Hans").keys))
    }

    @Test func traditionalLocaleResolves() {
        let snapshot = LocalizationSnapshot(language: .traditionalChinese)
        #expect(snapshot.locale.identifier == "zh-Hant")
        #expect(snapshot.text("app.name") == "遙控搭子")
    }
}
