import UIKit
import SpriteKit

// MARK: - Color Palette with fresh gradient themes
struct LuminaPalette {

    // Primary gradient pair
    static let auroraStart = UIColor(red: 0.40, green: 0.73, blue: 1.00, alpha: 1.0)  // Sky blue
    static let auroraEnd   = UIColor(red: 0.58, green: 0.44, blue: 0.98, alpha: 1.0)  // Soft purple

    // Secondary gradient pair
    static let petalStart  = UIColor(red: 1.00, green: 0.62, blue: 0.50, alpha: 1.0)  // Coral
    static let petalEnd    = UIColor(red: 1.00, green: 0.42, blue: 0.58, alpha: 1.0)  // Rose

    // Accent gradient pair
    static let mintStart   = UIColor(red: 0.30, green: 0.87, blue: 0.72, alpha: 1.0)  // Mint
    static let mintEnd     = UIColor(red: 0.20, green: 0.70, blue: 0.90, alpha: 1.0)  // Teal

    // Victory / Defeat
    static let triumphGold   = UIColor(red: 1.00, green: 0.84, blue: 0.25, alpha: 1.0)
    static let defeatAsh     = UIColor(red: 0.55, green: 0.55, blue: 0.60, alpha: 1.0)

    // UI Elements
    static let canvasWhite   = UIColor(red: 0.98, green: 0.98, blue: 1.00, alpha: 1.0)
    static let inkDark       = UIColor(red: 0.15, green: 0.15, blue: 0.22, alpha: 1.0)
    static let dimOverlay    = UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.55)

    // Health bar
    static let vitalGreen    = UIColor(red: 0.30, green: 0.85, blue: 0.45, alpha: 1.0)
    static let cautionAmber  = UIColor(red: 1.00, green: 0.75, blue: 0.20, alpha: 1.0)
    static let dangerCrimson = UIColor(red: 0.95, green: 0.30, blue: 0.30, alpha: 1.0)

    // Button states
    static let buttonPrimary   = UIColor(red: 0.35, green: 0.55, blue: 1.00, alpha: 1.0)
    static let buttonHighlight = UIColor(red: 0.45, green: 0.65, blue: 1.00, alpha: 1.0)
    static let buttonDisabled  = UIColor(red: 0.75, green: 0.75, blue: 0.80, alpha: 1.0)

    // Locked hat overlay
    static let frostedLock = UIColor(red: 0.60, green: 0.60, blue: 0.65, alpha: 0.7)

    // SKColor conversions
    static func skColor(_ uiColor: UIColor) -> SKColor {
        return SKColor(cgColor: uiColor.cgColor)
    }
}
