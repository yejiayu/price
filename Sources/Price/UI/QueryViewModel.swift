import Foundation
import SwiftUI

final class QueryViewModel: ObservableObject {
    @Published var query = ""
    @Published var isLoading = false
    @Published var quote: PriceQuote?
    @Published var errorMessage: String?
    @Published var showOpenConfirm = false

    private let service = QueryService()
    private var debounceTask: Task<Void, Never>?
    private var latestSearchID = UUID()

    func scheduleAutoSearch() {
        debounceTask?.cancel()

        let input = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if input.isEmpty {
            quote = nil
            errorMessage = nil
            isLoading = false
            return
        }

        if input.count < 2 && !looksLikeContractAddress(input) {
            return
        }

        debounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            await self?.runSearch(input: input, clearExisting: false)
        }
    }

    func search() {
        let input = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else { return }
        debounceTask?.cancel()
        Task { [weak self] in
            await self?.runSearch(input: input, clearExisting: true)
        }
    }

    func openChartInBrowser() {
        guard let url = preferredChartURL() else { return }
        BrowserOpener.open(url: url)
    }

    func preferredChartURL() -> URL? {
        guard let quote else { return nil }
        if quote.preferredChart == .dexScreener, let dexURL = quote.dexChartURL {
            return dexURL
        }
        return tradingViewURL(for: quote)
    }

    func preferredChartLabel() -> String {
        guard let quote else { return "Chart" }
        return quote.preferredChart == .dexScreener ? "DEX" : "TV"
    }

    func formattedPrice(_ value: Double) -> String {
        let absValue = abs(value)
        let maxFractionDigits: Int
        if absValue >= 1000 {
            maxFractionDigits = 2
        } else if absValue >= 1 {
            maxFractionDigits = 4
        } else if absValue >= 0.01 {
            maxFractionDigits = 6
        } else if absValue >= 0.0001 {
            maxFractionDigits = 8
        } else {
            maxFractionDigits = 10
        }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maxFractionDigits
        let formatted = formatter.string(from: NSNumber(value: value)) ?? String(value)
        return "$\(formatted)"
    }

    private func runSearch(input: String, clearExisting: Bool) async {
        let searchID = UUID()
        latestSearchID = searchID

        isLoading = true
        errorMessage = nil
        if clearExisting {
            quote = nil
        }

        do {
            let result = try await service.fetchQuote(input: input)
            guard latestSearchID == searchID else { return }
            quote = result
        } catch {
            guard latestSearchID == searchID else { return }
            errorMessage = error.localizedDescription
        }

        guard latestSearchID == searchID else { return }
        isLoading = false
    }

    private func looksLikeContractAddress(_ input: String) -> Bool {
        let evm = input.range(of: "^0x[a-fA-F0-9]{40}$", options: .regularExpression) != nil
        let sol = input.range(of: "^[1-9A-HJ-NP-Za-km-z]{32,44}$", options: .regularExpression) != nil
        return evm || sol
    }

    private func tradingViewURL(for quote: PriceQuote) -> URL? {
        if let tvSymbol = quote.tvSymbol,
           let url = URL(string: "https://www.tradingview.com/chart/?symbol=\(tvSymbol)") {
            return url
        }

        let encoded = quote.tvSearchQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? quote.tvSearchQuery
        return URL(string: "https://www.tradingview.com/symbols/?query=\(encoded)")
    }
}
