import SpriteKit

// MARK: - Custom Dialog Overlay (replaces UIAlertController)
class EtherealDialogNode: SKNode {

    private let scrimNode: SKSpriteNode
    private let panelNode: SKSpriteNode
    private let headerLabel: SKLabelNode
    private let bodyLabel: SKLabelNode
    private var actionButtons: [RadiantButtonNode] = []

    private let panelWidth: CGFloat
    private let panelCornerRadius: CGFloat = 20

    init(
        canvasSize: CGSize,
        headline: String,
        narrative: String,
        panelWidth: CGFloat? = nil
    ) {
        self.panelWidth = panelWidth ?? min(canvasSize.width * 0.65, 260)

        // Dim background scrim
        scrimNode = SKSpriteNode(color: SKColor(cgColor: LuminaPalette.dimOverlay.cgColor),
                                  size: canvasSize)
        scrimNode.position = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
        scrimNode.zPosition = 0
        scrimNode.alpha = 0

        // Panel (placeholder, will resize after body measurement)
        let initialPanelHeight: CGFloat = 220
        let panelTexture = PrismTextureForge.verticalGradient(
            size: CGSize(width: self.panelWidth, height: initialPanelHeight),
            topColor: UIColor.white,
            bottomColor: UIColor(red: 0.95, green: 0.95, blue: 1.0, alpha: 1.0),
            cornerRadius: 20
        )
        panelNode = SKSpriteNode(texture: panelTexture,
                                  size: CGSize(width: self.panelWidth, height: initialPanelHeight))
        panelNode.position = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
        panelNode.zPosition = 1
        panelNode.setScale(0.7)
        panelNode.alpha = 0

        // Header
        headerLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        headerLabel.text = headline
        headerLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(20)
        headerLabel.fontColor = SKColor(cgColor: LuminaPalette.inkDark.cgColor)
        headerLabel.verticalAlignmentMode = .center
        headerLabel.horizontalAlignmentMode = .center
        headerLabel.zPosition = 2

        // Body
        bodyLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        bodyLabel.text = narrative
        bodyLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(12)
        bodyLabel.fontColor = SKColor(cgColor: LuminaPalette.inkDark.withAlphaComponent(0.7).cgColor)
        bodyLabel.verticalAlignmentMode = .top
        bodyLabel.horizontalAlignmentMode = .center
        bodyLabel.numberOfLines = 0
        bodyLabel.preferredMaxLayoutWidth = self.panelWidth - 40
        bodyLabel.zPosition = 2

        super.init()

        zPosition = 500
        addChild(scrimNode)
        addChild(panelNode)
        panelNode.addChild(headerLabel)
        panelNode.addChild(bodyLabel)

        // Measure body text and resize panel
        // Layout: 30pt top padding + header + 10pt gap + body + 20pt gap + buttons zone
        let bodyHeight = bodyLabel.frame.height
        let panelHeight = max(initialPanelHeight, 60 + bodyHeight + 70)
        let newTexture = PrismTextureForge.verticalGradient(
            size: CGSize(width: self.panelWidth, height: panelHeight),
            topColor: UIColor.white,
            bottomColor: UIColor(red: 0.95, green: 0.95, blue: 1.0, alpha: 1.0),
            cornerRadius: panelCornerRadius
        )
        panelNode.texture = newTexture
        panelNode.size = CGSize(width: self.panelWidth, height: panelHeight)

        headerLabel.position = CGPoint(x: 0, y: panelHeight / 2 - 30)
        bodyLabel.position = CGPoint(x: 0, y: panelHeight / 2 - 55)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Add action button
    func appendAction(
        title: String,
        gradientStart: UIColor = LuminaPalette.auroraStart,
        gradientEnd: UIColor = LuminaPalette.auroraEnd,
        handler: @escaping () -> Void
    ) {
        let buttonWidth = panelWidth - 60
        let button = RadiantButtonNode(
            inscription: title,
            dimensions: CGSize(width: buttonWidth, height: 42),
            gradientStart: gradientStart,
            gradientEnd: gradientEnd,
            fontSize: 16,
            cornerRadius: 12
        )

        let currentHeight = panelNode.size.height
        // Place button near bottom of panel
        let yOffset: CGFloat = -currentHeight / 2 + 30 + CGFloat(actionButtons.count) * 52
        button.position = CGPoint(x: 0, y: yOffset)
        button.zPosition = 3
        button.attachCallback { [weak self] in
            self?.dismissWithAnimation {
                handler()
            }
        }

        panelNode.addChild(button)
        actionButtons.append(button)

        // Expand panel if buttons overflow
        let buttonsTopEdge = yOffset + 21 // half button height
        let bodyBottomEdge = bodyLabel.position.y - bodyLabel.frame.height
        if buttonsTopEdge > bodyBottomEdge - 10 {
            let extra: CGFloat = buttonsTopEdge - bodyBottomEdge + 20
            let newHeight = currentHeight + extra
            let newTexture = PrismTextureForge.verticalGradient(
                size: CGSize(width: panelWidth, height: newHeight),
                topColor: UIColor.white,
                bottomColor: UIColor(red: 0.95, green: 0.95, blue: 1.0, alpha: 1.0),
                cornerRadius: panelCornerRadius
            )
            panelNode.texture = newTexture
            panelNode.size = CGSize(width: panelWidth, height: newHeight)
        }
    }

    /// Show dialog with spring animation
    func presentWithAnimation() {
        let fadeScrim = SKAction.fadeAlpha(to: 1.0, duration: 0.25)
        scrimNode.run(fadeScrim)

        let appear = SKAction.group([
            SKAction.fadeAlpha(to: 1.0, duration: 0.2),
            SKAction.scale(to: 1.0, duration: 0.3)
        ])
        appear.timingMode = .easeOut
        panelNode.run(appear)
    }

    /// Dismiss dialog
    func dismissWithAnimation(completion: (() -> Void)? = nil) {
        let fadeScrim = SKAction.fadeAlpha(to: 0, duration: 0.2)
        scrimNode.run(fadeScrim)

        let disappear = SKAction.group([
            SKAction.fadeAlpha(to: 0, duration: 0.15),
            SKAction.scale(to: 0.7, duration: 0.2)
        ])
        disappear.timingMode = .easeIn
        panelNode.run(disappear) { [weak self] in
            self?.removeFromParent()
            completion?()
        }
    }
}
