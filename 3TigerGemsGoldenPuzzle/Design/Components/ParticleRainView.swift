//
//  ParticleRainView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct ParticleRainView: View {
    var active: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !active)) { timeline in
            Canvas { context, size in
                guard active else { return }
                let t = timeline.date.timeIntervalSinceReferenceDate
                for i in 0..<36 {
                    let seed = Double(i)
                    let x = (sin(seed * 12.3) * 0.5 + 0.5) * size.width
                    let speed = 55 + (seed.truncatingRemainder(dividingBy: 7)) * 22
                    let y = (t * speed + seed * 37).truncatingRemainder(dividingBy: Double(size.height + 40)) - 20
                    let width: CGFloat = i.isMultiple(of: 3) ? 6 : 3.5
                    let height: CGFloat = i.isMultiple(of: 3) ? 12 : 8
                    let rect = CGRect(x: x, y: y, width: width, height: height)
                    context.fill(
                        Path(roundedRect: rect, cornerRadius: 2),
                        with: .color(i.isMultiple(of: 2) ? CavePalette.gold.opacity(0.7) : CavePalette.cream.opacity(0.45))
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .opacity(active ? 1 : 0)
        .animation(.easeInOut(duration: 0.2), value: active)
    }
}
