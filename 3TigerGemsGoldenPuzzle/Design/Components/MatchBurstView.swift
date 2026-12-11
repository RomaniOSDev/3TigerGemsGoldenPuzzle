//
//  MatchBurstView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/20/26.
//

import SwiftUI

struct MatchBurst: Identifiable, Equatable {
    let id: UUID
    let coord: BoardCoord
    let gem: GemKind
    let startedAt: Date
}

/// Expanding rings and gem-colored shards over cleared cells.
struct MatchBurstView: View {
    let bursts: [MatchBurst]
    let boardSize: Int
    let cell: CGFloat
    let gap: CGFloat

    private let duration: TimeInterval = 0.48

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 40, paused: bursts.isEmpty)) { timeline in
            Canvas { context, size in
                guard !bursts.isEmpty else { return }
                let now = timeline.date
                let boardSide = CGFloat(boardSize) * cell + CGFloat(boardSize - 1) * gap
                let originX = (size.width - boardSide) / 2
                let originY = (size.height - boardSide) / 2

                for (index, burst) in bursts.enumerated() {
                    let progress = min(1, max(0, now.timeIntervalSince(burst.startedAt) / duration))
                    guard progress < 1 else { continue }
                    let center = CGPoint(
                        x: originX + CGFloat(burst.coord.col) * (cell + gap) + cell / 2,
                        y: originY + CGFloat(burst.coord.row) * (cell + gap) + cell / 2
                    )
                    drawBurst(
                        context: context,
                        center: center,
                        gem: burst.gem,
                        progress: progress,
                        seed: Double(index * 17 + burst.coord.row * 5 + burst.coord.col)
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func drawBurst(
        context: GraphicsContext,
        center: CGPoint,
        gem: GemKind,
        progress: Double,
        seed: Double
    ) {
        let color = CavePalette.gem(gem)
        let ease = 1 - pow(1 - progress, 2)
        let fade = 1 - progress
        let radius = cell * CGFloat(0.25 + ease * 0.95)

        var flash = context
        flash.opacity = 0.45 * fade
        flash.fill(
            Path(ellipseIn: CGRect(
                x: center.x - cell * 0.5,
                y: center.y - cell * 0.5,
                width: cell,
                height: cell
            )),
            with: .color(color)
        )

        var ring = Path()
        ring.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
        var ringContext = context
        ringContext.opacity = 0.95 * fade
        ringContext.stroke(ring, with: .color(CavePalette.gold), lineWidth: 2.8)

        var inner = Path()
        let innerR = radius * 0.55
        inner.addEllipse(in: CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2))
        var innerContext = context
        innerContext.opacity = 0.85 * fade
        innerContext.stroke(inner, with: .color(color), lineWidth: 1.6)

        for i in 0..<12 {
            let angle = (Double(i) / 12.0) * .pi * 2 + seed * 0.13
            let dist = Double(cell) * (0.15 + ease * 1.15)
            let x = center.x + CGFloat(cos(angle) * dist)
            let y = center.y + CGFloat(sin(angle) * dist) - CGFloat(ease * 8)
            let shardW: CGFloat = i.isMultiple(of: 3) ? 5 : 3.5
            let shardH: CGFloat = i.isMultiple(of: 3) ? 11 : 7
            let shard = CGRect(x: x - shardW / 2, y: y - shardH / 2, width: shardW, height: shardH)
            var shardContext = context
            shardContext.opacity = 0.95 * fade
            shardContext.fill(
                Path(roundedRect: shard, cornerRadius: 1.5),
                with: .color(i.isMultiple(of: 2) ? CavePalette.gold : color)
            )
        }
    }
}
