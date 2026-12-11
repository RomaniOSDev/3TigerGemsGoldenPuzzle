//
//  BoosterKind.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum BoosterKind: String, CaseIterable, Codable, Identifiable {
    case thorHammer
    case colorShift
    case goldenRain

    var id: String { rawValue }

    var assetName: String {
        switch self {
        case .thorHammer: return "booster_hammer"
        case .colorShift: return "booster_shift"
        case .goldenRain: return "booster_rain"
        }
    }

    var title: String {
        switch self {
        case .thorHammer: return "Thor's Hammer"
        case .colorShift: return "Color Shift"
        case .goldenRain: return "Golden Rain"
        }
    }

    var detail: String {
        switch self {
        case .thorHammer: return "Smash one tile and break its chain."
        case .colorShift: return "Change any tile to the gem you need."
        case .goldenRain: return "Clear three random tiles as a helper."
        }
    }

    /// Soft-currency price in the cave shop.
    var goldPrice: Int {
        switch self {
        case .thorHammer: return 120
        case .colorShift: return 150
        case .goldenRain: return 100
        }
    }

    var packCount: Int {
        switch self {
        case .thorHammer: return 3
        case .colorShift: return 3
        case .goldenRain: return 2
        }
    }
}
