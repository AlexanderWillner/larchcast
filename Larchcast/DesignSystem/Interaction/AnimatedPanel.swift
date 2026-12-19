import AppKit

/// A panel that opens and closes with AppKit's document-window animation while Larchcast animates.
@MainActor
protocol AnimatedPanel: NSPanel {}

extension AnimatedPanel {
    func followMotion() {
        animationBehavior = Motion.isEnabled ? .documentWindow : .none
    }
}
