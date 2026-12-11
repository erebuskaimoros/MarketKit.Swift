enum ThwalletCosmosCatalog {
    private static let blockchainUid = "cosmos"
    private static let nativeCoin = Coin(
        uid: "cosmos",
        name: "Cosmos",
        code: "ATOM",
        coinGeckoId: "cosmos"
    )

    struct NormalizedData {
        let coins: [Coin]
        let blockchainRecords: [BlockchainRecord]
        let tokenRecords: [TokenRecord]
    }

    static func normalize(
        coins: [Coin],
        blockchainRecords: [BlockchainRecord],
        tokenRecords: [TokenRecord]
    ) -> NormalizedData {
        var normalizedCoins = coins
        if let index = normalizedCoins.firstIndex(where: { $0.uid == nativeCoin.uid }) {
            let existing = normalizedCoins[index]
            normalizedCoins[index] = Coin(
                uid: nativeCoin.uid,
                name: nativeCoin.name,
                code: nativeCoin.code,
                marketCapRank: existing.marketCapRank,
                coinGeckoId: existing.coinGeckoId ?? nativeCoin.coinGeckoId,
                image: existing.image
            )
        } else {
            normalizedCoins.append(nativeCoin)
        }

        var normalizedBlockchains = blockchainRecords.filter { $0.uid != blockchainUid }
        normalizedBlockchains.append(
            BlockchainRecord(
                uid: blockchainUid,
                name: "Cosmos Hub",
                explorerUrl: "https://www.mintscan.io/cosmos/address/$ref"
            )
        )

        var normalizedTokens = tokenRecords.filter {
            !($0.blockchainUid == blockchainUid && $0.type == "native")
        }
        normalizedTokens.append(
            TokenRecord(
                coinUid: nativeCoin.uid,
                blockchainUid: blockchainUid,
                type: "native",
                decimals: 6
            )
        )

        return NormalizedData(
            coins: normalizedCoins,
            blockchainRecords: normalizedBlockchains,
            tokenRecords: normalizedTokens
        )
    }
}
