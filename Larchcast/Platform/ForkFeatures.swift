// Modified for the Larchcast fork on 2026-12-19.
// Larchcast modifications Copyright (C) 2026 Alexander Willner.
// Based on Tinycast, Copyright (C) 2026 Abue Ammar, AGPL-3.0-or-later.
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
