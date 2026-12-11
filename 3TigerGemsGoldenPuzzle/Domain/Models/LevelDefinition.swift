//
//  LevelDefinition.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

struct LevelDefinition: Identifiable, Hashable {
    let id: Int
    let moves: Int
    let goal: LevelGoal
    let boardSize: Int
    let chainCount: Int
    let rewardGold: Int

    var title: String { "Chamber \(id)" }
}
