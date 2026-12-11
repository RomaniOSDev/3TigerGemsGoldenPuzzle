//
//  MatchResult.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

struct MatchGroup: Hashable {
    var coords: Set<BoardCoord>
    var gem: GemKind
    var creates: SpecialKind?
}

struct ClearEvent: Hashable {
    var coord: BoardCoord
    var gem: GemKind
    var wasChained: Bool
    var special: SpecialKind?
}

struct ResolveStep: Hashable {
    var cleared: [ClearEvent]
    var spawnedSpecial: (coord: BoardCoord, special: SpecialKind, gem: GemKind)?
    var scoreDelta: Int

    static func == (lhs: ResolveStep, rhs: ResolveStep) -> Bool {
        lhs.cleared == rhs.cleared
            && lhs.scoreDelta == rhs.scoreDelta
            && lhs.spawnedSpecial?.coord == rhs.spawnedSpecial?.coord
            && lhs.spawnedSpecial?.special == rhs.spawnedSpecial?.special
            && lhs.spawnedSpecial?.gem == rhs.spawnedSpecial?.gem
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(cleared)
        hasher.combine(scoreDelta)
        hasher.combine(spawnedSpecial?.coord)
        hasher.combine(spawnedSpecial?.special)
        hasher.combine(spawnedSpecial?.gem)
    }
}
