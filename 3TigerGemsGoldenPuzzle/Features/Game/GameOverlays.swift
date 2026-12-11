//
//  GameOverlays.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct GameResultOverlay: View {
    let won: Bool
    let score: Int
    let rewardHint: String
    var onRetry: () -> Void
    var onMap: () -> Void
    var onSeal: (() -> Void)? = nil

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            CavePanel {
                VStack(alignment: .leading, spacing: 14) {
                    Text(won ? "Rite Complete" : "Rite Broken")
                        .font(CaveTypography.display(28))
                        .foregroundStyle(won ? CavePalette.gold : CavePalette.danger)
                    Text(won ? "Seal blessings before the next chamber." : "Tag the hex so Radar can map the curse.")
                        .font(CaveTypography.body(15))
                        .foregroundStyle(CavePalette.cream.opacity(0.9))
                    Text("Score \(score)")
                        .font(CaveTypography.title(18))
                        .foregroundStyle(CavePalette.gold)
                    if won {
                        Text(rewardHint)
                            .font(CaveTypography.caption())
                            .foregroundStyle(CavePalette.cream.opacity(0.8))
                        if let onSeal {
                            Button("Chamber Seal", action: onSeal)
                                .buttonStyle(GoldButtonStyle())
                        }
                        Button("Back to Chambers", action: onMap)
                            .font(CaveTypography.body())
                            .foregroundStyle(CavePalette.cream)
                            .frame(maxWidth: .infinity)
                    } else {
                        Button("Try Again", action: onRetry)
                            .buttonStyle(GoldButtonStyle())
                        Button("Back to Chambers", action: onMap)
                            .font(CaveTypography.body())
                            .foregroundStyle(CavePalette.cream)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.horizontal, 24)
        }
    }
}
