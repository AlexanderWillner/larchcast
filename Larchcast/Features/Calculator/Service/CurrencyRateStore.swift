import Foundation

/// Reads cached exchange rates only once the fork has its own rate service.
/// The upstream hosted rate feed is not called; conversion stays unavailable until then.
@MainActor
@Observable
final class CurrencyRateStore {
    private(set) var rates: CurrencyRates?
    private(set) var isRefreshing = false

    private let fileURL = AppPaths.caches().appendingPathComponent("currency-rates.json")

    init() {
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
    }
}
