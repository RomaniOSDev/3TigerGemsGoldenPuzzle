//
//  MatchFinder.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum MatchFinder {
    static func findMatches(on board: [[BoardCell?]]) -> [MatchGroup] {
        let size = board.count
        var raw: [Set<BoardCoord>: GemKind] = [:]

        // Horizontal runs
        for row in 0..<size {
            var col = 0
            while col < size {
                guard let gem = board[row][col]?.gem else {
                    col += 1
                    continue
                }
                var end = col + 1
                while end < size, board[row][end]?.gem == gem {
                    end += 1
                }
                let length = end - col
                if length >= 3 {
                    var coords = Set<BoardCoord>()
                    for c in col..<end {
                        coords.insert(BoardCoord(row: row, col: c))
                    }
                    raw[coords] = gem
                }
                col = end
            }
        }

        // Vertical runs
        for col in 0..<size {
            var row = 0
            while row < size {
                guard let gem = board[row][col]?.gem else {
                    row += 1
                    continue
                }
                var end = row + 1
                while end < size, board[end][col]?.gem == gem {
                    end += 1
                }
                let length = end - row
                if length >= 3 {
                    var coords = Set<BoardCoord>()
                    for r in row..<end {
                        coords.insert(BoardCoord(row: r, col: col))
                    }
                    raw[coords] = gem
                }
                row = end
            }
        }

        return merge(raw.map { MatchGroup(coords: $0.key, gem: $0.value, creates: nil) })
            .map { group in
                var copy = group
                copy.creates = SpecialFactory.special(for: group.coords)
                return copy
            }
    }

    private static func merge(_ groups: [MatchGroup]) -> [MatchGroup] {
        var result = groups
        var merged = true
        while merged {
            merged = false
            outer: for i in 0..<result.count {
                for j in (i + 1)..<result.count {
                    if result[i].gem == result[j].gem,
                       !result[i].coords.isDisjoint(with: result[j].coords) {
                        result[i].coords.formUnion(result[j].coords)
                        result.remove(at: j)
                        merged = true
                        break outer
                    }
                }
            }
        }
        return result
    }
}
