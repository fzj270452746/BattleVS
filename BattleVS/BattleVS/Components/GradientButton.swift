import SpriteKit

// MARK: - Custom Gradient Button for SpriteKit
class RadiantButtonNode: SKNode {

    private let backdropSprite: SKSpriteNode
    private let captionLabel: SKLabelNode
    private var engageCallback: (() -> Void)?

    private let quiescentScale: CGFloat = 1.0
    private let depressedScale: CGFloat = 0.92

    var isInteractive: Bool = true {
        didSet {
            backdropSprite.alpha = isInteractive ? 1.0 : 0.5
        }
    }

    init(
        inscription: String,
        dimensions: CGSize,
        gradientStart: UIColor = LuminaPalette.auroraStart,
        gradientEnd: UIColor = LuminaPalette.auroraEnd,
        textColor: UIColor = .white,
        fontSize: CGFloat = 18,
        cornerRadius: CGFloat = 14
    ) {
        let texture = PrismTextureForge.horizontalGradient(
            size: dimensions,
            leftColor: gradientStart,
            rightColor: gradientEnd,
            cornerRadius: cornerRadius
        )
        backdropSprite = SKSpriteNode(texture: texture, size: dimensions)
        backdropSprite.zPosition = 0

        captionLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        captionLabel.text = inscription
        captionLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(fontSize)
        captionLabel.fontColor = SKColor(cgColor: textColor.cgColor)
        captionLabel.verticalAlignmentMode = .center
        captionLabel.horizontalAlignmentMode = .center
        captionLabel.zPosition = 1

        super.init()
        isUserInteractionEnabled = true
        addChild(backdropSprite)
        addChild(captionLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func attachCallback(_ handler: @escaping () -> Void) {
        engageCallback = handler
    }

    func refreshInscription(_ text: String) {
        captionLabel.text = text
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isInteractive else { return }
        let shrink = SKAction.scale(to: depressedScale, duration: 0.08)
        run(shrink)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isInteractive else { return }
        let restore = SKAction.scale(to: quiescentScale, duration: 0.08)
        run(restore) { [weak self] in
            guard let self = self, let touch = touches.first else { return }
            let location = touch.location(in: self.parent ?? self)
            if self.contains(location) {
                self.engageCallback?()
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        let restore = SKAction.scale(to: quiescentScale, duration: 0.08)
        run(restore)
    }
}
