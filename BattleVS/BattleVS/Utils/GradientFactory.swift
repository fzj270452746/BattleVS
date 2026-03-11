import UIKit
import SpriteKit

// MARK: - Gradient Texture Factory
class PrismTextureForge {

    /// Generate a vertical gradient texture
    static func verticalGradient(
        size: CGSize,
        topColor: UIColor,
        bottomColor: UIColor,
        cornerRadius: CGFloat = 0
    ) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: size)
            let colors = [topColor.cgColor, bottomColor.cgColor]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: colors as CFArray,
                                      locations: [0.0, 1.0])!

            if cornerRadius > 0 {
                let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
                path.addClip()
            }

            ctx.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: size.width / 2, y: 0),
                end: CGPoint(x: size.width / 2, y: size.height),
                options: []
            )
        }
        return SKTexture(image: image)
    }

    /// Generate a horizontal gradient texture
    static func horizontalGradient(
        size: CGSize,
        leftColor: UIColor,
        rightColor: UIColor,
        cornerRadius: CGFloat = 0
    ) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: size)
            let colors = [leftColor.cgColor, rightColor.cgColor]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: colors as CFArray,
                                      locations: [0.0, 1.0])!

            if cornerRadius > 0 {
                let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
                path.addClip()
            }

            ctx.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: size.height / 2),
                end: CGPoint(x: size.width, y: size.height / 2),
                options: []
            )
        }
        return SKTexture(image: image)
    }

    /// Generate a diagonal gradient texture
    static func diagonalGradient(
        size: CGSize,
        startColor: UIColor,
        endColor: UIColor,
        cornerRadius: CGFloat = 0
    ) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: size)
            let colors = [startColor.cgColor, endColor.cgColor]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: colors as CFArray,
                                      locations: [0.0, 1.0])!

            if cornerRadius > 0 {
                let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
                path.addClip()
            }

            ctx.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: size.width, y: size.height),
                options: []
            )
        }
        return SKTexture(image: image)
    }

    /// Generate a rounded rect with solid color and shadow appearance
    static func frostedPanel(
        size: CGSize,
        fillColor: UIColor,
        cornerRadius: CGFloat,
        shadowRadius: CGFloat = 6,
        shadowOpacity: Float = 0.15
    ) -> SKTexture {
        let expandedSize = CGSize(width: size.width + shadowRadius * 2,
                                  height: size.height + shadowRadius * 2)
        let renderer = UIGraphicsImageRenderer(size: expandedSize)
        let image = renderer.image { ctx in
            let context = ctx.cgContext
            let rect = CGRect(x: shadowRadius, y: shadowRadius,
                              width: size.width, height: size.height)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)

            context.setShadow(offset: CGSize(width: 0, height: 2),
                              blur: shadowRadius,
                              color: UIColor(white: 0, alpha: CGFloat(shadowOpacity)).cgColor)
            context.setFillColor(fillColor.cgColor)
            context.addPath(path.cgPath)
            context.fillPath()
        }
        return SKTexture(image: image)
    }

    /// Full-screen background gradient
    static func arenaBackdrop(size: CGSize) -> SKSpriteNode {
        let texture = diagonalGradient(
            size: size,
            startColor: LuminaPalette.auroraStart,
            endColor: LuminaPalette.auroraEnd
        )
        let node = SKSpriteNode(texture: texture, size: size)
        node.zPosition = -100
        return node
    }
}
