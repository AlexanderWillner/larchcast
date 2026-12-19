import Foundation

/// Reads cached exchange rates only once the fork has its own rate service.
/// The upstream hosted rate feed is not called; conversion stays unavailable until then.
@MainActor
@Observable
final class CurrencyRateStore {
    typealias Fetch = @Sendable () async -> (rates: CurrencyRates, complete: Bool)?

    private(set) var rates: CurrencyRates?
    private(set) var isRefreshing = false
    /// Accepted refresh requests; stays zero while conversion is disabled.
    private(set) var refreshRequests = 0

    @ObservationIgnored private let fileURL: URL
    @ObservationIgnored private let fetchRates: Fetch

    init(
        fileURL: URL = AppPaths.caches().appendingPathComponent("currency-rates.json"),
        fetchRates: @escaping Fetch = { nil }
    ) {
        self.fileURL = fileURL
        self.fetchRates = fetchRates
        guard ForkFeatures.currencyConversionEnabled,
            let data = try? Data(contentsOf: fileURL),
            let cached = try? JSONDecoder().decode(CurrencyRates.self, from: data)
        else { return }
        rates = cached
    }

    func start() {
        guard ForkFeatures.currencyConversionEnabled else { return }
    }

    func refresh() {
        guard ForkFeatures.currencyConversionEnabled else { return }
        refreshRequests += 1
        guard !isRefreshing else { return }
        isRefreshing = true
        Task {
            _ = await fetchRates()
            isRefreshing = false
        }
    }
}
