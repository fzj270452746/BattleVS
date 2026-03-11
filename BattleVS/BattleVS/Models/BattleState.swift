import Foundation

// MARK: - Game Difficulty
enum RivalIntellect: Int, Codable, CaseIterable {
    case novice   = 0
    case adept    = 1
    case mastermind = 2

    var displayTitle: String {
        switch self {
        case .novice:     return "Easy"
        case .adept:      return "Normal"
        case .mastermind: return "Hard"
        }
    }
}

// MARK: - Game Mode
enum ArenaMode: Int, Codable, CaseIterable {
    case classic   = 0
    case survival  = 1
    case challenge = 2

    var displayTitle: String {
        switch self {
        case .classic:   return "Classic"
        case .survival:  return "Survival"
        case .challenge: return "Challenge"
        }
    }

    var modeDescription: String {
        switch self {
        case .classic:   return "Defeat the AI opponent"
        case .survival:  return "Survive as long as possible"
        case .challenge: return "Special rules apply"
        }
    }
}

// MARK: - Battle Round State
struct SkirmishSnapshot {
    let roundIndex: Int
    let playerChoice: CrownEmblem
    let rivalChoice: CrownEmblem
    let verdict: ClashVerdict
    let abilityOutcome: AbilityOutcome
    let pointsEarned: Int
}

// MARK: - Full Battle State
class WarfareSession {
    var arenaMode: ArenaMode = .classic
    var rivalIntellect: RivalIntellect = .novice

    var playerVitality: Int = NexusConstants.maximumVitality
    var rivalVitality: Int = NexusConstants.maximumVitality

    var currentRound: Int = 0
    var sessionScore: Int = 0
    var consecutiveTriumphs: Int = 0
    var peakStreak: Int = 0
    var rivalsDefeated: Int = 0

    var roundHistory: [SkirmishSnapshot] = []
    var isSessionActive: Bool = true

    var availableHats: [CrownEmblem] = CrownEmblem.baseTierHats

    func resetSession() {
        playerVitality = NexusConstants.maximumVitality
        rivalVitality = NexusConstants.maximumVitality
        currentRound = 0
        sessionScore = 0
        consecutiveTriumphs = 0
        peakStreak = 0
        rivalsDefeated = 0
        roundHistory = []
        isSessionActive = true
    }
}
