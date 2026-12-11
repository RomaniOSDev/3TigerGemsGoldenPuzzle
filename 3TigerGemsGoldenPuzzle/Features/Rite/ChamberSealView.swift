//
//  ChamberSealView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct ChamberSealView: View {
    let chamberId: Int
    var onSeal: ([RiteBlessing], String) -> Void
    var onSkip: () -> Void

    @State private var selected: Set<RiteBlessing> = []
    @State private var residue = ""

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            ScrollView {
                CavePanel {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Chamber Seal")
                            .font(CaveTypography.display(26))
                            .foregroundStyle(CavePalette.gold)
                        Text("Pick up to three blessings to carry into the next cave. This seal feeds tomorrow’s Vault Brief.")
                            .font(CaveTypography.body(14))
                            .foregroundStyle(CavePalette.cream.opacity(0.9))

                        ForEach(RiteBlessing.allCases) { blessing in
                            Button {
                                toggle(blessing)
                            } label: {
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: selected.contains(blessing) ? "checkmark.seal.fill" : "seal")
                                        .foregroundStyle(CavePalette.gold)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(blessing.title)
                                            .font(CaveTypography.title(15))
                                            .foregroundStyle(CavePalette.cream)
                                        Text(blessing.detail)
                                            .font(CaveTypography.caption(12))
                                            .foregroundStyle(CavePalette.cream.opacity(0.75))
                                            .multilineTextAlignment(.leading)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(selected.contains(blessing) ? CavePalette.gold.opacity(0.18) : CavePalette.void.opacity(0.35))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(CavePalette.gold.opacity(selected.contains(blessing) ? 0.7 : 0.25), lineWidth: 1)
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }

                        Text("Residue note")
                            .font(CaveTypography.title(14))
                            .foregroundStyle(CavePalette.gold)
                        TextField("What still echoes from Chamber \(chamberId)?", text: $residue)
                            .textFieldStyle(.roundedBorder)
                            .foregroundStyle(CavePalette.void)

                        Button("Seal Rite") {
                            onSeal(Array(selected), residue)
                        }
                        .buttonStyle(GoldButtonStyle(enabled: !selected.isEmpty))
                        .disabled(selected.isEmpty)

                        Button("Skip Seal", action: onSkip)
                            .font(CaveTypography.body(14))
                            .foregroundStyle(CavePalette.cream.opacity(0.8))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
            .clearScrollBackground()
        }
    }

    private func toggle(_ blessing: RiteBlessing) {
        if selected.contains(blessing) {
            selected.remove(blessing)
        } else if selected.count < 3 {
            selected.insert(blessing)
        }
    }
}
