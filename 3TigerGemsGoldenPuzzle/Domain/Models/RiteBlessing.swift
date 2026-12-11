//
//  RiteBlessing.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

/// Chamber Seal blessings — carried into the next cave rite (signature mechanic).
enum RiteBlessing: String, CaseIterable, Codable, Identifiable, Hashable {
    case tigerFavor
    case chainSoftener
    case relicMagnet
    case emberWard
    case boneSense

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tigerFavor: return "Tiger Favor"
        case .chainSoftener: return "Chain Softener"
        case .relicMagnet: return "Relic Magnet"
        case .emberWard: return "Ember Ward"
        case .boneSense: return "Bone Sense"
        }
    }

    var detail: String {
        switch self {
        case .tigerFavor: return "Start the next chamber with a Fireball already forged."
        case .chainSoftener: return "Two fewer golden chains spawn on the next board."
        case .relicMagnet: return "Collect-goal gems count double for the first five clears."
        case .emberWard: return "Gain three extra moves in the next chamber."
        case .boneSense: return "Blue Bones appear more often next chamber."
        }
    }

    var symbolName: String {
        switch self {
        case .tigerFavor: return "flame.fill"
        case .chainSoftener: return "link"
        case .relicMagnet: return "sparkles"
        case .emberWard: return "shield.fill"
        case .boneSense: return "eye.fill"
        }
    }
}

struct ChamberSealRecord: Codable, Hashable {
    var chamberId: Int
    var blessings: [RiteBlessing]
    var residueNote: String
    var sealedAt: Date
}

struct VaultBrief: Hashable {
    var blessings: [RiteBlessing]
    var suggestedGem: GemKind?
    var quietHint: String
    var fromChamberId: Int?
}
