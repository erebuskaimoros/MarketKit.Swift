import Foundation
import GRDB
import HsToolKit
import XCTest
@testable import MarketKit

final class ThwalletInitialSyncVersionTests: XCTestCase {
    private let versionKey = "coin-syncer-initial-sync-version"

    func testEarlierForkSyncVersionReimportsBundledDump() throws {
        // "2" is upstream's version; "3" was written by the 3.6.12-based Thwallet fork,
        // whose database may still hold its own "ripple" chain and Robinhood overlay rows.
        for previousVersion in ["2", "3"] {
            let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: directory) }

            let pool = try DatabasePool(path: directory.appendingPathComponent("market-kit.sqlite").path)
            let storage = try CoinStorage(dbPool: pool)
            let syncerStateStorage = try SyncerStateStorage(dbPool: pool)

            try storage.update(
                coins: [Coin(uid: "ripple", name: "XRP", code: "XRP")],
                blockchainRecords: [BlockchainRecord(uid: "ripple", name: "XRP Ledger", explorerUrl: nil)],
                tokenRecords: [TokenRecord(coinUid: "ripple", blockchainUid: "ripple", type: "native", decimals: 6)]
            )
            try syncerStateStorage.save(value: previousVersion, key: versionKey)

            let syncer = CoinSyncer(
                storage: storage,
                hsProvider: HsProvider(baseUrl: "https://example.com", networkManager: NetworkManager(logger: Logger(minLogLevel: .error)), apiKey: nil),
                syncerStateStorage: syncerStateStorage
            )
            syncer.initialSync()

            XCTAssertEqual(try syncerStateStorage.value(key: versionKey), "4")
            // Upstream's dump keeps a token-less "ripple" blockchain row; only the fork's native token must go.
            XCTAssertFalse(
                try storage.allTokenRecords().contains { $0.blockchainUid == "ripple" },
                "Stale fork XRP token must be replaced on upgrade from \(previousVersion)"
            )
            let blockchainUids = Set(try storage.allBlockchainRecords().map(\.uid))
            XCTAssertTrue(blockchainUids.isSuperset(of: ["xrp", "robinhood", "dogecoin", "cronos", "blast", "mantle", "sei-network", "hyperevm"]))
            XCTAssertNotNil(try storage.tokenInfoRecord(query: TokenQuery(blockchainType: .xrp, tokenType: .native))?.token)
        }
    }
}
