//
//  SwapValidator.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum SwapValidator {
    static func canSwap(
        _ a: BoardCoord,
        _ b: BoardCoord,
        on board: [[BoardCell?]]
    ) -> Bool {
        guard a.isAdjacent(to: b) else { return false }
        guard let cellA = board[a.row][a.col], let cellB = board[b.row][b.col] else { return false }
        if cellA.chained || cellB.chained { return false }

        var trial = board
        trial[a.row][a.col] = cellB
        trial[b.row][b.col] = cellA

        if cellA.special != nil || cellB.special != nil {
            return true
        }

        return !MatchFinder.findMatches(on: trial).isEmpty
    }
}
