//
//  GameHUDView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct GameHUDView: View {
    @ObservedObject var session: GameSession
    @ObservedObject var store: ProgressStore

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.level.title)
                        .font(CaveTypography.title(18))
                        .foregroundStyle(CavePalette.gold)
                    Text(session.level.goal.shortLabel)
                        .font(CaveTypography.caption())
                        .foregroundStyle(CavePalette.cream.opacity(0.85))
                }
                Spacer()
                metric(title: "Moves", value: "\(session.movesLeft)")
                metric(title: "Score", value: "\(session.progress.score)")
            }

            ProgressView(
                value: Double(session.progress.currentValue(for: session.level.goal)),
                total: Double(max(1, session.progress.targetValue(for: session.level.goal)))
            )
            .tint(CavePalette.gold)

            HStack(spacing: 8) {
                ForEach(BoosterKind.allCases) { kind in
                    boosterChip(kind)
                }
                if session.boosterMode != .none {
                    Button("Cancel") { session.cancelBooster() }
                        .font(CaveTypography.caption())
                        .foregroundStyle(CavePalette.cream)
                }
            }

            if session.boosterMode == .awaitingColorPick {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(GemKind.allCases) { gem in
                            Button {
                                session.pickColorForShift(gem)
                            } label: {
                                Text(gem.displayName)
                                    .font(CaveTypography.caption(12))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(CavePalette.gem(gem).opacity(0.85)))
                                    .foregroundStyle(CavePalette.cream)
                            }
                        }
                    }
                }
            }

            if let message = session.message {
                Text(message)
                    .font(CaveTypography.caption())
                    .foregroundStyle(CavePalette.cream)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(CavePalette.panel)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(CavePalette.gold.opacity(0.3), lineWidth: 1)
                )
        )
    }

    private func metric(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(CaveTypography.caption(11))
                .foregroundStyle(CavePalette.cream.opacity(0.7))
            Text(value)
                .font(CaveTypography.title(16))
                .foregroundStyle(CavePalette.gold)
        }
        .frame(minWidth: 58)
    }

    private func boosterChip(_ kind: BoosterKind) -> some View {
        let count = store.boosters[kind] ?? 0
        return Button {
            session.activateBooster(kind)
        } label: {
            VStack(spacing: 2) {
                Image(kind.assetName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                Text("×\(count)")
                    .font(CaveTypography.caption(11))
            }
            .foregroundStyle(CavePalette.cream)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(CavePalette.void.opacity(0.45))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(CavePalette.gold.opacity(0.35), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(count == 0 || session.phase != .playing)
    }
}
