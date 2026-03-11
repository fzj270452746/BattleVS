import UIKit
import SpriteKit

// MARK: - Screen Adaptor for universal sizing
struct ZephyrScreenAdaptor {

    static var canvasBounds: CGRect {
        return UIScreen.main.bounds
    }

    static var canvasWidth: CGFloat {
        return canvasBounds.width
    }

    static var canvasHeight: CGFloat {
        return canvasBounds.height
    }

    static var safeAreaInsets: UIEdgeInsets {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return .zero
        }
        return window.safeAreaInsets
    }

    /// Proportional width based on 375pt design width
    static func proportionalWidth(_ value: CGFloat) -> CGFloat {
        return canvasWidth * value / 375.0
    }

    /// Proportional height based on 812pt design height
    static func proportionalHeight(_ value: CGFloat) -> CGFloat {
        return canvasHeight * value / 812.0
    }

    /// Font size adapted to screen
    static func adaptiveFont(_ baseSize: CGFloat) -> CGFloat {
        let scaleFactor = min(canvasWidth / 375.0, canvasHeight / 812.0)
        return baseSize * max(scaleFactor, 0.75)
    }

    /// Check if device is iPad in compatibility mode
    static var isCompactPadLayout: Bool {
        return UIDevice.current.userInterfaceIdiom == .pad
    }

    /// Scene size for SpriteKit (always portrait)
    static var arenaSize: CGSize {
        return CGSize(width: canvasWidth, height: canvasHeight)
    }
}
