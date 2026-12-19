// Modified for the Larchcast fork on 2026-12-19.
// Larchcast modifications Copyright (C) 2026 Alexander Willner.
// Based on Tinycast, Copyright (C) 2026 Abue Ammar, AGPL-3.0-or-later.
import Foundation

enum FlightService {
    enum Result: Sendable {
        case found(FlightRoute)
        case notFound
        case rateLimited(TimeInterval)
        case unavailable

        var route: FlightRoute? {
            guard case .found(let route) = self else { return nil }
            return route
        }
    }

    /// The fork has no flight-data service yet, so no request URL is constructed.
    static func url(for number: FlightNumber) -> URL? {
        nil
    }

    @concurrent
    static func lookup(_ number: FlightNumber) async throws -> Result {
        guard ForkFeatures.flightTrackerEnabled else { return .unavailable }
        return .unavailable
    }

    static func decode(_ data: Data, response: HTTPURLResponse) throws -> Result {
        if response.statusCode == 429 {
            let seconds = response.value(forHTTPHeaderField: "Retry-After").flatMap(Int.init) ?? 60
            return .rateLimited(TimeInterval(max(1, seconds)))
        }
        guard response.statusCode == 200 else { return .unavailable }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(Response.self, from: data).result
    }

    private struct Response: Decodable {
        private enum CodingKeys: CodingKey { case status, route }

        let result: Result

        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            switch try container.decode(String.self, forKey: .status) {
            case "found":
                let route = try container.decode(FlightRoute.self, forKey: .route)
                let origin = route.origin.code
                let destination = route.destination.code
                guard !origin.isEmpty, !destination.isEmpty, origin != destination else {
                    result = .unavailable
                    return
                }
                result = .found(route)
            case "not-found": result = .notFound
            default: result = .unavailable
            }
        }
    }
}
