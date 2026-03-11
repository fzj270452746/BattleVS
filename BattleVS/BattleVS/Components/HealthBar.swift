import SpriteKit

// MARK: - Health Bar UI Component
class VitalityGaugeNode: SKNode {

    private let barWidth: CGFloat
    private let barHeight: CGFloat
    private let maximumPoints: Int
    private var currentPoints: Int

    private let containerSprite: SKSpriteNode
    private var heartNodes: [SKSpriteNode] = []
    private let titleLabel: SKLabelNode

    init(
        maxPoints: Int = NexusConstants.maximumVitality,
        barWidth: CGFloat = 120,
        barHeight: CGFloat = 24,
        ownerName: String = "Player"
    ) {
        self.maximumPoints = maxPoints
        self.currentPoints = maxPoints
        self.barWidth = barWidth
        self.barHeight = barHeight

        // Background container
        let bgTexture = PrismTextureForge.frostedPanel(
            size: CGSize(width: barWidth + 20, height: barHeight + 30),
            fillColor: UIColor.white.withAlphaComponent(0.15),
            cornerRadius: 10,
            shadowRadius: 4,
            shadowOpacity: 0.1
        )
        containerSprite = SKSpriteNode(texture: bgTexture,
                                        size: CGSize(width: barWidth + 20, height: barHeight + 30))
        containerSprite.zPosition = 0

        // Title
        titleLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        titleLabel.text = ownerName
        titleLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(11)
        titleLabel.fontColor = .white
        titleLabel.verticalAlignmentMode = .top
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.zPosition = 1

        super.init()

        addChild(containerSprite)

        titleLabel.position = CGPoint(x: 0, y: barHeight / 2 + 8)
        addChild(titleLabel)

        assembleHeartIcons()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func assembleHeartIcons() {
        heartNodes.forEach { $0.removeFromParent() }
        heartNodes.removeAll()

        let heartSize: CGFloat = barHeight - 2
        let spacing: CGFloat = 4
        let totalWidth = CGFloat(maximumPoints) * heartSize + CGFloat(maximumPoints - 1) * spacing
        let startX = -totalWidth / 2 + heartSize / 2

        for i in 0..<maximumPoints {
            let heart = createHeartSprite(size: heartSize, filled: i < currentPoints)
            heart.position = CGPoint(x: startX + CGFloat(i) * (heartSize + spacing), y: -4)
            heart.zPosition = 2
            addChild(heart)
            heartNodes.append(heart)
        }
    }

    private func createHeartSprite(size: CGFloat, filled: Bool) -> SKSpriteNode {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        let image = renderer.image { ctx in
            let rect = CGRect(x: 2, y: 2, width: size - 4, height: size - 4)
            let color = filled ? LuminaPalette.dangerCrimson : LuminaPalette.defeatAsh.withAlphaComponent(0.4)
            ctx.cgContext.setFillColor(color.cgColor)
            ctx.cgContext.fillEllipse(in: rect)

            if filled {
                // Inner glow
                let innerRect = rect.insetBy(dx: 3, dy: 3)
                ctx.cgContext.setFillColor(UIColor.white.withAlphaComponent(0.3).cgColor)
                ctx.cgContext.fillEllipse(in: innerRect)
            }
        }
        let texture = SKTexture(image: image)
        return SKSpriteNode(texture: texture, size: CGSize(width: size, height: size))
    }

    func refreshVitality(to newPoints: Int) {
        let oldPoints = currentPoints
        currentPoints = max(0, min(maximumPoints, newPoints))

        if currentPoints < oldPoints {
            // Animate damage
            for i in currentPoints..<oldPoints {
                guard i < heartNodes.count else { continue }
                let heart = heartNodes[i]
                let shatter = SKAction.sequence([
                    SKAction.scale(to: 1.3, duration: 0.1),
                    SKAction.fadeOut(withDuration: 0.2),
                    SKAction.run { [weak self] in
                        guard let self = self else { return }
                        heart.texture = self.createHeartSprite(size: self.barHeight - 2, filled: false).texture
                        heart.alpha = 1.0
                        heart.setScale(1.0)
                    }
                ])
                heart.run(shatter)
            }
        } else {
            assembleHeartIcons()
        }
    }
}
