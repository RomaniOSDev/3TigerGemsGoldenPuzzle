//
//  TileArtView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct TileArtView: View {
    let cell: BoardCell
    var selected: Bool
    var highlighted: Bool

    var body: some View {
        ZStack {
            FillImage(name: cell.gem.assetName)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(
                    selected || highlighted ? CavePalette.cream : CavePalette.gold.opacity(0.4),
                    lineWidth: selected || highlighted ? 2.5 : 1
                )
                .shadow(
                    color: CavePalette.gem(cell.gem).opacity(highlighted ? 0.95 : (selected ? 0.45 : 0.2)),
                    radius: highlighted ? 14 : (selected ? 6 : 2)
                )

            if highlighted {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [
                                CavePalette.cream.opacity(0.55),
                                CavePalette.gem(cell.gem).opacity(0.25),
                                .clear
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: 28
                        )
                    )
                    .blendMode(.plusLighter)
            }

            if let special = cell.special {
                Image(special.assetName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 18, height: 18)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(CavePalette.gold.opacity(0.8), lineWidth: 1))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(3)
            }

            if cell.chained {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(CavePalette.gold, style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                    .overlay(
                        Image(systemName: "link")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(CavePalette.gold)
                            .padding(4),
                        alignment: .bottomLeading
                    )
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .scaleEffect(highlighted ? 1.22 : (selected ? 1.06 : 1))
        .rotationEffect(.degrees(highlighted ? 8 : 0))
        .brightness(highlighted ? 0.18 : 0)
        .animation(.spring(response: 0.28, dampingFraction: 0.45), value: highlighted)
        .animation(.easeOut(duration: 0.12), value: selected)
    }
}
