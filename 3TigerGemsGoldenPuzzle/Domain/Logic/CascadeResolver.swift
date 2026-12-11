//
//  CascadeResolver.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

enum CascadeResolver {
    static func resolveMatches(
        board: inout [[BoardCell?]],
        preferredSpecialAt: BoardCoord? = nil,
        rareChance: Double = GemKind.rareChanceDefault,
        using rng: inout some RandomNumberGenerator
    ) -> [ResolveStep] {
        var steps: [ResolveStep] = []
        var safety = 0

        while safety < 20 {
            safety += 1
            let groups = MatchFinder.findMatches(on: board)
            guard !groups.isEmpty else { break }

            var clearedCoords = Set<BoardCoord>()
            var events: [ClearEvent] = []
            var spawned: (coord: BoardCoord, special: SpecialKind, gem: GemKind)?
            let size = board.count

            for group in groups {
                var wave = group.coords
                // Specials caught in a match also detonate.
                for coord in group.coords {
                    guard let cell = board[coord.row][coord.col], let special = cell.special else { continue }
                    wave.formUnion(blastArea(special: special, at: coord, gem: cell.gem, size: size, board: board, rng: &rng))
                }

                for coord in wave {
                    guard clearedCoords.insert(coord).inserted else { continue }
                    guard let cell = board[coord.row][coord.col] else { continue }
                    events.append(
                        ClearEvent(
                            coord: coord,
                            gem: cell.gem,
                            wasChained: cell.chained,
                            special: cell.special
                        )
                    )
                    board[coord.row][coord.col] = nil
                }

                if let special = group.creates {
                    let spawnCoord = pickSpawn(
                        in: group.coords,
                        preferred: preferredSpecialAt
                    )
                    // Only spawn if the seat was part of the original match group.
                    spawned = (spawnCoord, special, group.gem)
                    board[spawnCoord.row][spawnCoord.col] = BoardCell(
                        gem: group.gem,
                        special: special,
                        chained: false
                    )
                }
            }

            let score = ScoreCalculator.score(for: events, comboIndex: steps.count)
            steps.append(ResolveStep(cleared: events, spawnedSpecial: spawned, scoreDelta: score))
            BoardGenerator.refill(&board, rareChance: rareChance, using: &rng)
        }

        return steps
    }

    /// Activate a special tile (after swap onto it or booster).
    static func activateSpecial(
        at coord: BoardCoord,
        board: inout [[BoardCell?]],
        rareChance: Double = GemKind.rareChanceDefault,
        using rng: inout some RandomNumberGenerator
    ) -> [ResolveStep] {
        guard let cell = board[coord.row][coord.col], let special = cell.special else {
            return []
        }

        var toClear = Set<BoardCoord>()
        let size = board.count

        switch special {
        case .fireball:
            if Bool.random(using: &rng) {
                for c in 0..<size { toClear.insert(BoardCoord(row: coord.row, col: c)) }
            } else {
                for r in 0..<size { toClear.insert(BoardCoord(row: r, col: coord.col)) }
            }
        case .goldenTiger:
            for r in 0..<size {
                for c in 0..<size {
                    if board[r][c]?.gem == cell.gem {
                        toClear.insert(BoardCoord(row: r, col: c))
                    }
                }
            }
        case .chest:
            for offset in -size..<size {
                let a = BoardCoord(row: coord.row + offset, col: coord.col + offset)
                let b = BoardCoord(row: coord.row + offset, col: coord.col - offset)
                if a.row >= 0, a.row < size, a.col >= 0, a.col < size { toClear.insert(a) }
                if b.row >= 0, b.row < size, b.col >= 0, b.col < size { toClear.insert(b) }
            }
        }

        var events: [ClearEvent] = []
        for point in toClear {
            guard let target = board[point.row][point.col] else { continue }
            events.append(
                ClearEvent(
                    coord: point,
                    gem: target.gem,
                    wasChained: target.chained,
                    special: target.special
                )
            )
            board[point.row][point.col] = nil
        }

        let first = ResolveStep(
            cleared: events,
            spawnedSpecial: nil,
            scoreDelta: ScoreCalculator.score(for: events, comboIndex: 0) + 50
        )
        BoardGenerator.refill(&board, rareChance: rareChance, using: &rng)
        var steps = [first]
        steps.append(contentsOf: resolveMatches(board: &board, rareChance: rareChance, using: &rng))
        return steps
    }

    private static func pickSpawn(in coords: Set<BoardCoord>, preferred: BoardCoord?) -> BoardCoord {
        if let preferred, coords.contains(preferred) {
            return preferred
        }
        return coords.sorted { lhs, rhs in
            if lhs.row == rhs.row { return lhs.col < rhs.col }
            return lhs.row < rhs.row
        }.first!
    }

    private static func blastArea(
        special: SpecialKind,
        at coord: BoardCoord,
        gem: GemKind,
        size: Int,
        board: [[BoardCell?]],
        rng: inout some RandomNumberGenerator
    ) -> Set<BoardCoord> {
        var toClear = Set<BoardCoord>()
        switch special {
        case .fireball:
            if Bool.random(using: &rng) {
                for c in 0..<size { toClear.insert(BoardCoord(row: coord.row, col: c)) }
            } else {
                for r in 0..<size { toClear.insert(BoardCoord(row: r, col: coord.col)) }
            }
        case .goldenTiger:
            for r in 0..<size {
                for c in 0..<size {
                    if board[r][c]?.gem == gem {
                        toClear.insert(BoardCoord(row: r, col: c))
                    }
                }
            }
        case .chest:
            for offset in -size..<size {
                let a = BoardCoord(row: coord.row + offset, col: coord.col + offset)
                let b = BoardCoord(row: coord.row + offset, col: coord.col - offset)
                if a.row >= 0, a.row < size, a.col >= 0, a.col < size { toClear.insert(a) }
                if b.row >= 0, b.row < size, b.col >= 0, b.col < size { toClear.insert(b) }
            }
        }
        return toClear
    }
}
