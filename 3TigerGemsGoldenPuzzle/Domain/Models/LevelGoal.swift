//
//  LevelGoal.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum LevelGoal: Codable, Hashable {
    case score(Int)
    case collect(gem: GemKind, count: Int)
    case breakChains(Int)

    var title: String {
        switch self {
        case .score(let value):
            return "Reach \(value) points"
        case .collect(let gem, let count):
            return "Collect \(count) \(gem.displayName)s"
        case .breakChains(let count):
            return "Break \(count) golden chains"
        }
    }

    var shortLabel: String {
        switch self {
        case .score(let value):
            return "Score \(value)"
        case .collect(let gem, let count):
            return "\(count)× \(gem.displayName)"
        case .breakChains(let count):
            return "Chains \(count)"
        }
    }
}

struct LevelProgress: Hashable {
    var score: Int = 0
    var collected: [GemKind: Int] = [:]
    var chainsBroken: Int = 0

    mutating func addCollected(_ gem: GemKind, amount: Int = 1) {
        collected[gem, default: 0] += amount
    }

    func meets(_ goal: LevelGoal) -> Bool {
        switch goal {
        case .score(let target):
            return score >= target
        case .collect(let gem, let count):
            return (collected[gem] ?? 0) >= count
        case .breakChains(let count):
            return chainsBroken >= count
        }
    }

    func currentValue(for goal: LevelGoal) -> Int {
        switch goal {
        case .score:
            return score
        case .collect(let gem, _):
            return collected[gem] ?? 0
        case .breakChains:
            return chainsBroken
        }
    }

    func targetValue(for goal: LevelGoal) -> Int {
        switch goal {
        case .score(let value), .breakChains(let value):
            return value
        case .collect(_, let count):
            return count
        }
    }
}
