import Foundation

/// This channel's own link scheme: `larchcast`, or `larchcast-dev` for Debug. Set in project.yml.
enum AppURLScheme {
    static let current: String = {
        guard let scheme = Bundle.main.object(forInfoDictionaryKey: "LarchcastURLScheme") as? String
        else { preconditionFailure("Info.plist must name LarchcastURLScheme") }
        return scheme
    }()
}
