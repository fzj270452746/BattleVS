import Foundation

// MARK: - Game Engine / Battle Logic
class EncounterArbiter {

    static let shared = EncounterArbiter()

    private(set) var activeSession: WarfareSession = WarfareSession()
    private(set) var voyagerProfile: VoyagerProfile = VoyagerProfile()

    private let sentinelAI = SentinelTactician()
    private let vaultKeeper = ProvisionVault.shared

    private init() {
        restoreVoyagerProfile()
    }

    // MARK: - Session Lifecycle

    func inaugurateSession(mode: ArenaMode, difficulty: RivalIntellect) {
        activeSession = WarfareSession()
        activeSession.arenaMode = mode
        activeSession.rivalIntellect = difficulty
        activeSession.availableHats = voyagerProfile.allAvailableEmblems()

        if mode == .challenge {
            // Challenge mode: only base hats for player, AI gets all
            activeSession.availableHats = CrownEmblem.baseTierHats
        }
    }

    func executeRound(playerEmblem: CrownEmblem) -> SkirmishSnapshot {
        activeSession.currentRound += 1

        // AI selects hat
        let rivalPool: [CrownEmblem]
        switch activeSession.arenaMode {
        case .challenge:
            rivalPool = CrownEmblem.allCases
        default:
            rivalPool = activeSession.availableHats
        }

        let rivalEmblem = sentinelAI.selectEmblem(
            from: rivalPool,
            intellect: activeSession.rivalIntellect,
            history: activeSession.roundHistory
        )

        // Determine base clash
        var verdict = DominanceChart.resolveClash(attacker: playerEmblem, defender: rivalEmblem)

        // Evaluate special abilities
        let abilityResult = TalentResolver.evaluateAbility(hat: playerEmblem, verdict: verdict)

        // Apply engineer/pirate abilities that modify verdict
        if abilityResult.didActivate {
            if playerEmblem == .engineer && verdict == .defeat {
                verdict = .stalemate // blocked
            } else if playerEmblem == .pirate && verdict == .defeat {
                verdict = .triumph // countered
            }
        }

        // Calculate points
        var pointsEarned = calculateReward(verdict: verdict)
        pointsEarned += abilityResult.bonusPoints

        // Apply health changes
        applyVitalityChange(verdict: verdict)

        // Update streak
        refreshStreak(verdict: verdict)
        pointsEarned += calculateStreakBonus()

        // Update session score
        activeSession.sessionScore += pointsEarned

        // Create snapshot
        let snapshot = SkirmishSnapshot(
            roundIndex: activeSession.currentRound,
            playerChoice: playerEmblem,
            rivalChoice: rivalEmblem,
            verdict: verdict,
            abilityOutcome: abilityResult,
            pointsEarned: pointsEarned
        )

        activeSession.roundHistory.append(snapshot)

        // Check if session ended
        checkSessionTermination()

        return snapshot
    }

    func concludeSession() {
        activeSession.isSessionActive = false
        // Update accumulated score
        voyagerProfile.accumulatedScore += activeSession.sessionScore
        if activeSession.sessionScore > voyagerProfile.zenithScore {
            voyagerProfile.zenithScore = activeSession.sessionScore
        }
        persistVoyagerProfile()
    }

    // MARK: - Score Calculation

    private func calculateReward(verdict: ClashVerdict) -> Int {
        switch verdict {
        case .triumph:   return NexusConstants.triumphReward
        case .stalemate: return NexusConstants.stalemateReward
        case .defeat:    return NexusConstants.defeatReward
        }
    }

    private func refreshStreak(verdict: ClashVerdict) {
        if verdict == .triumph {
            activeSession.consecutiveTriumphs += 1
            if activeSession.consecutiveTriumphs > activeSession.peakStreak {
                activeSession.peakStreak = activeSession.consecutiveTriumphs
            }
        } else {
            activeSession.consecutiveTriumphs = 0
        }
    }

    private func calculateStreakBonus() -> Int {
        let streak = activeSession.consecutiveTriumphs
        if streak == NexusConstants.streakThresholdBeta {
            return NexusConstants.streakBonusBeta
        } else if streak == NexusConstants.streakThresholdAlpha {
            return NexusConstants.streakBonusAlpha
        }
        return 0
    }

    private func applyVitalityChange(verdict: ClashVerdict) {
        let maxHP = NexusConstants.maximumVitality

        switch verdict {
        case .triumph:
            activeSession.rivalVitality = max(0, activeSession.rivalVitality - 1)
            if activeSession.arenaMode == .survival {
                activeSession.playerVitality = min(maxHP, activeSession.playerVitality + 1)
            }
        case .defeat:
            activeSession.playerVitality = max(0, activeSession.playerVitality - 1)
        case .stalemate:
            break
        }
    }

    private func checkSessionTermination() {
        switch activeSession.arenaMode {
        case .classic, .challenge:
            if activeSession.playerVitality <= 0 || activeSession.rivalVitality <= 0 {
                activeSession.isSessionActive = false
            }
        case .survival:
            if activeSession.playerVitality <= 0 {
                activeSession.isSessionActive = false
            } else if activeSession.rivalVitality <= 0 {
                // Rival defeated — spawn a new one
                activeSession.rivalsDefeated += 1
                activeSession.rivalVitality = NexusConstants.maximumVitality
            }
        }
    }

    // MARK: - Persistence

    func persistVoyagerProfile() {
        vaultKeeper.storeInteger(voyagerProfile.accumulatedScore, forKey: NexusConstants.keystoreTotalScore)
        vaultKeeper.storeInteger(voyagerProfile.zenithScore, forKey: NexusConstants.keystoreHighScore)

        let emblemKeys = voyagerProfile.unlockedEmblems.map { $0.rawValue }
        vaultKeeper.storeStringArray(emblemKeys, forKey: NexusConstants.keystoreUnlockedHats)
    }

    private func restoreVoyagerProfile() {
        voyagerProfile.accumulatedScore = vaultKeeper.retrieveInteger(forKey: NexusConstants.keystoreTotalScore)
        voyagerProfile.zenithScore = vaultKeeper.retrieveInteger(forKey: NexusConstants.keystoreHighScore)

        if let emblemKeys = vaultKeeper.retrieveStringArray(forKey: NexusConstants.keystoreUnlockedHats) {
            let restored = emblemKeys.compactMap { CrownEmblem(rawValue: $0) }
            if !restored.isEmpty {
                voyagerProfile.unlockedEmblems = restored
            }
        }
    }
}
