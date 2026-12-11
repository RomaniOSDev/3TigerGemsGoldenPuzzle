//
//  GameView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct GameView: View {
    let level: LevelDefinition
    @EnvironmentObject private var store: ProgressStore
    @State private var runID = UUID()

    var body: some View {
        GamePlayScreen(level: level, onRetry: { runID = UUID() })
            .id(runID)
    }
}

private struct GamePlayScreen: View {
    let level: LevelDefinition
    var onRetry: () -> Void

    @EnvironmentObject private var store: ProgressStore
    @StateObject private var session: GameSession
    @Environment(\.dismiss) private var dismiss
    @State private var showSeal = false

    init(level: LevelDefinition, onRetry: @escaping () -> Void) {
        self.level = level
        self.onRetry = onRetry
        _session = StateObject(wrappedValue: GameSession(level: level))
    }

    var body: some View {
        ZStack {
            CaveBackgroundView()

            VStack(spacing: 12) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Label("Chambers", systemImage: "chevron.left")
                            .font(CaveTypography.body(14))
                            .foregroundStyle(CavePalette.gold)
                    }
                    Spacer()
                    GuardianTigerView(react: session.tigerReact, size: 60)
                }
                .padding(.horizontal, CaveMetrics.screenPadding)

                if !session.blessings.isEmpty {
                    Text(session.blessings.map(\.title).joined(separator: " · "))
                        .font(CaveTypography.caption(11))
                        .foregroundStyle(CavePalette.gold.opacity(0.9))
                        .padding(.horizontal, CaveMetrics.screenPadding)
                }

                GameHUDView(session: session, store: store)
                    .padding(.horizontal, CaveMetrics.screenPadding)

                ZStack {
                    GameBoardView(session: session)
                    ParticleRainView(active: session.showGoldenRain)
                    ComboBannerView(banner: session.comboBanner)
                }
                .padding(.horizontal, CaveMetrics.screenPadding)
                .frame(maxHeight: .infinity)
            }
            .padding(.top, 8)
            .padding(.bottom, 12)

            if session.phase == .won || session.phase == .lost {
                if session.needsHexTag {
                    Color.black.opacity(0.55).ignoresSafeArea()
                    HexTagPicker { tag in
                        session.submitHexTag(tag)
                    }
                } else if showSeal {
                    ChamberSealView(
                        chamberId: level.id,
                        onSeal: { blessings, note in
                            store.sealChamber(blessings: blessings, residueNote: note)
                            showSeal = false
                            dismiss()
                        },
                        onSkip: {
                            showSeal = false
                            dismiss()
                        }
                    )
                } else {
                    GameResultOverlay(
                        won: session.phase == .won,
                        score: session.progress.score,
                        rewardHint: "+\(level.rewardGold) gold secured",
                        onRetry: onRetry,
                        onMap: { dismiss() },
                        onSeal: session.phase == .won ? { showSeal = true } : nil
                    )
                }
            }
        }
        .transparentScreenChrome()
        .navigationBarHidden(true)
    }
}
