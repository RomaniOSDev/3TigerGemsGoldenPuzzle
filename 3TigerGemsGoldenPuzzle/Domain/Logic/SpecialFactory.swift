//
//  SpecialFactory.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum SpecialFactory {
    static func special(for coords: Set<BoardCoord>) -> SpecialKind? {
        guard coords.count >= 4 else { return nil }

        if coords.count >= 5, isStraightLine(coords) {
            return .goldenTiger
        }

        if isLTShape(coords) {
            return .chest
        }

        if coords.count >= 4, isStraightLine(coords) {
            return .fireball
        }

        if coords.count >= 5 {
            return .goldenTiger
        }

        return .fireball
    }

    private static func isStraightLine(_ coords: Set<BoardCoord>) -> Bool {
        let rows = Set(coords.map(\.row))
        let cols = Set(coords.map(\.col))
        return rows.count == 1 || cols.count == 1
    }

    /// L or T: at least one full row segment and one full column segment sharing a corner/center.
    private static func isLTShape(_ coords: Set<BoardCoord>) -> Bool {
        guard coords.count >= 5 else { return false }
        let rows = Dictionary(grouping: coords, by: \.row)
        let cols = Dictionary(grouping: coords, by: \.col)
        let longRows = rows.values.filter { $0.count >= 3 }.count
        let longCols = cols.values.filter { $0.count >= 3 }.count
        return longRows >= 1 && longCols >= 1
    }
}
