import SpriteKit

// MARK: - Main Menu Scene
class FoyerGatewayScene: SKScene {

    private let arbiter = EncounterArbiter.shared

    private var titleLabel: SKLabelNode!
    private var subtitleLabel: SKLabelNode!
    private var highScoreLabel: SKLabelNode!
    private var totalScoreLabel: SKLabelNode!

    // Floating hat decoration nodes
    private var ornamentalHats: [SKSpriteNode] = []
    private var difficultyBottomY: CGFloat = 0

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        composeBackdrop()
        composeFloatingOrnaments()
        composeTitleSection()
        composeMenuButtons()
        composeScoreDisplay()
        composeHelpButton()
    }

    // MARK: - Background

    private func composeBackdrop() {
        let backdrop = PrismTextureForge.arenaBackdrop(size: size)
        backdrop.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(backdrop)

        // Decorative top gradient overlay
        let overlaySize = CGSize(width: size.width, height: size.height * 0.35)
        let overlayTexture = PrismTextureForge.verticalGradient(
            size: overlaySize,
            topColor: UIColor.white.withAlphaComponent(0.15),
            bottomColor: UIColor.clear
        )
        let overlay = SKSpriteNode(texture: overlayTexture, size: overlaySize)
        overlay.position = CGPoint(x: size.width / 2, y: size.height - overlaySize.height / 2)
        overlay.zPosition = -90
        addChild(overlay)
    }

    // MARK: - Floating Hat Ornaments

    private func composeFloatingOrnaments() {
        let hatNames = CrownEmblem.baseTierHats.map { $0.rawValue }
        let positions: [(x: CGFloat, y: CGFloat, scale: CGFloat)] = [
            (0.15, 0.88, 0.25),
            (0.85, 0.85, 0.20),
            (0.08, 0.65, 0.18),
            (0.92, 0.68, 0.22)
        ]

        for (index, pos) in positions.enumerated() {
            let hatName = hatNames[index % hatNames.count]
            let hat = SKSpriteNode(imageNamed: hatName)
            hat.size = CGSize(width: 60 * pos.scale / 0.2, height: 60 * pos.scale / 0.2)
            hat.position = CGPoint(x: size.width * pos.x, y: size.height * pos.y)
            hat.alpha = 0.25
            hat.zPosition = -50

            // Gentle floating animation
            let floatUp = SKAction.moveBy(x: 0, y: 12, duration: 2.0 + Double(index) * 0.3)
            let floatDown = SKAction.moveBy(x: 0, y: -12, duration: 2.0 + Double(index) * 0.3)
            floatUp.timingMode = .easeInEaseOut
            floatDown.timingMode = .easeInEaseOut
            hat.run(SKAction.repeatForever(SKAction.sequence([floatUp, floatDown])))

            addChild(hat)
            ornamentalHats.append(hat)
        }
    }

    // MARK: - Title

    private func composeTitleSection() {
        let centerX = size.width / 2
        let safeTop = ZephyrScreenAdaptor.safeAreaInsets.top

        // Logo area - hat icon
        let logoHat = SKSpriteNode(imageNamed: CrownEmblem.crown.rawValue)
        let logoSize = ZephyrScreenAdaptor.proportionalWidth(70)
        logoHat.size = CGSize(width: logoSize, height: logoSize)
        logoHat.position = CGPoint(x: centerX, y: size.height - safeTop - logoSize / 2 - 20)
        logoHat.zPosition = 10

        // Subtle pulse animation
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.05, duration: 1.2),
            SKAction.scale(to: 1.0, duration: 1.2)
        ])
        logoHat.run(SKAction.repeatForever(pulse))
        addChild(logoHat)

        // Title
        titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.text = "HAT BATTLE"
        titleLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(32)
        titleLabel.fontColor = .white
        titleLabel.position = CGPoint(x: centerX, y: logoHat.position.y - logoSize / 2 - 24)
        titleLabel.zPosition = 10
        addChild(titleLabel)

        // Subtitle
        subtitleLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        subtitleLabel.text = "Choose wisely, clash boldly"
        subtitleLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(13)
        subtitleLabel.fontColor = SKColor.white.withAlphaComponent(0.8)
        subtitleLabel.position = CGPoint(x: centerX, y: titleLabel.position.y - 28)
        subtitleLabel.zPosition = 10
        addChild(subtitleLabel)
    }

    // MARK: - Menu Buttons

    private func composeMenuButtons() {
        let centerX = size.width / 2
        let btnWidth = min(size.width * 0.72, 280)
        let btnHeight: CGFloat = 46
        let btnSpacing: CGFloat = 12

        // Start below subtitle
        let topY = subtitleLabel.position.y - 36

        // Classic Mode
        let classicBtn = RadiantButtonNode(
            inscription: "⚔  Classic Mode",
            dimensions: CGSize(width: btnWidth, height: btnHeight),
            gradientStart: LuminaPalette.auroraStart,
            gradientEnd: LuminaPalette.auroraEnd,
            fontSize: 16,
            cornerRadius: btnHeight / 2
        )
        classicBtn.position = CGPoint(x: centerX, y: topY)
        classicBtn.zPosition = 20
        classicBtn.attachCallback { [weak self] in
            self?.launchArenaWithMode(.classic)
        }
        addChild(classicBtn)

        // Survival Mode
        let survivalBtn = RadiantButtonNode(
            inscription: "♾  Survival Mode",
            dimensions: CGSize(width: btnWidth, height: btnHeight),
            gradientStart: LuminaPalette.mintStart,
            gradientEnd: LuminaPalette.mintEnd,
            fontSize: 16,
            cornerRadius: btnHeight / 2
        )
        survivalBtn.position = CGPoint(x: centerX, y: classicBtn.position.y - btnHeight - btnSpacing)
        survivalBtn.zPosition = 20
        survivalBtn.attachCallback { [weak self] in
            self?.launchArenaWithMode(.survival)
        }
        addChild(survivalBtn)

        // Challenge Mode
        let challengeBtn = RadiantButtonNode(
            inscription: "🏆  Challenge Mode",
            dimensions: CGSize(width: btnWidth, height: btnHeight),
            gradientStart: LuminaPalette.petalStart,
            gradientEnd: LuminaPalette.petalEnd,
            fontSize: 16,
            cornerRadius: btnHeight / 2
        )
        challengeBtn.position = CGPoint(x: centerX, y: survivalBtn.position.y - btnHeight - btnSpacing)
        challengeBtn.zPosition = 20
        challengeBtn.attachCallback { [weak self] in
            self?.launchArenaWithMode(.challenge)
        }
        addChild(challengeBtn)

        // Hat Collection
        let collectionBtn = RadiantButtonNode(
            inscription: "📖  Hat Collection",
            dimensions: CGSize(width: btnWidth, height: btnHeight),
            gradientStart: UIColor(red: 0.95, green: 0.85, blue: 0.45, alpha: 1.0),
            gradientEnd: UIColor(red: 1.0, green: 0.65, blue: 0.30, alpha: 1.0),
            textColor: LuminaPalette.inkDark,
            fontSize: 16,
            cornerRadius: btnHeight / 2
        )
        collectionBtn.position = CGPoint(x: centerX, y: challengeBtn.position.y - btnHeight - btnSpacing)
        collectionBtn.zPosition = 20
        collectionBtn.attachCallback { [weak self] in
            self?.navigateToGallery()
        }
        addChild(collectionBtn)

        // Difficulty selector
        composeDifficultySelector(belowY: collectionBtn.position.y - btnHeight / 2 - btnSpacing - 100)
    }

    // MARK: - Difficulty Selector

    private func composeDifficultySelector(belowY: CGFloat) {
        let centerX = size.width / 2

        let diffLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        diffLabel.text = "Difficulty"
        diffLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(13)
        diffLabel.fontColor = .white
        diffLabel.position = CGPoint(x: centerX, y: belowY)
        diffLabel.zPosition = 20
        addChild(diffLabel)

        let difficulties = RivalIntellect.allCases
        let segWidth: CGFloat = 80
        let totalWidth = segWidth * CGFloat(difficulties.count) + 8 * CGFloat(difficulties.count - 1)
        let startX = centerX - totalWidth / 2 + segWidth / 2

        for (index, diff) in difficulties.enumerated() {
            let isSelected = diff == arbiter.voyagerProfile.preferredDifficulty
            let btn = RadiantButtonNode(
                inscription: diff.displayTitle,
                dimensions: CGSize(width: segWidth, height: 34),
                gradientStart: isSelected ? LuminaPalette.auroraStart : UIColor.white.withAlphaComponent(0.25),
                gradientEnd: isSelected ? LuminaPalette.auroraEnd : UIColor.white.withAlphaComponent(0.15),
                fontSize: 13,
                cornerRadius: 17
            )
            btn.position = CGPoint(x: startX + CGFloat(index) * (segWidth + 8), y: belowY - 36)
            btn.zPosition = 20
            btn.name = "difficulty_\(diff.rawValue)"
            btn.attachCallback { [weak self] in
                self?.selectDifficulty(diff)
            }
            addChild(btn)
        }
        // Record the bottom edge of difficulty buttons for score panel positioning
        difficultyBottomY = belowY - 36 - 17 // button centerY - half button height
    }

    private func selectDifficulty(_ difficulty: RivalIntellect) {
        arbiter.voyagerProfile.preferredDifficulty = difficulty
        // Reload scene to refresh UI
        let newScene = FoyerGatewayScene(size: self.size)
        newScene.scaleMode = .aspectFill
        view?.presentScene(newScene, transition: SKTransition.crossFade(withDuration: 0.25))
    }

    // MARK: - Score Display

    private func composeScoreDisplay() {
        let centerX = size.width / 2
        let profile = arbiter.voyagerProfile

        // Score panel
        let panelWidth = min(size.width * 0.6, 220)
        let panelTexture = PrismTextureForge.frostedPanel(
            size: CGSize(width: panelWidth, height: 50),
            fillColor: UIColor.white.withAlphaComponent(0.15),
            cornerRadius: 12,
            shadowRadius: 4,
            shadowOpacity: 0.1
        )
        let panel = SKSpriteNode(texture: panelTexture,
                                  size: CGSize(width: panelWidth + 8, height: 58))
        let safeBottom = ZephyrScreenAdaptor.safeAreaInsets.bottom + 16
        let flowY = difficultyBottomY - 24 - 29 // 24pt gap + half panel height
        panel.position = CGPoint(x: centerX, y: max(flowY, safeBottom + 29))
        panel.zPosition = 10
        addChild(panel)

        highScoreLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        highScoreLabel.text = "Best: \(profile.zenithScore)"
        highScoreLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(13)
        highScoreLabel.fontColor = SKColor(cgColor: LuminaPalette.triumphGold.cgColor)
        highScoreLabel.position = CGPoint(x: -panelWidth * 0.2, y: 0)
        highScoreLabel.zPosition = 1
        highScoreLabel.verticalAlignmentMode = .center
        panel.addChild(highScoreLabel)

        totalScoreLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        totalScoreLabel.text = "Total: \(profile.accumulatedScore)"
        totalScoreLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(13)
        totalScoreLabel.fontColor = .white
        totalScoreLabel.position = CGPoint(x: panelWidth * 0.2, y: 0)
        totalScoreLabel.zPosition = 1
        totalScoreLabel.verticalAlignmentMode = .center
        panel.addChild(totalScoreLabel)
    }

    // MARK: - Help Button

    private func composeHelpButton() {
        let safeTop = ZephyrScreenAdaptor.safeAreaInsets.top + 10
        let helpBtn = RadiantButtonNode(
            inscription: "?",
            dimensions: CGSize(width: 36, height: 36),
            gradientStart: UIColor.white.withAlphaComponent(0.25),
            gradientEnd: UIColor.white.withAlphaComponent(0.15),
            fontSize: 18,
            cornerRadius: 18
        )
        helpBtn.position = CGPoint(x: size.width - 34, y: size.height - safeTop - 24)
        helpBtn.zPosition = 30
        helpBtn.attachCallback { [weak self] in
            self?.showHelpDialog()
        }
        addChild(helpBtn)
    }

    private func showHelpDialog() {
        let helpText = "Pick a hat and clash with the AI!\n\nStraw > Wizard > Crown > Straw\n\nClassic: Beat the AI (3 HP each).\nSurvival: Endless rivals, heal on win.\nChallenge: Limited hats, AI uses all.\n\nUnlock new hats by earning points!"

        let dialog = EtherealDialogNode(
            canvasSize: size,
            headline: "How to Play",
            narrative: helpText
        )
        dialog.appendAction(title: "Got it!") { }
        addChild(dialog)
        dialog.presentWithAnimation()
    }

    // MARK: - Navigation

    private func launchArenaWithMode(_ mode: ArenaMode) {
        let difficulty = arbiter.voyagerProfile.preferredDifficulty
        arbiter.inaugurateSession(mode: mode, difficulty: difficulty)

        let battleScene = SkirmishArenaScene(size: self.size)
        battleScene.scaleMode = .aspectFill
        let transition = SKTransition.push(with: .left, duration: 0.4)
        view?.presentScene(battleScene, transition: transition)
    }

    private func navigateToGallery() {
        let galleryScene = GalleryShowcaseScene(size: self.size)
        galleryScene.scaleMode = .aspectFill
        let transition = SKTransition.push(with: .up, duration: 0.4)
        view?.presentScene(galleryScene, transition: transition)
    }
}
