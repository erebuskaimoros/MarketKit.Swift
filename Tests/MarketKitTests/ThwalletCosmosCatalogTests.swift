import Foundation
import GRDB
import XCTest
@testable import MarketKit

final class ThwalletCosmosCatalogTests: XCTestCase {
    func testBlockchainTypeAndNativeTokenRoundTripThroughStorage() throws {
        XCTAssertEqual(BlockchainType.cosmos.uid, "cosmos")
        XCTAssertEqual(BlockchainType(uid: "cosmos"), .cosmos)

        let normalized = ThwalletCosmosCatalog.normalize(
            coins: [],
            blockchainRecords: [],
            tokenRecords: []
        )
        let query = TokenQuery(blockchainType: .cosmos, tokenType: .native)

        XCTAssertEqual(query.id, "cosmos|native")
        XCTAssertEqual(TokenQuery(id: query.id), query)

        try withTemporaryStorage { storage in
            try storage.update(
                coins: normalized.coins,
                blockchainRecords: normalized.blockchainRecords,
                tokenRecords: normalized.tokenRecords
            )

            let token = try XCTUnwrap(storage.tokenInfoRecord(query: query)?.token)
            XCTAssertEqual(token.blockchainType, .cosmos)
            XCTAssertEqual(token.blockchain.name, "Cosmos Hub")
            XCTAssertEqual(token.blockchain.explorerUrl, "https://www.mintscan.io/cosmos/address/$ref")
            XCTAssertEqual(token.coin.uid, "cosmos")
            XCTAssertEqual(token.coin.name, "Cosmos")
            XCTAssertEqual(token.coin.code, "ATOM")
            XCTAssertEqual(token.decimals, 6)
        }
    }

    func testNormalizationIsIdempotentAndPreservesNonNativeCosmosTokens() {
        let first = ThwalletCosmosCatalog.normalize(
            coins: [
                Coin(uid: "cosmos", name: "Old Cosmos", code: "atom", marketCapRank: 80, image: "atom.png"),
            ],
            blockchainRecords: [
                BlockchainRecord(uid: "cosmos", name: "Cosmos", explorerUrl: nil),
            ],
            tokenRecords: [
                TokenRecord(coinUid: "cosmos", blockchainUid: "cosmos", type: "native", decimals: nil),
                TokenRecord(coinUid: "wrong-atom", blockchainUid: "cosmos", type: "native", decimals: 8),
                TokenRecord(coinUid: "celestia", blockchainUid: "cosmos", type: "cosmos", decimals: 6),
            ]
        )
        let second = ThwalletCosmosCatalog.normalize(
            coins: first.coins,
            blockchainRecords: first.blockchainRecords,
            tokenRecords: first.tokenRecords
        )

        XCTAssertEqual(snapshot(first), snapshot(second))
        XCTAssertEqual(second.coins.filter { $0.uid == "cosmos" }.count, 1)
        XCTAssertEqual(second.blockchainRecords.filter { $0.uid == "cosmos" }.count, 1)

        let nativeRows = second.tokenRecords.filter { $0.blockchainUid == "cosmos" && $0.type == "native" }
        XCTAssertEqual(nativeRows.count, 1)
        XCTAssertEqual(nativeRows.first?.coinUid, "cosmos")
        XCTAssertEqual(nativeRows.first?.decimals, 6)
        XCTAssertNil(nativeRows.first?.reference)

        let nonNativeRows = second.tokenRecords.filter { $0.blockchainUid == "cosmos" && $0.type == "cosmos" }
        XCTAssertEqual(nonNativeRows.count, 1)
        XCTAssertEqual(nonNativeRows.first?.coinUid, "celestia")
    }

    private func snapshot(_ data: ThwalletCosmosCatalog.NormalizedData) -> [String] {
        let coins = data.coins.map {
            "coin|\($0.uid)|\($0.name)|\($0.code)|\($0.marketCapRank.map { String($0) } ?? "nil")|\($0.coinGeckoId ?? "nil")|\($0.image ?? "nil")"
        }
        let blockchains = data.blockchainRecords.map {
            "blockchain|\($0.uid)|\($0.name)|\($0.explorerUrl ?? "nil")"
        }
        let tokens = data.tokenRecords.map {
            "token|\($0.coinUid)|\($0.blockchainUid)|\($0.type)|\($0.decimals.map { String($0) } ?? "nil")|\($0.reference ?? "nil")"
        }

        return coins + blockchains + tokens
    }
}
