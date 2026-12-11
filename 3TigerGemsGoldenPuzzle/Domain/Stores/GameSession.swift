//
//  GameSession.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation
import Combine
import SwiftUI
import UIKit

enum BoosterMode: Equatable {
    case none
    case hammer
    case colorShift(GemKind)
    case awaitingColorPick
}

enum GamePhase: Equatable {
    case playing
    case animating
    case won
    case lost
}

@MainActor
final class GameSession: ObservableObject {
    let level: LevelDefinition
    let blessings: [RiteBlessing]

    @Published private(set) var board: [[BoardCell?]]
    @Published private(set) var movesLeft: Int
    @Published private(set) var progress: LevelProgress
    @Published private(set) var selected: BoardCoord?
    @Published private(set) var phase: GamePhase = .playing
    @Published private(set) var lastCleared: Set<BoardCoord> = []
    @Published private(set) var matchBursts: [MatchBurst] = []
    @Published private(set) var comboBanner: ComboBanner?
    @Published private(set) var showGoldenRain: Bool = false
    @Published private(set) var tigerReact: Bool = false
    @Published var boosterMode: BoosterMode = .none
    @Published var message: String?
    @Published var needsHexTag: Bool = false

    private var rng = SeededGenerator(seed: UInt64.random(in: .min ... .max))
    private let progressStore: ProgressStore
    private let rareChance: Double
    private var magnetCharges: Int

    init(level: LevelDefinition, progressStore: ProgressStore = .shared) {
        self.level = level
        self.progressStore = progressStore
        let taken = progressStore.consumeBlessingsForRun()
        self.blessings = taken

        var moves = level.moves
        var chains = level.chainCount
        var rare = GemKind.rareChanceDefault
        var magnet = 0

        if taken.contains(.emberWard) { moves += 3 }
        if taken.contains(.chainSoftener) { chains = max(0, chains - 2) }
        if taken.contains(.boneSense) { rare = 0.18 }
        if taken.contains(.relicMagnet) { magnet = 5 }

        self.movesLeft = moves
        self.rareChance = rare
        self.magnetCharges = magnet
        self.progress = LevelProgress()
        var board = BoardGenerator.makeBoard(
            size: level.boardSize,
            chainCount: chains,
            rareChance: rare
        )
        if taken.contains(.tigerFavor) {
            let mid = level.boardSize / 2
            if var cell = board[mid][mid] {
                cell.special = .fireball
                board[mid][mid] = cell
            }
        }
        self.board = board
        if !taken.isEmpty {
            message = "Rite blessings active: " + taken.map(\.title).joined(separator: ", ")
        }
    }

    func tap(at coord: BoardCoord) {
        guard phase == .playing else { return }

        switch boosterMode {
        case .hammer:
            applyHammer(at: coord)
            return
        case .colorShift(let gem):
            applyColorShift(at: coord, to: gem)
            return
        case .awaitingColorPick:
            return
        case .none:
            break
        }

        if let current = selected {
            if current == coord {
                selected = nil
                return
            }
            if current.isAdjacent(to: coord) {
                attemptSwap(from: current, to: coord)
                selected = nil
            } else {
                selected = coord
            }
        } else {
            selected = coord
        }
    }

    func activateBooster(_ kind: BoosterKind) {
        guard phase == .playing else { return }
        switch kind {
        case .thorHammer:
            guard progressStore.boosters[.thorHammer, default: 0] > 0 else {
                message = "No hammers left. Visit the Reliquary."
                return
            }
            boosterMode = .hammer
            message = "Tap a tile to smash it."
        case .colorShift:
            guard progressStore.boosters[.colorShift, default: 0] > 0 else {
                message = "No color shifts left. Visit the Reliquary."
                return
            }
            boosterMode = .awaitingColorPick
            message = "Choose a gem color, then a tile."
        case .goldenRain:
            guard progressStore.consumeBooster(.goldenRain) else {
                message = "No golden rain left. Visit the Reliquary."
                return
            }
            runGoldenRain()
        }
    }

    func pickColorForShift(_ gem: GemKind) {
        guard boosterMode == .awaitingColorPick else { return }
        boosterMode = .colorShift(gem)
        message = "Tap a tile to recolor it."
    }

    func cancelBooster() {
        boosterMode = .none
        message = nil
    }

    func submitHexTag(_ tag: HexTag) {
        progressStore.logHex(tag, chamberId: level.id)
        needsHexTag = false
        message = "Hex logged: \(tag.title)"
    }

    private func attemptSwap(from a: BoardCoord, to b: BoardCoord) {
        guard SwapValidator.canSwap(a, b, on: board) else {
            message = "That swap won't advance the rite."
            return
        }

        var next = board
        let cellA = next[a.row][a.col]
        next[a.row][a.col] = next[b.row][b.col]
        next[b.row][b.col] = cellA
        board = next
        movesLeft -= 1

        phase = .animating
        Task { await resolveAfterSwap(focus: b, also: a) }
    }

    private func resolveAfterSwap(focus: BoardCoord, also: BoardCoord) async {
        var working = board
        var steps: [ResolveStep] = []

        let focusSpecial = working[focus.row][focus.col]?.special
        let alsoSpecial = working[also.row][also.col]?.special

        if focusSpecial != nil {
            steps.append(contentsOf: CascadeResolver.activateSpecial(at: focus, board: &working, rareChance: rareChance, using: &rng))
        } else if alsoSpecial != nil {
            steps.append(contentsOf: CascadeResolver.activateSpecial(at: also, board: &working, rareChance: rareChance, using: &rng))
        } else {
            steps.append(contentsOf: CascadeResolver.resolveMatches(board: &working, preferredSpecialAt: focus, rareChance: rareChance, using: &rng))
        }

        await play(steps: steps, boardAfter: working)
    }

