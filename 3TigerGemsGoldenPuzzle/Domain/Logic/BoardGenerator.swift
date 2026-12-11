//
//  BoardGenerator.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum BoardGenerator {
    static func makeBoard(
        size: Int,
        chainCount: Int,
        rareChance: Double = GemKind.rareChanceDefault,
        seed: UInt64? = nil
    ) -> [[BoardCell?]] {
        var rng = SeededGenerator(seed: seed ?? UInt64.random(in: .min ... .max))
        var board: [[BoardCell?]] = Array(
            repeating: Array(repeating: nil, count: size),
            count: size
        )

        for row in 0..<size {
            for col in 0..<size {
                var gem = GemKind.random(using: &rng, rareChance: rareChance)
                var guardLimit = 0
                while wouldCreateMatch(gem: gem, at: BoardCoord(row: row, col: col), board: board), guardLimit < 12 {
                    gem = GemKind.random(using: &rng, rareChance: rareChance)
                    guardLimit += 1
                }
                board[row][col] = BoardCell(gem: gem)
            }
        }

        placeChains(count: min(max(0, chainCount), size * size / 3), on: &board, using: &rng)
        return board
    }

    static func refill(
        _ board: inout [[BoardCell?]],
        rareChance: Double = GemKind.rareChanceDefault,
        using rng: inout some RandomNumberGenerator
    ) {
        let size = board.count
        for col in 0..<size {
            var writeRow = size - 1
            for row in stride(from: size - 1, through: 0, by: -1) {
                if let cell = board[row][col] {
                    if writeRow != row {
                        board[writeRow][col] = cell
                        board[row][col] = nil
                    }
                    writeRow -= 1
                }
            }
            while writeRow >= 0 {
                board[writeRow][col] = BoardCell(gem: GemKind.random(using: &rng, rareChance: rareChance))
                writeRow -= 1
            }
        }
    }

    private static func wouldCreateMatch(gem: GemKind, at coord: BoardCoord, board: [[BoardCell?]]) -> Bool {
        if coord.col >= 2,
           board[coord.row][coord.col - 1]?.gem == gem,
           board[coord.row][coord.col - 2]?.gem == gem {
            return true
        }
        if coord.row >= 2,
           board[coord.row - 1][coord.col]?.gem == gem,
           board[coord.row - 2][coord.col]?.gem == gem {
            return true
        }
        return false
    }

    private static func placeChains(
        count: Int,
        on board: inout [[BoardCell?]],
        using rng: inout some RandomNumberGenerator
    ) {
        let size = board.count
        var placed = 0
        var attempts = 0
        while placed < count, attempts < count * 20 {
            attempts += 1
            let row = Int.random(in: 0..<size, using: &rng)
            let col = Int.random(in: 0..<size, using: &rng)
            guard var cell = board[row][col], !cell.chained else { continue }
            cell.chained = true
            board[row][col] = cell
            placed += 1
        }
    }
}

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x1234_5678_9ABC_DEF0 : seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
