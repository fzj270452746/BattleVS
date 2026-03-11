import Foundation

// MARK: - AI Opponent Logic
class SentinelTactician {

    /// AI selects a hat based on difficulty and history
    func selectEmblem(
        from candidatePool: [CrownEmblem],
        intellect: RivalIntellect,
        history: [SkirmishSnapshot]
    ) -> CrownEmblem {
        guard !candidatePool.isEmpty else { return .straw }

        switch intellect {
        case .novice:
            return randomSelection(from: candidatePool)
        case .adept:
            return weightedSelection(from: candidatePool, history: history,
                                     strategyWeight: NexusConstants.normalAIStrategyWeight)
        case .mastermind:
            return weightedSelection(from: candidatePool, history: history,
                                     strategyWeight: NexusConstants.hardAIStrategyWeight)
        }
    }

    // MARK: - Strategy Implementations

    private func randomSelection(from pool: [CrownEmblem]) -> CrownEmblem {
        return pool.randomElement() ?? .straw
    }

    private func weightedSelection(
        from pool: [CrownEmblem],
        history: [SkirmishSnapshot],
        strategyWeight: Double
    ) -> CrownEmblem {
        // Use strategy with given probability, otherwise random
        let roll = Double.random(in: 0...1)
        guard roll < strategyWeight, !history.isEmpty else {
            return randomSelection(from: pool)
        }

        return counterMostFrequent(from: pool, history: history)
    }

    /// Analyze player's most frequent choice and pick the counter
    private func counterMostFrequent(
        from pool: [CrownEmblem],
        history: [SkirmishSnapshot]
    ) -> CrownEmblem {
        // Count player choices in recent rounds (last 5)
        let recentChoices = history.suffix(5).map { $0.playerChoice }

        var frequencyMap: [CrownEmblem: Int] = [:]
        for choice in recentChoices {
            frequencyMap[choice, default: 0] += 1
        }

        // Find most frequent
        guard let mostFrequent = frequencyMap.max(by: { $0.value < $1.value })?.key else {
            return randomSelection(from: pool)
        }

        // Find counter for the most frequent base type
        let counterBase = findCounterBase(for: mostFrequent)

        // Pick from pool matching the counter base
        let candidates = pool.filter { DominanceChart.baseEquivalent(of: $0) == counterBase }
        return candidates.randomElement() ?? randomSelection(from: pool)
    }

    /// Find which base hat counters the given hat
    private func findCounterBase(for emblem: CrownEmblem) -> CrownEmblem {
        let base = DominanceChart.baseEquivalent(of: emblem)
        // straw > wizard, wizard > crown, crown > straw
        // So counter for straw is crown, counter for wizard is straw, counter for crown is wizard
        switch base {
        case .straw:  return .crown
        case .wizard: return .straw
        case .crown:  return .wizard
        default:      return .straw
        }
    }
}
