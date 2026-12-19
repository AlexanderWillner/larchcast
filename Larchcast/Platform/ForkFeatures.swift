import Foundation

/// Fork switches for services that need infrastructure the fork does not own yet.
enum ForkFeatures {
    /// CloudSync waits for an own CloudKit container and provisioning profile.
    static let cloudSyncEnabled = false
    /// Exchange rates and crypto prices wait for an own rate service.
    static let currencyConversionEnabled = false
    /// The flight tracker waits for an own flight-data service.
    static let flightTrackerEnabled = false
}
