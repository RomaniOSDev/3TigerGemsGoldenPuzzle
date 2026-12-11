//
//  SpecialKind.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum SpecialKind: String, Codable, Hashable {
    /// 4-in-a-row → clears a row or column when activated
    case fireball
    /// 5-in-a-row → clears all gems of one color
    case goldenTiger
    /// L / T shape → clears both diagonals
    case chest

    var assetName: String {
        switch self {
        case .fireball: return "special_fireball"
        case .goldenTiger: return "special_golden_tiger"
        case .chest: return "special_chest"
        }
    }
}
