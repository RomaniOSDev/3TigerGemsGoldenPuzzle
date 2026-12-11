//
//  LevelSelectView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct LevelSelectView: View {
    @EnvironmentObject private var store: ProgressStore

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            CaveBackgroundView()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Chambers")
                        .font(CaveTypography.display(28))
                        .foregroundStyle(CavePalette.gold)

                    Text("Each chamber is a planned rite. Carry seals from Hex Radar insights — no luck wheels.")
                        .font(CaveTypography.body(14))
                        .foregroundStyle(CavePalette.cream.opacity(0.85))

                    if !store.activeBlessings.isEmpty {
                        CavePanel {
                            Text("Active seal: " + store.activeBlessings.map(\.title).joined(separator: ", "))
                                .font(CaveTypography.caption())
                                .foregroundStyle(CavePalette.gold)
                        }
                    }

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(LevelCatalog.all) { level in
                            levelCell(level)
                        }
                    }
                }
                .padding(.horizontal, CaveMetrics.screenPadding)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .clearScrollBackground()
        }
        .transparentScreenChrome()
        .navigationTitle("Chambers")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    @ViewBuilder
    private func levelCell(_ level: LevelDefinition) -> some View {
        let unlocked = store.isUnlocked(level.id)
        let starCount = store.stars[level.id] ?? 0

        if unlocked {
            NavigationLink {
                GameView(level: level)
            } label: {
                cellContent(level, unlocked: true, stars: starCount)
            }
            .buttonStyle(.plain)
        } else {
            cellContent(level, unlocked: false, stars: 0)
        }
    }

    private func cellContent(_ level: LevelDefinition, unlocked: Bool, stars: Int) -> some View {
        VStack(spacing: 6) {
            Text("\(level.id)")
                .font(CaveTypography.display(24))
                .foregroundStyle(unlocked ? CavePalette.cream : CavePalette.cream.opacity(0.35))
            Text(level.goal.shortLabel)
                .font(CaveTypography.caption(10))
                .foregroundStyle(unlocked ? CavePalette.cream.opacity(0.85) : CavePalette.cream.opacity(0.3))
                .lineLimit(2)
                .multilineTextAlignment(.center)
            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { index in
                    Image(systemName: index < stars ? "star.fill" : "star")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(unlocked ? CavePalette.gold : CavePalette.cream.opacity(0.25))
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: 96)
        .background(
            LinearGradient(
                colors: unlocked
                    ? [CavePalette.goldDeep.opacity(0.55), CavePalette.purpleShadow.opacity(0.9)]
                    : [CavePalette.void.opacity(0.5), CavePalette.caveDeep],
                startPoint: .top,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(CavePalette.gold.opacity(unlocked ? 0.8 : 0.2), lineWidth: 1.5)
            )
        )
        .opacity(unlocked ? 1 : 0.7)
    }
}
