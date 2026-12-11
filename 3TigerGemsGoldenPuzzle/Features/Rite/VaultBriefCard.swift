//
//  VaultBriefCard.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct VaultBriefCard: View {
    let brief: VaultBrief
    var onDismiss: () -> Void
    var onOpenRadar: () -> Void

    var body: some View {
        CavePanel {
            VStack(alignment: .leading, spacing: 12) {
                Text("Vault Brief")
                    .font(CaveTypography.display(24))
                    .foregroundStyle(CavePalette.gold)
                Text("Carry-over from your last Chamber Seal. Plan today’s rite before you enter.")
                    .font(CaveTypography.body(14))
                    .foregroundStyle(CavePalette.cream.opacity(0.9))

                if let chamber = brief.fromChamberId {
                    Text("Sealed after Chamber \(chamber)")
                        .font(CaveTypography.caption())
                        .foregroundStyle(CavePalette.cream.opacity(0.7))
                }

                if brief.blessings.isEmpty {
                    Text("No active blessings. Clear a chamber and seal up to three.")
                        .font(CaveTypography.caption())
                        .foregroundStyle(CavePalette.cream.opacity(0.75))
                } else {
                    ForEach(brief.blessings) { blessing in
                        HStack(spacing: 8) {
                            Image(systemName: blessing.symbolName)
                                .foregroundStyle(CavePalette.gold)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(blessing.title)
                                    .font(CaveTypography.title(14))
                                    .foregroundStyle(CavePalette.cream)
                                Text(blessing.detail)
                                    .font(CaveTypography.caption(11))
                                    .foregroundStyle(CavePalette.cream.opacity(0.7))
                            }
                        }
                    }
                }

                if let gem = brief.suggestedGem {
                    HStack(spacing: 10) {
                        Image(gem.assetName)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 36, height: 36)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Ledger suggests \(gem.displayName)")
                                .font(CaveTypography.title(14))
                                .foregroundStyle(CavePalette.gold)
                            Text(brief.quietHint)
                                .font(CaveTypography.caption(11))
                                .foregroundStyle(CavePalette.cream.opacity(0.75))
                        }
                    }
                }

                Button("Begin with Brief", action: onDismiss)
                    .buttonStyle(GoldButtonStyle())
                Button("Open Hex Radar", action: onOpenRadar)
                    .font(CaveTypography.body(14))
                    .foregroundStyle(CavePalette.cream)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}
