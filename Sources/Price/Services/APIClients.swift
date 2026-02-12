import Foundation

struct CoinGeckoClient {
    private let session: URLSession = .shared

    func fetchQuote(for query: String) async throws -> PriceQuote {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let searchURL = URL(string: "https://api.coingecko.com/api/v3/search?query=\(encoded)")!
        let searchData = try await session.data(from: searchURL).0
        let search = try JSONDecoder().decode(CGSearchResponse.self, from: searchData)

        guard let coin = search.coins.first else {
            throw QuoteError.notFound
        }

        let marketsURL = URL(string: "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&ids=\(coin.id)&price_change_percentage=24h&sparkline=true")!
        let marketData = try await session.data(from: marketsURL).0
        let markets = try JSONDecoder().decode([CGMarket].self, from: marketData)
        guard let market = markets.first else {
            throw QuoteError.notFound
        }

        let sparkline = buildSparkline(
            from: market.sparklineIn7D?.price ?? [],
            currentPrice: market.currentPrice,
            change24h: market.priceChangePercentage24h
        )
        let symbol = market.symbol.uppercased()
        let tv = "BINANCE:\(symbol)USDT"
        return PriceQuote(
            title: market.name,
            symbol: symbol,
            priceUSD: market.currentPrice,
            change24h: market.priceChangePercentage24h,
            source: "CoinGecko",
            iconURL: URL(string: market.image),
            marketCapRank: market.marketCapRank,
            tvSymbol: tv,
            tvSearchQuery: symbol,
            dexChartURL: nil,
            preferredChart: .tradingView,
            sparkline24h: sparkline
        )
    }

    private func buildSparkline(from sparkline7d: [Double], currentPrice: Double, change24h: Double?) -> [Double] {
        if sparkline7d.count >= 2 {
            // 7d sparkline is typically ~168 points (hourly). Keep the most recent 24 points.
            return Array(sparkline7d.suffix(24))
        }

        // Fallback: approximate a 24h mini trend from current price + 24h percentage.
        if let change24h {
            let ratio = 1.0 + (change24h / 100.0)
            if ratio != 0 {
                let pastPrice = currentPrice / ratio
                return [pastPrice, currentPrice]
            }
        }

        return []
    }
}

struct DexScreenerClient {
    private let session: URLSession = .shared

    func fetchByTokenAddress(_ address: String) async throws -> PriceQuote {
        let url = URL(string: "https://api.dexscreener.com/latest/dex/tokens/\(address)")!
        let data = try await session.data(from: url).0
        let response = try JSONDecoder().decode(DexResponse.self, from: data)

        guard let pairs = response.pairs,
              let pair = pairs.sorted(by: { ($0.liquidity?.usd ?? 0) > ($1.liquidity?.usd ?? 0) }).first,
              let priceText = pair.priceUsd,
              let price = Double(priceText)
        else {
            throw QuoteError.notFound
        }

        let symbol = pair.baseToken.symbol.uppercased()
        let quoteSymbol = pair.quoteToken.symbol.uppercased()
        let searchHints = "\(symbol)\(quoteSymbol) \(symbol)USDT \(symbol)"
        return PriceQuote(
            title: pair.baseToken.name,
            symbol: symbol,
            priceUSD: price,
            change24h: pair.priceChange?.h24,
            source: "DexScreener",
            iconURL: nil,
            marketCapRank: nil,
            tvSymbol: nil,
            tvSearchQuery: searchHints,
            dexChartURL: URL(string: pair.url),
            preferredChart: .dexScreener,
            sparkline24h: nil
        )
    }
}

private struct CGSearchResponse: Decodable {
    let coins: [CGCoin]
}

private struct CGCoin: Decodable {
    let id: String
}

private struct CGMarket: Decodable {
    let name: String
    let symbol: String
    let currentPrice: Double
    let priceChangePercentage24h: Double?
    let marketCapRank: Int?
    let image: String
    let sparklineIn7D: CGSparkline?

    enum CodingKeys: String, CodingKey {
        case name
        case symbol
        case currentPrice = "current_price"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case marketCapRank = "market_cap_rank"
        case image
        case sparklineIn7D = "sparkline_in_7d"
    }
}

private struct CGSparkline: Decodable {
    let price: [Double]
}

private struct DexResponse: Decodable {
    let pairs: [DexPair]?
}

private struct DexPair: Decodable {
    let baseToken: DexToken
    let quoteToken: DexToken
    let priceUsd: String?
    let priceChange: DexPriceChange?
    let liquidity: DexLiquidity?
    let url: String
}

private struct DexToken: Decodable {
    let name: String
    let symbol: String
}

private struct DexPriceChange: Decodable {
    let h24: Double?
}

private struct DexLiquidity: Decodable {
    let usd: Double?
}
