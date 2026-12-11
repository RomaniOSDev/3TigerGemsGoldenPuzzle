//
//  LevelCatalog.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum LevelCatalog {
    static let all: [LevelDefinition] = [
        LevelDefinition(id: 1, moves: 25, goal: .score(800), boardSize: 8, chainCount: 0, rewardGold: 40),
        LevelDefinition(id: 2, moves: 24, goal: .collect(gem: .ruby, count: 18), boardSize: 8, chainCount: 2, rewardGold: 45),
        LevelDefinition(id: 3, moves: 24, goal: .score(1200), boardSize: 8, chainCount: 3, rewardGold: 50),
        LevelDefinition(id: 4, moves: 22, goal: .collect(gem: .coin, count: 20), boardSize: 8, chainCount: 4, rewardGold: 55),
        LevelDefinition(id: 5, moves: 22, goal: .breakChains(6), boardSize: 8, chainCount: 8, rewardGold: 70),
        LevelDefinition(id: 6, moves: 22, goal: .collect(gem: .amulet, count: 16), boardSize: 8, chainCount: 4, rewardGold: 60),
        LevelDefinition(id: 7, moves: 20, goal: .score(1600), boardSize: 8, chainCount: 5, rewardGold: 65),
        LevelDefinition(id: 8, moves: 20, goal: .collect(gem: .tigerMask, count: 14), boardSize: 8, chainCount: 5, rewardGold: 70),
        LevelDefinition(id: 9, moves: 20, goal: .breakChains(8), boardSize: 8, chainCount: 10, rewardGold: 80),
        LevelDefinition(id: 10, moves: 18, goal: .score(2000), boardSize: 8, chainCount: 6, rewardGold: 90),
        LevelDefinition(id: 11, moves: 18, goal: .collect(gem: .dogKing, count: 14), boardSize: 8, chainCount: 6, rewardGold: 85),
        LevelDefinition(id: 12, moves: 18, goal: .collect(gem: .blueBone, count: 8), boardSize: 8, chainCount: 5, rewardGold: 100),
        LevelDefinition(id: 13, moves: 18, goal: .breakChains(10), boardSize: 8, chainCount: 12, rewardGold: 110),
        LevelDefinition(id: 14, moves: 16, goal: .score(2400), boardSize: 8, chainCount: 7, rewardGold: 120),
        LevelDefinition(id: 15, moves: 16, goal: .collect(gem: .ruby, count: 24), boardSize: 8, chainCount: 8, rewardGold: 130),
        LevelDefinition(id: 16, moves: 16, goal: .score(2800), boardSize: 9, chainCount: 8, rewardGold: 140),
        LevelDefinition(id: 17, moves: 15, goal: .breakChains(12), boardSize: 9, chainCount: 14, rewardGold: 150),
        LevelDefinition(id: 18, moves: 15, goal: .collect(gem: .coin, count: 28), boardSize: 9, chainCount: 8, rewardGold: 160),
        LevelDefinition(id: 19, moves: 14, goal: .score(3200), boardSize: 9, chainCount: 10, rewardGold: 180),
        LevelDefinition(id: 20, moves: 14, goal: .breakChains(14), boardSize: 9, chainCount: 16, rewardGold: 220)
    ]

    static func level(id: Int) -> LevelDefinition? {
        all.first { $0.id == id }
    }
}
