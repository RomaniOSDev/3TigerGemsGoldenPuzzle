//
//  BoardCell.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

struct BoardCoord: Hashable, Codable {
    var row: Int
    var col: Int

    func neighbors() -> [BoardCoord] {
        [
            BoardCoord(row: row - 1, col: col),
            BoardCoord(row: row + 1, col: col),
            BoardCoord(row: row, col: col - 1),
            BoardCoord(row: row, col: col + 1)
        ]
    }

    func isAdjacent(to other: BoardCoord) -> Bool {
        abs(row - other.row) + abs(col - other.col) == 1
    }
}

struct BoardCell: Identifiable, Hashable, Codable {
    var id: UUID
    var gem: GemKind
    var special: SpecialKind?
    /// Golden chain locking the tile until broken by a match or hammer.
    var chained: Bool

    init(
        id: UUID = UUID(),
        gem: GemKind,
        special: SpecialKind? = nil,
        chained: Bool = false
    ) {
        self.id = id
        self.gem = gem
        self.special = special
        self.chained = chained
    }
}
