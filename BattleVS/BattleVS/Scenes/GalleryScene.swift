import SpriteKit

// MARK: - Hat Collection / Gallery Scene
class GalleryShowcaseScene: SKScene {

    private let arbiter = EncounterArbiter.shared

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        composeBackdrop()
        composeHeader()
        composeHatGrid()
        composeBackButton()
    }

    // MARK: - Background

    private func composeBackdrop() {
        let tex = PrismTextureForge.diagonalGradient(
            size: size,
            startColor: UIColor(red: 0.95, green: 0.85, blue: 0.50, alpha: 1.0),
            endColor: UIColor(red: 1.0, green: 0.55, blue: 0.40, alpha: 1.0)
        )
        let bg = SKSpriteNode(texture: tex, size: size)
        bg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bg.zPosition = -100
        addChild(bg)
    }

    // MARK: - Header

    private func composeHeader() {
        let safeTop = size.height - ZephyrScreenAdaptor.safeAreaInsets.top - 20

        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.text = "Hat Collection"
        titleLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(28)
        titleLabel.fontColor = .white
        titleLabel.position = CGPoint(x: size.width / 2, y: safeTop - 20)
        titleLabel.zPosition = 10
        addChild(titleLabel)

        let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        scoreLabel.text = "Total Score: \(arbiter.voyagerProfile.accumulatedScore)"
        scoreLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(14)
        scoreLabel.fontColor = SKColor.white.withAlphaComponent(0.8)
        scoreLabel.position = CGPoint(x: size.width / 2, y: safeTop - 48)
        scoreLabel.zPosition = 10
        addChild(scoreLabel)

        let countLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        let unlocked = arbiter.voyagerProfile.unlockedEmblems.count
        let total = CrownEmblem.allCases.count
        countLabel.text = "\(unlocked)/\(total) Collected"
        countLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(12)
        countLabel.fontColor = SKColor.white.withAlphaComponent(0.65)
        countLabel.position = CGPoint(x: size.width / 2, y: safeTop - 68)
        countLabel.zPosition = 10
        addChild(countLabel)
    }

    // MARK: - Hat Grid

    private func composeHatGrid() {
        let allHats = CrownEmblem.allCases
        let profile = arbiter.voyagerProfile

        let cardSize: CGFloat = ZephyrScreenAdaptor.proportionalWidth(70)
        let columns = 3
        let spacing: CGFloat = 12
        let startY = size.height * 0.68

        for (index, hat) in allHats.enumerated() {
            let row = index / columns
            let col = index % columns

            let panelW = cardSize + 30
            let panelH = cardSize + 60
            let totalRowWidth = CGFloat(columns) * panelW + CGFloat(columns - 1) * spacing
            let startX = (size.width - totalRowWidth) / 2 + panelW / 2

            let isUnlocked = profile.hasUnlocked(hat)

            // Card container
            let panelTex = PrismTextureForge.frostedPanel(
                size: CGSize(width: panelW, height: panelH),
                fillColor: UIColor.white.withAlphaComponent(isUnlocked ? 0.92 : 0.5),
                cornerRadius: 16,
                shadowRadius: 5,
                shadowOpacity: 0.12
            )
            let panel = SKSpriteNode(texture: panelTex,
                                      size: CGSize(width: panelW + 10, height: panelH + 10))
            panel.position = CGPoint(
                x: startX + CGFloat(col) * (panelW + spacing),
                y: startY - CGFloat(row) * (panelH + spacing)
            )
            panel.zPosition = 10
            addChild(panel)

            // Hat image
            let hatSprite = SKSpriteNode(imageNamed: hat.rawValue)
            let hatImgSize = cardSize * 0.55
            hatSprite.size = CGSize(width: hatImgSize, height: hatImgSize)
            hatSprite.position = CGPoint(x: 0, y: 12)
            hatSprite.zPosition = 1
            hatSprite.alpha = isUnlocked ? 1.0 : 0.3
            panel.addChild(hatSprite)

            // Name
            let nameLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
            nameLabel.text = hat.displayTitle
            nameLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(11)
            nameLabel.fontColor = SKColor(cgColor: (isUnlocked ? LuminaPalette.inkDark : LuminaPalette.defeatAsh).cgColor)
            nameLabel.position = CGPoint(x: 0, y: -hatImgSize / 2 - 2)
            nameLabel.zPosition = 1
            panel.addChild(nameLabel)

            // Status text
            let statusLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
            if isUnlocked {
                statusLabel.text = hat.flavorText
                statusLabel.fontColor = SKColor(cgColor: LuminaPalette.inkDark.withAlphaComponent(0.5).cgColor)
            } else {
                statusLabel.text = "Unlock: \(hat.unlockCost) pts"
                statusLabel.fontColor = SKColor(cgColor: LuminaPalette.petalEnd.cgColor)
            }
            statusLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(9)
            statusLabel.position = CGPoint(x: 0, y: -hatImgSize / 2 - 16)
            statusLabel.zPosition = 1
            panel.addChild(statusLabel)

            // Lock icon for locked hats
            if !isUnlocked {
                let lockLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
                lockLabel.text = "🔒"
                lockLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(22)
                lockLabel.verticalAlignmentMode = .center
                lockLabel.position = CGPoint(x: 0, y: 12)
                lockLabel.zPosition = 2
                panel.addChild(lockLabel)
            }

            // Tier badge
            let tierBadge = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
            tierBadge.text = hat.isBaseTier ? "BASE" : "ADV"
            tierBadge.fontSize = ZephyrScreenAdaptor.adaptiveFont(8)
            tierBadge.fontColor = SKColor(cgColor: (hat.isBaseTier ? LuminaPalette.mintStart : LuminaPalette.auroraEnd).cgColor)
            tierBadge.position = CGPoint(x: 0, y: panelH / 2 - 18)
            tierBadge.zPosition = 1
            panel.addChild(tierBadge)
        }
    }

    // MARK: - Back Button

    private func composeBackButton() {
        let safeBottom = ZephyrScreenAdaptor.safeAreaInsets.bottom + 20

        let backBtn = RadiantButtonNode(
            inscription: "← Back to Menu",
            dimensions: CGSize(width: 180, height: 44),
            gradientStart: UIColor.white.withAlphaComponent(0.3),
            gradientEnd: UIColor.white.withAlphaComponent(0.15),
            fontSize: 15,
            cornerRadius: 22
        )
        backBtn.position = CGPoint(x: size.width / 2, y: safeBottom + 22)
        backBtn.zPosition = 20
        backBtn.attachCallback { [weak self] in
            guard let self = self else { return }
            let menu = FoyerGatewayScene(size: self.size)
            menu.scaleMode = .aspectFill
            self.view?.presentScene(menu, transition: SKTransition.push(with: .down, duration: 0.4))
        }
        addChild(backBtn)
    }
}
