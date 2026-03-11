import Foundation

// MARK: - Hat Identifier
enum CrownEmblem: String, CaseIterable, Codable {
    case straw    = "hat_straw"
    case crown    = "hat_crown"
    case wizard   = "hat_wizard"
    case cowboy   = "hat_cowboy"
    case graduate = "hat_graduate"
    case engineer = "hat_engineer"
    case pirate   = "hat_pirate"

    var displayTitle: String {
        switch self {
        case .straw:    return "Straw Hat"
        case .crown:    return "Crown"
        case .wizard:   return "Wizard Hat"
        case .cowboy:   return "Cowboy Hat"
        case .graduate: return "Graduate Cap"
        case .engineer: return "Engineer Helm"
        case .pirate:   return "Pirate Hat"
        }
    }

    var flavorText: String {
        switch self {
        case .straw:    return "Light and breezy"
        case .crown:    return "Majestic authority"
        case .wizard:   return "Arcane mystery"
        case .cowboy:   return "Extra strike power"
        case .graduate: return "Draw bonus points"
        case .engineer: return "Defensive shield"
        case .pirate:   return "Counter attack chance"
        }
    }

    var isBaseTier: Bool {
        switch self {
        case .straw, .crown, .wizard: return true
        default: return false
        }
    }

    var unlockCost: Int {
        switch self {
        case .straw, .crown, .wizard: return 0
        case .cowboy:   return NexusConstants.unlockCowboy
        case .graduate: return NexusConstants.unlockGraduate
        case .engineer: return NexusConstants.unlockEngineer
        case .pirate:   return NexusConstants.unlockPirate
        }
    }

    /// Base hats only
    static var baseTierHats: [CrownEmblem] {
        return [.straw, .crown, .wizard]
    }

    /// Advanced hats only
    static var advancedTierHats: [CrownEmblem] {
        return [.cowboy, .graduate, .engineer, .pirate]
    }
}

// MARK: - Battle Outcome
enum ClashVerdict {
    case triumph
    case defeat
    case stalemate
}

// MARK: - Dominance Relation
struct DominanceChart {

    /// Returns what the attacker hat beats
    static func resolveClash(attacker: CrownEmblem, defender: CrownEmblem) -> ClashVerdict {
        if attacker == defender { return .stalemate }

        // Map advanced hats to their base equivalent for clash resolution
        let attackBase = baseEquivalent(of: attacker)
        let defendBase = baseEquivalent(of: defender)

        if attackBase == defendBase { return .stalemate }

        // straw > wizard > crown > straw
        let victories: [CrownEmblem: CrownEmblem] = [
            .straw:  .wizard,
            .wizard: .crown,
            .crown:  .straw
        ]

        if victories[attackBase] == defendBase {
            return .triumph
        } else {
            return .defeat
        }
    }

    /// Map advanced hats to base triangle
    static func baseEquivalent(of hat: CrownEmblem) -> CrownEmblem {
        switch hat {
        case .straw, .cowboy:           return .straw    // cowboy is straw-family
        case .crown, .engineer:         return .crown    // engineer is crown-family
        case .wizard, .graduate, .pirate: return .wizard // graduate & pirate are wizard-family
        }
    }
}

// MARK: - Special Ability Result
struct AbilityOutcome {
    let didActivate: Bool
    let bonusPoints: Int
    let narrativeText: String?
}

// MARK: - Ability Resolver
struct TalentResolver {

    static func evaluateAbility(hat: CrownEmblem, verdict: ClashVerdict) -> AbilityOutcome {
        switch hat {
        case .cowboy:
            // Win: extra +1 point
            if verdict == .triumph {
                return AbilityOutcome(didActivate: true,
                                      bonusPoints: NexusConstants.cowboyBonusPoints,
                                      narrativeText: "Cowboy Bonus! +\(NexusConstants.cowboyBonusPoints)")
            }

        case .engineer:
            // Lose: 20% chance to block
            if verdict == .defeat {
                let roll = Double.random(in: 0...1)
                if roll < NexusConstants.engineerBlockChance {
                    return AbilityOutcome(didActivate: true,
                                          bonusPoints: 0,
                                          narrativeText: "Engineer Shield! Damage blocked!")
                }
            }

        case .pirate:
            // Lose: 30% chance to counter
            if verdict == .defeat {
                let roll = Double.random(in: 0...1)
                if roll < NexusConstants.pirateCounterChance {
                    return AbilityOutcome(didActivate: true,
                                          bonusPoints: 0,
                                          narrativeText: "Pirate Counter! Reversed!")
                }
            }

        case .graduate:
            // Draw: extra points
            if verdict == .stalemate {
                return AbilityOutcome(didActivate: true,
                                      bonusPoints: NexusConstants.graduateDrawBonus,
                                      narrativeText: "Scholar Insight! +\(NexusConstants.graduateDrawBonus)")
            }

        default:
            break
        }

        return AbilityOutcome(didActivate: false, bonusPoints: 0, narrativeText: nil)
    }
}
