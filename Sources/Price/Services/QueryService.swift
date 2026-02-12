import Foundation

struct QueryService {
    private let coinGecko = CoinGeckoClient()
    private let dexScreener = DexScreenerClient()
    private let majorSymbols: Set<String> = ["BTC", "ETH", "SOL", "BNB", "XRP", "ADA", "DOGE", "TRX", "DOT", "LINK", "AVAX"]

    func fetchQuote(input raw: String) async throws -> PriceQuote {
        let input = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else {
            throw QuoteError.notFound
        }

        if isEVMAddress(input) || isSolAddress(input) {
            do {
                let dexQuote = try await dexScreener.fetchByTokenAddress(input)
                return await enrichDexQuote(dexQuote)
            } catch {
                return try await coinGecko.fetchQuote(for: input)
            }
        }

        do {
            return try await coinGecko.fetchQuote(for: input)
        } catch {
            return try await dexScreener.fetchByTokenAddress(input)
        }
    }

    private func isEVMAddress(_ input: String) -> Bool {
        let pattern = "^0x[a-fA-F0-9]{40}$"
        return input.range(of: pattern, options: .regularExpression) != nil
    }

    private func isSolAddress(_ input: String) -> Bool {
        let pattern = "^[1-9A-HJ-NP-Za-km-z]{32,44}$"
        return input.range(of: pattern, options: .regularExpression) != nil
    }

    private func enrichDexQuote(_ dexQuote: PriceQuote) async -> PriceQuote {
        do {
            let mapped = try await coinGecko.fetchQuote(for: dexQuote.symbol)
            let combinedQuery = "\(dexQuote.tvSearchQuery) \(mapped.tvSearchQuery)"
            let preferTV = shouldPreferTradingView(symbol: dexQuote.symbol, rank: mapped.marketCapRank)

            return dexQuote.withMappedChart(
                iconURL: mapped.iconURL,
                marketCapRank: mapped.marketCapRank,
                tvSymbol: mapped.tvSymbol,
                tvSearchQuery: combinedQuery,
                preferredChart: preferTV ? .tradingView : .dexScreener,
                sparkline24h: mapped.sparkline24h
            )
        } catch {
            return dexQuote
        }
    }

    private func shouldPreferTradingView(symbol: String, rank: Int?) -> Bool {
        if majorSymbols.contains(symbol) {
            return true
        }
        if let rank {
            return rank <= 200
        }
        return false
    }
}
