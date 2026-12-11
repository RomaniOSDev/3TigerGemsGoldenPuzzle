//
//  GemKind.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum GemKind: String, CaseIterable, Codable, Hashable, Identifiable {
    case ruby
    case coin
    case amulet
    case tigerMask
    case dogKing
    case blueBone

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .ruby: return "Ruby"
        case .coin: return "Gold Coin"
        case .amulet: return "Amulet"
        case .tigerMask: return "Tiger Mask"
        case .dogKing: return "Dog King"
        case .blueBone: return "Blue Bone"
        }
    }

    /// Common gems used for normal board fills. Blue bone is rarer.
    static var commonPool: [GemKind] {
        [.ruby, .coin, .amulet, .tigerMask, .dogKing]
    }

    static var rareChanceDefault: Double = 0.08

    static func random(using rng: inout some RandomNumberGenerator, rareChance: Double? = nil) -> GemKind {
        let chance = rareChance ?? rareChanceDefault
        if Double.random(in: 0...1, using: &rng) < chance {
            return .blueBone
        }
        return commonPool.randomElement(using: &rng) ?? .ruby
    }

    var assetName: String {
        switch self {
        case .ruby: return "tile_ruby"
        case .coin: return "tile_coin"
        case .amulet: return "tile_amulet"
        case .tigerMask: return "tile_tiger_mask"
        case .dogKing: return "tile_dog_king"
        case .blueBone: return "tile_blue_bone"
        }
    }
}
