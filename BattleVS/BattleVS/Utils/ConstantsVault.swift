import Foundation

// MARK: - Game Constants
struct NexusConstants {

    // MARK: - Health
    static let maximumVitality: Int = 3

    // MARK: - Scoring
    static let triumphReward: Int = 10
    static let stalemateReward: Int = 3
    static let defeatReward: Int = 0

    // MARK: - Streak Bonuses
    static let streakThresholdAlpha: Int = 3
    static let streakBonusAlpha: Int = 10
    static let streakThresholdBeta: Int = 5
    static let streakBonusBeta: Int = 20

    // MARK: - Hat Unlock Thresholds
    static let unlockCowboy: Int = 100
    static let unlockGraduate: Int = 200
    static let unlockEngineer: Int = 350
    static let unlockPirate: Int = 500

    // MARK: - Special Abilities
    static let cowboyBonusPoints: Int = 1
    static let engineerBlockChance: Double = 0.20
    static let pirateCounterChance: Double = 0.30
    static let graduateDrawBonus: Int = 2

    // MARK: - AI Difficulty
    static let normalAIStrategyWeight: Double = 0.35
    static let hardAIStrategyWeight: Double = 0.70

    // MARK: - Animation Durations
    static let clashAnimDuration: TimeInterval = 0.6
    static let resultDisplayDelay: TimeInterval = 0.8
    static let transitionFadeDuration: TimeInterval = 0.4

    // MARK: - Storage Keys
    static let keystoreTotalScore = "nexus_total_score"
    static let keystoreHighScore = "nexus_high_score"
    static let keystoreUnlockedHats = "nexus_unlocked_hats"
    static let keystoreDifficulty = "nexus_difficulty"
    static let keystoreGameMode = "nexus_game_mode"

    // MARK: - Node Names
    static let nodePlayerZone = "playerSelectionZone"
    static let nodeRivalZone = "rivalDisplayZone"
    static let nodeClashArena = "clashArenaCenter"
}
