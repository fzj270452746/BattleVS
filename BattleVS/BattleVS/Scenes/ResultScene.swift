import SpriteKit

// MARK: - Post-Battle Result Scene
class EpilogueCurtainScene: SKScene {

    private var didPlayerWin: Bool = false
    private var finalScore: Int = 0
    private var peakStreak: Int = 0
    private var roundsPlayed: Int = 0
    private var arenaMode: ArenaMode = .classic
    private var rivalsDefeated: Int = 0

    func configureEpilogue(
        didPlayerWin: Bool,
        finalScore: Int,
        peakStreak: Int,
        roundsPlayed: Int,
        mode: ArenaMode,
        rivalsDefeated: Int = 0
    ) {
        self.didPlayerWin = didPlayerWin
        self.finalScore = finalScore
        self.peakStreak = peakStreak
        self.roundsPlayed = roundsPlayed
        self.arenaMode = mode
        self.rivalsDefeated = rivalsDefeated
    }

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        composeBackdrop()
        composeResultDisplay()
        composeStatisticsPanel()
        composeNavigationButtons()
        checkUnlockables()
    }

    // MARK: - Background

    private func composeBackdrop() {
        let topColor = didPlayerWin ? LuminaPalette.mintStart : LuminaPalette.petalEnd
        let bottomColor = didPlayerWin ? LuminaPalette.auroraEnd : LuminaPalette.defeatAsh
        let tex = PrismTextureForge.verticalGradient(size: size, topColor: topColor, bottomColor: bottomColor)
        let bg = SKSpriteNode(texture: tex, size: size)
        bg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bg.zPosition = -100
        addChild(bg)

        // Particle confetti for victory
        if didPlayerWin {
            spawnConfettiEffect()
        }
    }

    private func spawnConfettiEffect() {
        let colors: [UIColor] = [
            LuminaPalette.triumphGold,
            LuminaPalette.auroraStart,
            LuminaPalette.mintStart,
            LuminaPalette.petalStart,
            .white
        ]

        for _ in 0..<25 {
            let confetti = SKSpriteNode(color: SKColor(cgColor: colors.randomElement()!.cgColor),
                                         size: CGSize(width: 6, height: 10))
            confetti.position = CGPoint(x: CGFloat.random(in: 0...size.width),
                                         y: size.height + 20)
            confetti.zPosition = 200
            confetti.zRotation = CGFloat.random(in: 0...CGFloat.pi * 2)
            addChild(confetti)

            let duration = Double.random(in: 2.0...4.0)
            let sway = CGFloat.random(in: -40...40)
            let fall = SKAction.group([
                SKAction.moveBy(x: sway, y: -(size.height + 50), duration: duration),
                SKAction.rotate(byAngle: CGFloat.random(in: -3...3), duration: duration),
                SKAction.sequence([
                    SKAction.wait(forDuration: duration * 0.7),
                    SKAction.fadeOut(withDuration: duration * 0.3)
                ])
            ])
            confetti.run(SKAction.sequence([
                SKAction.wait(forDuration: Double.random(in: 0...1.0)),
                fall,
                SKAction.removeFromParent()
            ]))
        }
    }

    // MARK: - Result Display

    private func composeResultDisplay() {
        let centerX = size.width / 2

        // Trophy or defeat icon
        let iconLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        iconLabel.text = didPlayerWin ? "🏆" : "💔"
        iconLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(60)
        iconLabel.position = CGPoint(x: centerX, y: size.height * 0.75)
        iconLabel.zPosition = 10

        // Entrance animation
        iconLabel.setScale(0)
        iconLabel.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.2),
            SKAction.scale(to: 1.0, duration: 0.4)
        ]))
        addChild(iconLabel)

        // Result text
        let resultLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        resultLabel.text = didPlayerWin ? "VICTORY!" : "DEFEATED"
        resultLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(34)
        resultLabel.fontColor = .white
        resultLabel.position = CGPoint(x: centerX, y: size.height * 0.66)
        resultLabel.zPosition = 10

        resultLabel.alpha = 0
        resultLabel.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.4),
            SKAction.fadeAlpha(to: 1.0, duration: 0.3)
        ]))
        addChild(resultLabel)

        // Mode subtitle
        let modeLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        modeLabel.text = arenaMode.displayTitle + " Mode"
        modeLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(14)
        modeLabel.fontColor = SKColor.white.withAlphaComponent(0.7)
        modeLabel.position = CGPoint(x: centerX, y: size.height * 0.62)
        modeLabel.zPosition = 10
        addChild(modeLabel)
    }

    // MARK: - Statistics

    private func composeStatisticsPanel() {
        let centerX = size.width / 2
        let panelWidth = min(size.width * 0.8, 300)
        let statCount = arenaMode == .survival ? 5 : 4
        let panelHeight: CGFloat = CGFloat(30 + statCount * 28)

        let panelTex = PrismTextureForge.frostedPanel(
            size: CGSize(width: panelWidth, height: panelHeight),
            fillColor: UIColor.white.withAlphaComponent(0.2),
            cornerRadius: 18,
            shadowRadius: 6,
            shadowOpacity: 0.1
        )
        let panel = SKSpriteNode(texture: panelTex,
                                  size: CGSize(width: panelWidth + 12, height: panelHeight + 12))
        panel.position = CGPoint(x: centerX, y: size.height * 0.46)
        panel.zPosition = 10
        addChild(panel)

        var stats: [(String, String)] = [
            ("Score", "\(finalScore)"),
            ("Rounds", "\(roundsPlayed)"),
            ("Best Streak", "\(peakStreak)x"),
            ("Total Score", "\(EncounterArbiter.shared.voyagerProfile.accumulatedScore)")
        ]
        if arenaMode == .survival {
            stats.insert(("Rivals Defeated", "\(rivalsDefeated)"), at: 1)
        }

        let statSpacing: CGFloat = panelHeight / CGFloat(stats.count + 1)

        for (index, stat) in stats.enumerated() {
            let y = panelHeight / 2 - statSpacing * CGFloat(index + 1) + 5

            let keyLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
            keyLabel.text = stat.0
            keyLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(13)
            keyLabel.fontColor = SKColor.white.withAlphaComponent(0.7)
            keyLabel.horizontalAlignmentMode = .left
            keyLabel.position = CGPoint(x: -panelWidth / 2 + 20, y: y)
            keyLabel.zPosition = 1
            panel.addChild(keyLabel)

            let valueLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
            valueLabel.text = stat.1
            valueLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(14)
            valueLabel.fontColor = .white
            valueLabel.horizontalAlignmentMode = .right
            valueLabel.position = CGPoint(x: panelWidth / 2 - 20, y: y)
            valueLabel.zPosition = 1
            panel.addChild(valueLabel)
        }
    }

    // MARK: - Buttons

    private func composeNavigationButtons() {
        let centerX = size.width / 2
        let btnWidth = min(size.width * 0.65, 240)
        let safeBottom = ZephyrScreenAdaptor.safeAreaInsets.bottom + 30

        let playAgainBtn = RadiantButtonNode(
            inscription: "Play Again",
            dimensions: CGSize(width: btnWidth, height: 50),
            gradientStart: LuminaPalette.auroraStart,
            gradientEnd: LuminaPalette.auroraEnd,
            fontSize: 18,
            cornerRadius: 25
        )
        playAgainBtn.position = CGPoint(x: centerX, y: safeBottom + 90)
        playAgainBtn.zPosition = 20
        playAgainBtn.attachCallback { [weak self] in
            self?.relaunchBattle()
        }
        addChild(playAgainBtn)

        let homeBtn = RadiantButtonNode(
            inscription: "Main Menu",
            dimensions: CGSize(width: btnWidth, height: 50),
            gradientStart: UIColor.white.withAlphaComponent(0.25),
            gradientEnd: UIColor.white.withAlphaComponent(0.15),
            fontSize: 18,
            cornerRadius: 25
        )
        homeBtn.position = CGPoint(x: centerX, y: safeBottom + 25)
        homeBtn.zPosition = 20
        homeBtn.attachCallback { [weak self] in
            self?.retreatToFoyer()
        }
        addChild(homeBtn)
    }

    // MARK: - Check Unlocks

    private func checkUnlockables() {
        let profile = EncounterArbiter.shared.voyagerProfile
        var newUnlocks: [CrownEmblem] = []

        for hat in CrownEmblem.advancedTierHats {
            if profile.canUnlock(hat) {
                profile.attemptUnlock(hat)
                newUnlocks.append(hat)
            }
        }

        EncounterArbiter.shared.persistVoyagerProfile()

        // Show unlock notification
        if let firstUnlock = newUnlocks.first {
            run(SKAction.wait(forDuration: 1.5)) { [weak self] in
                self?.showUnlockDialog(hat: firstUnlock)
            }
        }
    }

    private func showUnlockDialog(hat: CrownEmblem) {
        let dialog = EtherealDialogNode(
            canvasSize: size,
            headline: "New Hat Unlocked!",
            narrative: "\(hat.displayTitle)\n\(hat.flavorText)"
        )
        dialog.appendAction(title: "Awesome!") { }
        addChild(dialog)
        dialog.presentWithAnimation()
    }

    // MARK: - Navigation

    private func relaunchBattle() {
        let arbiter = EncounterArbiter.shared
        let profile = arbiter.voyagerProfile
        arbiter.inaugurateSession(mode: arenaMode, difficulty: profile.preferredDifficulty)

        let battleScene = SkirmishArenaScene(size: self.size)
        battleScene.scaleMode = .aspectFill
        view?.presentScene(battleScene, transition: SKTransition.crossFade(withDuration: 0.4))
    }

    private func retreatToFoyer() {
        let menu = FoyerGatewayScene(size: self.size)
        menu.scaleMode = .aspectFill
        view?.presentScene(menu, transition: SKTransition.push(with: .right, duration: 0.4))
    }
}
