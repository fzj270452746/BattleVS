import SpriteKit

// MARK: - Hat Selection Card
class EmblemCardNode: SKNode {

    let emblem: CrownEmblem
    private let cardSprite: SKSpriteNode
    private let hatSprite: SKSpriteNode
    private let nameLabel: SKLabelNode
    private let glowNode: SKShapeNode

    private var isChosen: Bool = false
    private var isLocked: Bool = false

    var selectionCallback: ((CrownEmblem) -> Void)?

    private let cardDimension: CGFloat

    init(emblem: CrownEmblem, dimension: CGFloat = 80, locked: Bool = false) {
        self.emblem = emblem
        self.cardDimension = dimension
        self.isLocked = locked

        // Card background
        let cardTexture = PrismTextureForge.frostedPanel(
            size: CGSize(width: dimension, height: dimension + 22),
            fillColor: UIColor.white.withAlphaComponent(0.92),
            cornerRadius: 14,
            shadowRadius: 5,
            shadowOpacity: 0.12
        )
        cardSprite = SKSpriteNode(texture: cardTexture,
                                   size: CGSize(width: dimension + 10, height: dimension + 32))
        cardSprite.zPosition = 0

        // Hat image
        let hatTexture = SKTexture(imageNamed: emblem.rawValue)
        let hatSize = dimension * 0.65
        hatSprite = SKSpriteNode(texture: hatTexture,
                                  size: CGSize(width: hatSize, height: hatSize))
        hatSprite.zPosition = 1
        hatSprite.position = CGPoint(x: 0, y: 6)

        // Name label
        nameLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        nameLabel.text = emblem.displayTitle
        nameLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(9)
        nameLabel.fontColor = SKColor(cgColor: LuminaPalette.inkDark.cgColor)
        nameLabel.verticalAlignmentMode = .center
        nameLabel.horizontalAlignmentMode = .center
        nameLabel.zPosition = 2
        nameLabel.position = CGPoint(x: 0, y: -(dimension / 2) + 2)

        // Selection glow
        glowNode = SKShapeNode(rectOf: CGSize(width: dimension + 6, height: dimension + 28),
                                cornerRadius: 16)
        glowNode.strokeColor = SKColor(cgColor: LuminaPalette.auroraStart.cgColor)
        glowNode.lineWidth = 3
        glowNode.glowWidth = 4
        glowNode.zPosition = -1
        glowNode.alpha = 0

        super.init()

        isUserInteractionEnabled = true
        addChild(cardSprite)
        addChild(hatSprite)
        addChild(nameLabel)
        addChild(glowNode)

        if locked {
            applyLockedAppearance()
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func applyLockedAppearance() {
        hatSprite.alpha = 0.3
        let lockLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        lockLabel.text = "🔒"
        lockLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(24)
        lockLabel.verticalAlignmentMode = .center
        lockLabel.position = CGPoint(x: 0, y: 6)
        lockLabel.zPosition = 3
        lockLabel.name = "lockIcon"
        addChild(lockLabel)
        nameLabel.fontColor = SKColor(cgColor: LuminaPalette.defeatAsh.cgColor)
    }

    func markSelected(_ selected: Bool) {
        isChosen = selected
        if selected {
            glowNode.run(SKAction.fadeAlpha(to: 1.0, duration: 0.15))
            let bounce = SKAction.sequence([
                SKAction.scale(to: 1.08, duration: 0.1),
                SKAction.scale(to: 1.0, duration: 0.1)
            ])
            run(bounce)
        } else {
            glowNode.run(SKAction.fadeAlpha(to: 0.0, duration: 0.15))
        }
    }

    // MARK: - Touch

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isLocked else { return }
        run(SKAction.scale(to: 0.93, duration: 0.06))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isLocked else { return }
        run(SKAction.scale(to: 1.0, duration: 0.06)) { [weak self] in
            guard let self = self, let touch = touches.first else { return }
            let loc = touch.location(in: self.parent ?? self)
            if self.contains(loc) {
                self.selectionCallback?(self.emblem)
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        run(SKAction.scale(to: 1.0, duration: 0.06))
    }
}
