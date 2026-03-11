import SpriteKit

// MARK: - Battle Arena Scene
class SkirmishArenaScene: SKScene {

    private let arbiter = EncounterArbiter.shared

    // UI Elements
    private var playerVitalityGauge: VitalityGaugeNode!
    private var rivalVitalityGauge: VitalityGaugeNode!
    private var scoreLabel: SKLabelNode!
    private var roundLabel: SKLabelNode!
    private var streakLabel: SKLabelNode!
    private var modeLabel: SKLabelNode!

    // Rival display area
    private var rivalHatSprite: SKSpriteNode!
    private var rivalConcealNode: SKSpriteNode!
    private var versusLabel: SKLabelNode!

    // Player selection
    private var emblemCards: [EmblemCardNode] = []
    private var selectedEmblem: CrownEmblem?
    private var confirmButton: RadiantButtonNode!

    // State
    private var isProcessingRound: Bool = false
    private var battleStatusLabel: SKLabelNode!

    // Clash animation area
    private var playerClashSprite: SKSpriteNode!
    private var rivalClashSprite: SKSpriteNode!

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        composeBackdrop()
        composeTopBar()
        composeRivalZone()
        composeClashArena()
        composePlayerZone()
        composeActionBar()
    }

    // MARK: - Layout

    private func composeBackdrop() {
        let backdrop = PrismTextureForge.arenaBackdrop(size: size)
        backdrop.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(backdrop)
    }

    private func composeTopBar() {
        let safeTop = size.height - ZephyrScreenAdaptor.safeAreaInsets.top - 10
        let barHeight: CGFloat = 90
        let panelTexture = PrismTextureForge.frostedPanel(
            size: CGSize(width: size.width - 20, height: barHeight),
            fillColor: UIColor.white.withAlphaComponent(0.12),
            cornerRadius: 16,
            shadowRadius: 5,
            shadowOpacity: 0.1
        )
        let topPanel = SKSpriteNode(texture: panelTexture,
                                     size: CGSize(width: size.width - 10, height: barHeight + 10))
        topPanel.position = CGPoint(x: size.width / 2, y: safeTop - barHeight / 2)
        topPanel.zPosition = 50
        addChild(topPanel)

        // Mode label
        modeLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        modeLabel.text = arbiter.activeSession.arenaMode.displayTitle
        modeLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(12)
        modeLabel.fontColor = SKColor.white.withAlphaComponent(0.7)
        modeLabel.position = CGPoint(x: 0, y: barHeight / 2 - 18)
        modeLabel.zPosition = 1
        topPanel.addChild(modeLabel)

        // Player health (left)
        playerVitalityGauge = VitalityGaugeNode(
            maxPoints: NexusConstants.maximumVitality,
            barWidth: 100,
            barHeight: 20,
            ownerName: "You"
        )
        playerVitalityGauge.position = CGPoint(x: -size.width * 0.22, y: -5)
        playerVitalityGauge.zPosition = 1
        topPanel.addChild(playerVitalityGauge)

        // Rival health (right)
        rivalVitalityGauge = VitalityGaugeNode(
            maxPoints: NexusConstants.maximumVitality,
            barWidth: 100,
            barHeight: 20,
            ownerName: "Rival"
        )
        rivalVitalityGauge.position = CGPoint(x: size.width * 0.22, y: -5)
        rivalVitalityGauge.zPosition = 1
        topPanel.addChild(rivalVitalityGauge)

        // Score and round
        scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scoreLabel.text = "Score: 0"
        scoreLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(14)
        scoreLabel.fontColor = SKColor(cgColor: LuminaPalette.triumphGold.cgColor)
        scoreLabel.position = CGPoint(x: size.width / 2, y: safeTop - barHeight - 20)
        scoreLabel.zPosition = 50
        addChild(scoreLabel)

        streakLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        streakLabel.text = ""
        streakLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(12)
        streakLabel.fontColor = SKColor(cgColor: LuminaPalette.petalStart.cgColor)
        streakLabel.position = CGPoint(x: size.width / 2, y: scoreLabel.position.y - 20)
        streakLabel.zPosition = 50
        addChild(streakLabel)
    }

    private func composeRivalZone() {
        let rivalY = size.height * 0.56

        // Rival hat display
        rivalConcealNode = SKSpriteNode(color: .clear, size: CGSize(width: 100, height: 100))
        rivalConcealNode.position = CGPoint(x: size.width / 2, y: rivalY)
        rivalConcealNode.zPosition = 30
        addChild(rivalConcealNode)

        // Question mark (hidden choice)
        let questionLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        questionLabel.text = "?"
        questionLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(50)
        questionLabel.fontColor = .white
        questionLabel.verticalAlignmentMode = .center
        questionLabel.horizontalAlignmentMode = .center
        questionLabel.name = "questionMark"
        rivalConcealNode.addChild(questionLabel)

        // Gentle rotation animation
        let wobble = SKAction.sequence([
            SKAction.rotate(byAngle: 0.05, duration: 0.8),
            SKAction.rotate(byAngle: -0.1, duration: 1.6),
            SKAction.rotate(byAngle: 0.05, duration: 0.8)
        ])
        rivalConcealNode.run(SKAction.repeatForever(wobble))

        // Rival label
        let rivalLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        rivalLabel.text = "Rival's Choice"
        rivalLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(13)
        rivalLabel.fontColor = SKColor.white.withAlphaComponent(0.6)
        rivalLabel.position = CGPoint(x: size.width / 2, y: rivalY - 65)
        rivalLabel.zPosition = 30
        addChild(rivalLabel)
    }

    private func composeClashArena() {
        // Battle status text
        battleStatusLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        battleStatusLabel.text = "Select your hat!"
        battleStatusLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(18)
        battleStatusLabel.fontColor = .white
        battleStatusLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.44)
        battleStatusLabel.zPosition = 40
        addChild(battleStatusLabel)

        // Player clash sprite (used during animation)
        playerClashSprite = SKSpriteNode()
        playerClashSprite.position = CGPoint(x: size.width * 0.3, y: size.height * 0.50)
        playerClashSprite.zPosition = 60
        playerClashSprite.alpha = 0
        addChild(playerClashSprite)

        // Rival clash sprite
        rivalClashSprite = SKSpriteNode()
        rivalClashSprite.position = CGPoint(x: size.width * 0.7, y: size.height * 0.50)
        rivalClashSprite.zPosition = 60
        rivalClashSprite.alpha = 0
        addChild(rivalClashSprite)
    }

    private func composePlayerZone() {
        let session = arbiter.activeSession
        let hats = session.availableHats
        let cardSize: CGFloat = ZephyrScreenAdaptor.proportionalWidth(72)

        let maxPerRow = 4
        let spacing: CGFloat = 10
        let rows = (hats.count + maxPerRow - 1) / maxPerRow

        let totalCardWidth = cardSize + spacing
        let baseY = size.height * 0.22

        for (index, hat) in hats.enumerated() {
            let row = index / maxPerRow
            let col = index % maxPerRow
            let colsInRow = min(maxPerRow, hats.count - row * maxPerRow)

            let rowWidth = CGFloat(colsInRow) * totalCardWidth - spacing
            let startX = (size.width - rowWidth) / 2 + cardSize / 2

            let card = EmblemCardNode(emblem: hat, dimension: cardSize, locked: false)
            card.position = CGPoint(
                x: startX + CGFloat(col) * totalCardWidth,
                y: baseY - CGFloat(row) * (cardSize + 30)
            )
            card.zPosition = 30
            card.selectionCallback = { [weak self] emblem in
                self?.handleEmblemSelection(emblem)
            }

            addChild(card)
            emblemCards.append(card)
        }

        // Player label
        let playerLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        playerLabel.text = "Your Arsenal"
        playerLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(13)
        playerLabel.fontColor = SKColor.white.withAlphaComponent(0.6)
        playerLabel.position = CGPoint(x: size.width / 2, y: baseY + cardSize / 2 + 20)
        playerLabel.zPosition = 30
        addChild(playerLabel)
    }

    private func composeActionBar() {
        let safeBottom = ZephyrScreenAdaptor.safeAreaInsets.bottom + 20
        let centerX = size.width / 2
        let btnWidth = min(size.width * 0.65, 250)

        confirmButton = RadiantButtonNode(
            inscription: "ENGAGE!",
            dimensions: CGSize(width: btnWidth, height: 50),
            gradientStart: LuminaPalette.petalStart,
            gradientEnd: LuminaPalette.petalEnd,
            fontSize: 19,
            cornerRadius: 25
        )
        confirmButton.position = CGPoint(x: centerX, y: safeBottom + 25)
        confirmButton.zPosition = 40
        confirmButton.isInteractive = false
        confirmButton.attachCallback { [weak self] in
            self?.commenceClash()
        }
        addChild(confirmButton)

        // Back button
        let backBtn = RadiantButtonNode(
            inscription: "← Back",
            dimensions: CGSize(width: 70, height: 34),
            gradientStart: UIColor.white.withAlphaComponent(0.2),
            gradientEnd: UIColor.white.withAlphaComponent(0.1),
            fontSize: 13,
            cornerRadius: 17
        )
        backBtn.position = CGPoint(x: 50, y: safeBottom + 25 + 50)
        backBtn.zPosition = 40
        backBtn.attachCallback { [weak self] in
            self?.retreatToFoyer()
        }
        addChild(backBtn)
    }

    // MARK: - Selection Logic

    private func handleEmblemSelection(_ emblem: CrownEmblem) {
        guard !isProcessingRound else { return }

        selectedEmblem = emblem
        confirmButton.isInteractive = true

        // Update card visuals
        for card in emblemCards {
            card.markSelected(card.emblem == emblem)
        }

        battleStatusLabel.text = "\(emblem.displayTitle) selected!"
    }

    // MARK: - Battle Execution

    private func commenceClash() {
        guard let chosen = selectedEmblem, !isProcessingRound else { return }
        isProcessingRound = true
        confirmButton.isInteractive = false

        battleStatusLabel.text = "Clash!"

        // Execute round
        let snapshot = arbiter.executeRound(playerEmblem: chosen)

        // Run clash animation
        animateClashSequence(snapshot: snapshot)
    }

    private func animateClashSequence(snapshot: SkirmishSnapshot) {
        let hatSize: CGFloat = ZephyrScreenAdaptor.proportionalWidth(65)
        let centerX = size.width / 2
        let clashY = size.height * 0.50

        // Set up player hat
        playerClashSprite.texture = SKTexture(imageNamed: snapshot.playerChoice.rawValue)
        playerClashSprite.size = CGSize(width: hatSize, height: hatSize)
        playerClashSprite.position = CGPoint(x: -50, y: clashY)
        playerClashSprite.alpha = 1.0

        // Set up rival hat
        rivalClashSprite.texture = SKTexture(imageNamed: snapshot.rivalChoice.rawValue)
        rivalClashSprite.size = CGSize(width: hatSize, height: hatSize)
        rivalClashSprite.position = CGPoint(x: size.width + 50, y: clashY)
        rivalClashSprite.alpha = 1.0

        // Hide other elements
        rivalConcealNode.run(SKAction.fadeAlpha(to: 0, duration: 0.2))
        emblemCards.forEach { $0.run(SKAction.fadeAlpha(to: 0.3, duration: 0.2)) }

        // Slide in from sides
        let slideInPlayer = SKAction.moveTo(x: centerX - 55, duration: 0.35)
        slideInPlayer.timingMode = .easeOut
        let slideInRival = SKAction.moveTo(x: centerX + 55, duration: 0.35)
        slideInRival.timingMode = .easeOut

        // VS label
        versusLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        versusLabel.text = "VS"
        versusLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(28)
        versusLabel.fontColor = SKColor(cgColor: LuminaPalette.triumphGold.cgColor)
        versusLabel.position = CGPoint(x: centerX, y: clashY)
        versusLabel.verticalAlignmentMode = .center
        versusLabel.zPosition = 70
        versusLabel.alpha = 0
        addChild(versusLabel)

        playerClashSprite.run(slideInPlayer)
        rivalClashSprite.run(slideInRival)

        // After slide in, show VS then clash
        run(SKAction.sequence([
            SKAction.wait(forDuration: 0.4),
            SKAction.run { [weak self] in
                self?.versusLabel?.run(SKAction.fadeAlpha(to: 1.0, duration: 0.15))
            },
            SKAction.wait(forDuration: 0.5),
            SKAction.run { [weak self] in
                self?.animateImpact(snapshot: snapshot)
            }
        ]))
    }

    private func animateImpact(snapshot: SkirmishSnapshot) {
        let centerX = size.width / 2
        let clashY = size.height * 0.50

        // Clash impact - both move to center and bounce back
        let impactPlayer = SKAction.sequence([
            SKAction.moveTo(x: centerX - 20, duration: 0.1),
            SKAction.moveTo(x: centerX - 55, duration: 0.15)
        ])
        let impactRival = SKAction.sequence([
            SKAction.moveTo(x: centerX + 20, duration: 0.1),
            SKAction.moveTo(x: centerX + 55, duration: 0.15)
        ])

        playerClashSprite.run(impactPlayer)
        rivalClashSprite.run(impactRival)

        // Screen shake
        let shake = SKAction.sequence([
            SKAction.moveBy(x: 3, y: 0, duration: 0.03),
            SKAction.moveBy(x: -6, y: 0, duration: 0.03),
            SKAction.moveBy(x: 6, y: 0, duration: 0.03),
            SKAction.moveBy(x: -3, y: 0, duration: 0.03)
        ])

        // Impact flash
        let flash = SKSpriteNode(color: .white, size: self.size)
        flash.position = CGPoint(x: size.width / 2, y: size.height / 2)
        flash.zPosition = 100
        flash.alpha = 0
        addChild(flash)
        flash.run(SKAction.sequence([
            SKAction.fadeAlpha(to: 0.3, duration: 0.05),
            SKAction.fadeAlpha(to: 0, duration: 0.15),
            SKAction.removeFromParent()
        ]))

        // Show result after impact
        run(SKAction.sequence([
            shake,
            SKAction.wait(forDuration: 0.3),
            SKAction.run { [weak self] in
                self?.displayClashResult(snapshot: snapshot)
            }
        ]))
    }

    private func displayClashResult(snapshot: SkirmishSnapshot) {
        // Update VS label with result
        versusLabel?.removeFromParent()

        // Result text
        let resultText: String
        let resultColor: UIColor
        switch snapshot.verdict {
        case .triumph:
            resultText = "YOU WIN!"
            resultColor = LuminaPalette.mintStart
        case .defeat:
            resultText = "YOU LOSE"
            resultColor = LuminaPalette.dangerCrimson
        case .stalemate:
            resultText = "DRAW"
            resultColor = LuminaPalette.cautionAmber
        }

        battleStatusLabel.text = resultText
        battleStatusLabel.fontColor = SKColor(cgColor: resultColor.cgColor)

        // Animate winner hat (glow) / loser hat (fall)
        switch snapshot.verdict {
        case .triumph:
            let glow = SKAction.sequence([
                SKAction.scale(to: 1.2, duration: 0.15),
                SKAction.scale(to: 1.0, duration: 0.15)
            ])
            playerClashSprite.run(glow)
            rivalClashSprite.run(SKAction.sequence([
                SKAction.rotate(byAngle: 0.5, duration: 0.3),
                SKAction.fadeAlpha(to: 0.4, duration: 0.2)
            ]))

        case .defeat:
            let glow = SKAction.sequence([
                SKAction.scale(to: 1.2, duration: 0.15),
                SKAction.scale(to: 1.0, duration: 0.15)
            ])
            rivalClashSprite.run(glow)
            playerClashSprite.run(SKAction.sequence([
                SKAction.rotate(byAngle: -0.5, duration: 0.3),
                SKAction.fadeAlpha(to: 0.4, duration: 0.2)
            ]))

        case .stalemate:
            let bounce = SKAction.sequence([
                SKAction.moveBy(x: -10, y: 0, duration: 0.1),
                SKAction.moveBy(x: 10, y: 0, duration: 0.1)
            ])
            playerClashSprite.run(bounce)
            rivalClashSprite.run(bounce.reversed())
        }

        // Show ability text if applicable
        if let abilityText = snapshot.abilityOutcome.narrativeText {
            let abilityLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
            abilityLabel.text = abilityText
            abilityLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(14)
            abilityLabel.fontColor = SKColor(cgColor: LuminaPalette.triumphGold.cgColor)
            abilityLabel.position = CGPoint(x: size.width / 2, y: battleStatusLabel.position.y - 25)
            abilityLabel.zPosition = 80
            abilityLabel.alpha = 0
            addChild(abilityLabel)

            abilityLabel.run(SKAction.sequence([
                SKAction.fadeAlpha(to: 1.0, duration: 0.2),
                SKAction.wait(forDuration: 1.5),
                SKAction.fadeAlpha(to: 0, duration: 0.3),
                SKAction.removeFromParent()
            ]))
        }

        // Points display
        if snapshot.pointsEarned > 0 {
            let pointsLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
            pointsLabel.text = "+\(snapshot.pointsEarned)"
            pointsLabel.fontSize = ZephyrScreenAdaptor.adaptiveFont(22)
            pointsLabel.fontColor = SKColor(cgColor: LuminaPalette.triumphGold.cgColor)
            pointsLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.58)
            pointsLabel.zPosition = 80
            pointsLabel.alpha = 0
            addChild(pointsLabel)

            pointsLabel.run(SKAction.sequence([
                SKAction.group([
                    SKAction.fadeAlpha(to: 1.0, duration: 0.2),
                    SKAction.moveBy(x: 0, y: 30, duration: 0.8)
                ]),
                SKAction.fadeAlpha(to: 0, duration: 0.3),
                SKAction.removeFromParent()
            ]))
        }

        // Update HP gauges
        playerVitalityGauge.refreshVitality(to: arbiter.activeSession.playerVitality)
        rivalVitalityGauge.refreshVitality(to: arbiter.activeSession.rivalVitality)

        // Update score display
        scoreLabel.text = "Score: \(arbiter.activeSession.sessionScore)"

        // Streak display
        let streak = arbiter.activeSession.consecutiveTriumphs
        if streak >= 2 {
            streakLabel.text = "🔥 \(streak)x Streak!"
        } else {
            streakLabel.text = ""
        }

        // Transition to next round or end
        run(SKAction.sequence([
            SKAction.wait(forDuration: 1.5),
            SKAction.run { [weak self] in
                self?.transitionAfterClash()
            }
        ]))
    }

    private func transitionAfterClash() {
        // Clean up clash sprites
        playerClashSprite.run(SKAction.fadeAlpha(to: 0, duration: 0.2))
        rivalClashSprite.run(SKAction.fadeAlpha(to: 0, duration: 0.2))
        playerClashSprite.zRotation = 0
        rivalClashSprite.zRotation = 0

        if !arbiter.activeSession.isSessionActive {
            // Session ended
            arbiter.concludeSession()

            let epilogueScene = EpilogueCurtainScene(size: self.size)
            epilogueScene.scaleMode = .aspectFill
            let session = arbiter.activeSession
            let didWin: Bool
            if session.arenaMode == .survival {
                didWin = session.rivalsDefeated > 0
            } else {
                didWin = session.rivalVitality <= 0
            }
            epilogueScene.configureEpilogue(
                didPlayerWin: didWin,
                finalScore: session.sessionScore,
                peakStreak: session.peakStreak,
                roundsPlayed: session.currentRound,
                mode: session.arenaMode,
                rivalsDefeated: session.rivalsDefeated
            )

            let transition = SKTransition.crossFade(withDuration: 0.5)
            view?.presentScene(epilogueScene, transition: transition)
        } else {
            // Next round
            resetForNextRound()
        }
    }

    private func resetForNextRound() {
        selectedEmblem = nil
        isProcessingRound = false

        battleStatusLabel.text = "Select your hat!"
        battleStatusLabel.fontColor = .white

        rivalConcealNode.run(SKAction.fadeAlpha(to: 1.0, duration: 0.2))
        emblemCards.forEach { card in
            card.markSelected(false)
            card.run(SKAction.fadeAlpha(to: 1.0, duration: 0.2))
        }
    }

    // MARK: - Navigation

    private func retreatToFoyer() {
        guard !isProcessingRound else { return }

        let dialog = EtherealDialogNode(
            canvasSize: size,
            headline: "Leave Battle?",
            narrative: "Your current progress will be lost."
        )
        dialog.appendAction(title: "Stay", gradientStart: LuminaPalette.mintStart,
                            gradientEnd: LuminaPalette.mintEnd) { }
        dialog.appendAction(title: "Leave", gradientStart: LuminaPalette.petalStart,
                            gradientEnd: LuminaPalette.petalEnd) { [weak self] in
            guard let self = self else { return }
            let menu = FoyerGatewayScene(size: self.size)
            menu.scaleMode = .aspectFill
            self.view?.presentScene(menu, transition: SKTransition.push(with: .right, duration: 0.4))
        }

        addChild(dialog)
        dialog.presentWithAnimation()
    }
}
