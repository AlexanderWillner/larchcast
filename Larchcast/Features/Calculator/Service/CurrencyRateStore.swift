// Modified for the Larchcast fork on 2026-12-19.
// Larchcast modifications Copyright (C) 2026 Alexander Willner.
// Based on Tinycast, Copyright (C) 2026 Abue Ammar, AGPL-3.0-or-later.
import Foundation

/// Cache-only stub for the fork's future rate service. It has no URLSession, no feed parser call
/// and no refresh loop; the injected fetch closure is a test seam that defaults to nil.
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
