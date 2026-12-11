//
//  HexTag.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

/// Hex Ledger tags — why a rite stalled or what curse pressure hit (signature mechanic).
enum HexTag: String, CaseIterable, Codable, Identifiable, Hashable {
    case chainBind
    case emberFade
    case boneDrought
    case catLaugh
    case vaultEcho

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chainBind: return "Chain Bind"
        case .emberFade: return "Ember Fade"
        case .boneDrought: return "Bone Drought"
        case .catLaugh: return "Cat Laugh"
        case .vaultEcho: return "Vault Echo"
        }
    }

    var detail: String {
        switch self {
        case .chainBind: return "Chains locked the board too tight."
        case .emberFade: return "Moves burned out before the goal."
        case .boneDrought: return "Rare Blue Bones refused to appear."
        case .catLaugh: return "A dead-end swap pattern invited the curse."
        case .vaultEcho: return "Score pressure spiked without a clear line."
        }
    }
}

struct HexLogEntry: Codable, Hashable, Identifiable {
    var id: UUID
    var tag: HexTag
    var chamberId: Int
    var hour: Int
    var createdAt: Date

    init(id: UUID = UUID(), tag: HexTag, chamberId: Int, hour: Int = Calendar.current.component(.hour, from: Date()), createdAt: Date = Date()) {
        self.id = id
        self.tag = tag
        self.chamberId = chamberId
        self.hour = hour
        self.createdAt = createdAt
    }
}

struct HexRadarInsight: Hashable {
    var topTag: HexTag?
    var peakHour: Int?
    var quietWindow: String
    var suggestedGem: GemKind?
}
