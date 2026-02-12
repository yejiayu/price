import Foundation

enum ChartPreference: String, Equatable {
    case tradingView = "TV"
    case dexScreener = "DEX"
}

struct PriceQuote: Equatable {
    let title: String
    let symbol: String
    let priceUSD: Double
    let change24h: Double?
    let source: String
    let iconURL: URL?
    let marketCapRank: Int?
    let tvSymbol: String?
    let tvSearchQuery: String
    let dexChartURL: URL?
    let preferredChart: ChartPreference
    let sparkline24h: [Double]?

    func withMappedChart(
        iconURL: URL?,
        marketCapRank: Int?,
        tvSymbol: String?,
        tvSearchQuery: String,
        preferredChart: ChartPreference,
        sparkline24h: [Double]?
    ) -> PriceQuote {
        PriceQuote(
            title: title,
            symbol: symbol,
            priceUSD: priceUSD,
            change24h: change24h,
            source: source,
            iconURL: iconURL ?? self.iconURL,
            marketCapRank: marketCapRank ?? self.marketCapRank,
            tvSymbol: tvSymbol,
            tvSearchQuery: tvSearchQuery,
            dexChartURL: dexChartURL,
            preferredChart: preferredChart,
            sparkline24h: sparkline24h ?? self.sparkline24h
        )
    }
}

enum QuoteError: LocalizedError {
    case notFound

    var errorDescription: String? {
        switch self {
        case .notFound:
            return "No matching token or contract was found."
        }
    }
}
