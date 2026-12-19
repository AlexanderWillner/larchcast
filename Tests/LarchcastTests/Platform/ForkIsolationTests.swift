import Foundation
import Testing

@testable import Larchcast

struct ForkIsolationTests {
    @Test func servicesWaitForForkOwnedInfrastructure() {
        #expect(!ForkFeatures.cloudSyncEnabled)
        #expect(!ForkFeatures.currencyConversionEnabled)
        #expect(!ForkFeatures.flightTrackerEnabled)
    }

    @MainActor @Test func cloudSyncPreferenceStaysOffInFork() throws {
        let scratch = try ScratchDefaults("fork-cloud-sync")
        scratch.defaults.set(true, forKey: AppSettingsKey.iCloudSyncEnabled.rawValue)
        let settings = AppSettings(defaults: scratch.defaults, domain: scratch.name)
        #expect(!settings.iCloudSyncEnabled)
        settings.iCloudSyncEnabled = true
        #expect(!settings.iCloudSyncEnabled)
    }

    private actor FetchProbe {
        private var calls = 0

        func record() { calls += 1 }
        func count() -> Int { calls }
    }

    @MainActor @Test func currencyRatesAreNotLoadedOrRefreshedInFork() async throws {
        let scratch = try ScratchDirectory("fork-currency")
        let fileURL = scratch.url.appendingPathComponent("currency-rates.json")
        let cached = CurrencyRates(
            base: "USD", rates: ["USD": 1, "EUR": 0.9],
            fetchedAt: Date(timeIntervalSince1970: 1_700_000_000))
        try JSONEncoder().encode(cached).write(to: fileURL)
        let probe = FetchProbe()
        let store = CurrencyRateStore(fileURL: fileURL) {
            await probe.record()
            return (rates: cached, complete: true)
        }
        store.start()
        store.refresh()
        #expect(store.rates == nil)
        #expect(!store.isRefreshing)
        #expect(store.refreshRequests == 0)
        let fetches = await probe.count()
        #expect(fetches == 0)
    }

    @Test func weatherRequestsCarryForkUserAgent() throws {
        let place = WeatherPlace(
            city: "London", latitude: 51.50745, longitude: -0.12767, zone: "Europe/London")
        let request = try #require(WeatherService.request(for: place, previous: nil))
        let userAgent = try #require(request.value(forHTTPHeaderField: "User-Agent"))
        #expect(userAgent.hasPrefix("Larchcast/"))
        #expect(userAgent.hasSuffix(" https://larchcast.netcee.de"))
    }

    @Test func legacySettingsLocationsStayReadable() throws {
        let home = try ScratchDirectory("legacy-home")
        let expected = ["tinycast", "tinycast-dev", "tinycast-beta"].map {
            home.url.appending(path: ".config/\($0)/settings.json")
        }
        for file in expected {
            try FileManager.default.createDirectory(
                at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data("{}".utf8).write(to: file)
        }
        #expect(LegacyDataLocations.tinycastSettingsFiles(home: home.url) == expected)
        for file in expected {
            #expect(FileManager.default.fileExists(atPath: file.path))
        }
        #expect(
            LegacyDataLocations.raycastExtensions(home: home.url).path
                == home.url.appending(path: ".config/raycast/extensions").path)
        #expect(
            LegacyDataLocations.alfredPreferences(home: home.url).path
                == home.url.appending(path: "Library/Application Support/Alfred/Alfred.alfredpreferences").path)
        #expect(
            LegacyDataLocations.pipcastSettings(home: home.url).path
                == home.url.appending(path: ".config/pipcast/settings.json").path)
    }
}