    private func play(steps: [ResolveStep], boardAfter: [[BoardCell?]]) async {
        for (index, step) in steps.enumerated() {
            let combo = index + 1
            lastCleared = Set(step.cleared.map(\.coord))
            let burstTime = Date()
            matchBursts = step.cleared.map {
                MatchBurst(id: UUID(), coord: $0.coord, gem: $0.gem, startedAt: burstTime)
            }
            if combo >= 2 {
                comboBanner = ComboBanner(id: UUID(), multiplier: combo)
            }
            applyProgress(from: step, comboMultiplier: combo)
            showGoldenRain = true
            tigerReact = step.scoreDelta >= 40 || combo >= 3
            if progressStore.hapticsEnabled {
                let style: UIImpactFeedbackGenerator.FeedbackStyle = combo >= 4 ? .heavy : .medium
                UIImpactFeedbackGenerator(style: style).impactOccurred()
            }

            // Hold matched tiles so they can pop and glow.
            try? await Task.sleep(nanoseconds: 180_000_000)

            withAnimation(.spring(response: 0.28, dampingFraction: 0.55)) {
                board = snapshotKeepingUncleared(from: board, cleared: lastCleared)
            }

            // Keep rings and shards visible while tiles leave.
            try? await Task.sleep(nanoseconds: 320_000_000)
            showGoldenRain = false
            tigerReact = false
            lastCleared = []
            matchBursts = []
        }

        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            board = boardAfter
        }
        try? await Task.sleep(nanoseconds: 120_000_000)
        comboBanner = nil
        evaluateEnd()
    }

    private func snapshotKeepingUncleared(from source: [[BoardCell?]], cleared: Set<BoardCoord>) -> [[BoardCell?]] {
        var copy = source
        for coord in cleared {
            copy[coord.row][coord.col] = nil
        }
        return copy
    }

    private func applyProgress(from step: ResolveStep, comboMultiplier: Int = 1) {
        let bonus = max(0, comboMultiplier - 1) * max(12, step.cleared.count * 4)
        progress.score += step.scoreDelta + bonus
        for event in step.cleared {
            var amount = 1
            if magnetCharges > 0, case .collect(let gem, _) = level.goal, event.gem == gem {
                amount = 2
                magnetCharges -= 1
            }
            progress.addCollected(event.gem, amount: amount)
            if event.wasChained {
                progress.chainsBroken += 1
            }
        }
    }

    private func evaluateEnd() {
        if progress.meets(level.goal) {
            phase = .won
            progressStore.complete(level: level, score: progress.score, movesLeft: movesLeft)
            message = "Chamber rite complete. Seal your blessings."
            return
        }
        if movesLeft <= 0 {
            phase = .lost
            needsHexTag = true
            message = "Rite broken. Tag the hex for the ledger."
            return
        }
        phase = .playing
    }


    private func applyHammer(at coord: BoardCoord) {
        guard progressStore.consumeBooster(.thorHammer) else { return }
        boosterMode = .none
        message = nil
        guard var cell = board[coord.row][coord.col] else { return }

        var working = board
        var events: [ClearEvent] = []

        if cell.chained {
            cell.chained = false
            working[coord.row][coord.col] = cell
            progress.chainsBroken += 1
            board = working
            message = "Chain shattered!"
            return
        }

        events.append(ClearEvent(coord: coord, gem: cell.gem, wasChained: false, special: cell.special))
        working[coord.row][coord.col] = nil
        BoardGenerator.refill(&working, rareChance: rareChance, using: &rng)
        let follow = CascadeResolver.resolveMatches(board: &working, rareChance: rareChance, using: &rng)
        let first = ResolveStep(cleared: events, spawnedSpecial: nil, scoreDelta: 25)
        phase = .animating
        Task { await play(steps: [first] + follow, boardAfter: working) }
    }

    private func applyColorShift(at coord: BoardCoord, to gem: GemKind) {
        guard progressStore.consumeBooster(.colorShift) else { return }
        boosterMode = .none
        message = nil
        guard var cell = board[coord.row][coord.col], !cell.chained else {
            message = "Cannot recolor a chained tile."
            return
        }
        cell.gem = gem
        var working = board
        working[coord.row][coord.col] = cell
        board = working
        phase = .animating
        let steps = CascadeResolver.resolveMatches(board: &working, preferredSpecialAt: coord, rareChance: rareChance, using: &rng)
        Task { await play(steps: steps, boardAfter: working) }
    }

    private func runGoldenRain() {
        message = nil
        boosterMode = .none
        phase = .animating
        var working = board
        let size = level.boardSize
        var picks: [BoardCoord] = []
        var attempts = 0
        while picks.count < 3, attempts < 40 {
            attempts += 1
            let coord = BoardCoord(
                row: Int.random(in: 0..<size, using: &rng),
                col: Int.random(in: 0..<size, using: &rng)
            )
            if working[coord.row][coord.col] != nil, !picks.contains(coord) {
                picks.append(coord)
            }
        }

        var events: [ClearEvent] = []
        for coord in picks {
            guard let cell = working[coord.row][coord.col] else { continue }
            events.append(ClearEvent(coord: coord, gem: cell.gem, wasChained: cell.chained, special: cell.special))
            working[coord.row][coord.col] = nil
        }
        BoardGenerator.refill(&working, rareChance: rareChance, using: &rng)
        let first = ResolveStep(cleared: events, spawnedSpecial: nil, scoreDelta: 15)
        let follow = CascadeResolver.resolveMatches(board: &working, rareChance: rareChance, using: &rng)
        Task { await play(steps: [first] + follow, boardAfter: working) }
    }
}
