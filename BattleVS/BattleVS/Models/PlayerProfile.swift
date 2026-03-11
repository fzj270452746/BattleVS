import Foundation

// MARK: - Player Profile (persisted)
class VoyagerProfile {
    var accumulatedScore: Int = 0
    var zenithScore: Int = 0
    var unlockedEmblems: [CrownEmblem] = CrownEmblem.baseTierHats
    var preferredDifficulty: RivalIntellect = .novice
    var preferredMode: ArenaMode = .classic

    func hasUnlocked(_ emblem: CrownEmblem) -> Bool {
        return unlockedEmblems.contains(emblem)
    }

    func canUnlock(_ emblem: CrownEmblem) -> Bool {
        return !hasUnlocked(emblem) && accumulatedScore >= emblem.unlockCost
    }

    @discardableResult
    func attemptUnlock(_ emblem: CrownEmblem) -> Bool {
        guard canUnlock(emblem) else { return false }
        unlockedEmblems.append(emblem)
        return true
    }

    func allAvailableEmblems() -> [CrownEmblem] {
        return unlockedEmblems.sorted { $0.unlockCost < $1.unlockCost }
    }
}
