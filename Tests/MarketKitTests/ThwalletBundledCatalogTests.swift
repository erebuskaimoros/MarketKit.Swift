@testable import MarketKit
import XCTest

final class ThwalletBundledCatalogTests: XCTestCase {
    func testBundledDumpKeepsThwalletAndUpstreamNativeTokens() throws {
        let kit = try Kit.instance(hsApiBaseUrl: "https://example.com")

        let expected: [(BlockchainType, String, String, Int)] = [
            (.dogecoin, "dogecoin", "DOGE", 8),
            (BlockchainType(uid: "cronos"), "crypto-com-chain", "CRO", 18),
            (BlockchainType(uid: "blast"), "ethereum", "ETH", 18),
            (BlockchainType(uid: "mantle"), "mantle", "MNT", 18),
            (BlockchainType(uid: "sei-network"), "sei-network", "SEI", 18),
            (BlockchainType(uid: "hyperevm"), "hyperliquid", "HYPE", 18),
            (.robinhood, "ethereum", "ETH", 18),
            (.xrp, "ripple", "XRP", 6),
        ]

        for (blockchainType, coinUid, code, decimals) in expected {
            let query = TokenQuery(blockchainType: blockchainType, tokenType: .native)
            let token = try XCTUnwrap(kit.token(query: query), "Missing native token for \(blockchainType.uid)")

            XCTAssertEqual(token.blockchainType, blockchainType)
            XCTAssertEqual(token.coin.uid, coinUid)
            XCTAssertEqual(token.coin.code, code)
            XCTAssertEqual(token.decimals, decimals)
        }

        XCTAssertNil(try kit.token(query: TokenQuery(blockchainType: BlockchainType(uid: "ripple"), tokenType: .native)))
    }
}
