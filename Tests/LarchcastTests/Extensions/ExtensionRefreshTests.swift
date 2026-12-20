import Foundation
import Testing

@testable import Larchcast

struct ExtensionRefreshTests {
    @Test(arguments: [
        ("90s", 90.0), ("1m", 60.0), ("2m", 120.0), ("2h", 7200.0), ("1d", 86400.0)
    ])
    func parsesIntervals(_ raw: String, _ expected: TimeInterval) throws {
        let parsed = try #require(ExtensionRefreshPolicy.parse(raw))
        #expect(parsed == expected)
    }

    @Test func backgroundFeedbackSurfacesAsAHUD() {
        func hud(
            _ method: String, _ title: String?, _ message: String? = nil, _ style: String? = nil
        )
            -> String?
        {
            ExtensionRefreshPolicy.backgroundHUD(
                method: method, title: title, message: message, toastStyle: style)
        }
        #expect(hud("showHUD", "3 new alerts") == "3 new alerts")
        #expect(hud("showToast", "Done", "2 files", "SUCCESS") == "Done — 2 files")
        #expect(hud("showToast", "Sync failed", nil, "FAILURE") == "Sync failed")
        #expect(hud("showToast", "Done") == "Done")
        #expect(hud("showToast", "Uploading…", nil, "ANIMATED") == nil)
        #expect(hud("updateToast", "Uploaded", nil, "SUCCESS") == "Uploaded")
        #expect(hud("showHUD", "  \n ") == nil)
        #expect(hud("confirmAlert", "Delete?") == nil)
        #expect(hud("hideToast", nil) == nil)
    }
}
