import Foundation
import HsToolKit
@testable import MarketKit
import XCTest

final class HsProviderHeaderTests: XCTestCase {
    func testHsProviderUsesXApiKeyHeader() {
        XCTAssertEqual(HsProvider.apiKeyHeaderName, "X-API-Key")

        let provider = HsProvider(
            baseUrl: "https://api.blocksdecoded.com",
            networkManager: NetworkManager(),
            apiKey: "secret-key"
        )

        XCTAssertEqual(provider.headerDictionary["X-API-Key"], "secret-key")
        XCTAssertNil(provider.headerDictionary["apikey"])
    }

    func testHsProviderOmitsApiKeyHeaderWhenNil() {
        let provider = HsProvider(
            baseUrl: "https://api.blocksdecoded.com",
            networkManager: NetworkManager(),
            apiKey: nil
        )

        XCTAssertTrue(provider.headerDictionary.isEmpty)
    }

    func testHsNftProviderUsesXApiKeyHeader() {
        let provider = HsNftProvider(
            baseUrl: "https://api.blocksdecoded.com",
            networkManager: NetworkManager(),
            apiKey: "secret-key"
        )

        XCTAssertEqual(provider.headerDictionary["X-API-Key"], "secret-key")
        XCTAssertNil(provider.headerDictionary["apikey"])
    }

    func testHsNftProviderOmitsApiKeyHeaderWhenNil() {
        let provider = HsNftProvider(
            baseUrl: "https://api.blocksdecoded.com",
            networkManager: NetworkManager(),
            apiKey: nil
        )

        XCTAssertTrue(provider.headerDictionary.isEmpty)
    }
}
