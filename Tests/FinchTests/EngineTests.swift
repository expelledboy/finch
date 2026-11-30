import Testing
@testable import Finch

private func engine(_ config: String) throws -> Engine {
    let loaded = try #require(loadConfig(source: config))
    return try Engine(loaded: loaded)
}

private let config = """
module.exports = {
  default: "com.example.default",
  rules: [{ match: domain("example.com"), open: "com.example.matched" }],
};
"""

@Test func routesParseableURLs() throws {
    let r = try engine(config).resolve(urlString: "https://example.com/x", opener: "", modifiers: [])
    #expect(r.browser.bundleId == "com.example.matched")
    #expect(r.url?.absoluteString == "https://example.com/x")
}

@Test(arguments: ["https://a b.example.com/", "https://evil.com\\.example.com/", ""])
func unparseableURLHasNoURL(raw: String) throws {
    let r = try engine(config).resolve(urlString: raw, opener: "", modifiers: [])
    #expect(r.url == nil)
}
