//
//  ScoreCalculator.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum ScoreCalculator {
    static func score(for events: [ClearEvent], comboIndex: Int) -> Int {
        guard !events.isEmpty else { return 0 }
        let base = events.count * 10
        let chainBonus = events.filter(\.wasChained).count * 15
        let specialBonus = events.compactMap(\.special).count * 20
        let combo = comboIndex * 8
        return base + chainBonus + specialBonus + combo
    }
}
