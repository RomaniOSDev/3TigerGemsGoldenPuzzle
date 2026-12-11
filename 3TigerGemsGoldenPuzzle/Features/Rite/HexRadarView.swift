//
//  HexRadarView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct HexRadarView: View {
    @EnvironmentObject private var store: ProgressStore

    var body: some View {
        ZStack {
            CaveBackgroundView()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Hex Radar")
                        .font(CaveTypography.display(28))
                        .foregroundStyle(CavePalette.gold)
                    Text("Tagged curse pressure from broken rites. Use it to choose blessings and quiet windows.")
                        .font(CaveTypography.body(14))
                        .foregroundStyle(CavePalette.cream.opacity(0.85))

                    let insight = store.hexRadar()
                    CavePanel {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Insight")
                                .font(CaveTypography.title(16))
                                .foregroundStyle(CavePalette.gold)
                            if let top = insight.topTag {
                                Text("Top hex: \(top.title)")
                                    .font(CaveTypography.body(15))
                                    .foregroundStyle(CavePalette.cream)
                                Text(top.detail)
                                    .font(CaveTypography.caption())
                                    .foregroundStyle(CavePalette.cream.opacity(0.75))
                            } else {
                                Text("No hex tags yet.")
                                    .font(CaveTypography.body(15))
                                    .foregroundStyle(CavePalette.cream)
                            }
                            if let peak = insight.peakHour {
                                Text(String(format: "Peak hex hour: %02d:00", peak))
                                    .font(CaveTypography.caption())
                                    .foregroundStyle(CavePalette.cream.opacity(0.8))
                            }
                            Text(insight.quietWindow)
                                .font(CaveTypography.caption())
                                .foregroundStyle(CavePalette.cream.opacity(0.8))
                            if let gem = insight.suggestedGem {
                                HStack {
                                    Image(gem.assetName)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 40, height: 40)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    Text("Lean into \(gem.displayName) lines next rite.")
                                        .font(CaveTypography.body(14))
                                        .foregroundStyle(CavePalette.cream)
                                }
                            }
                        }
                    }

                    Text("Recent ledger")
                        .font(CaveTypography.title(16))
                        .foregroundStyle(CavePalette.cream)

                    if store.hexLog.isEmpty {
                        CavePanel {
                            Text("Fail a chamber and tag the hex to fill this radar.")
                                .font(CaveTypography.body(14))
                                .foregroundStyle(CavePalette.cream.opacity(0.85))
                        }
                    } else {
                        ForEach(store.hexLog.prefix(12)) { entry in
                            CavePanel {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(entry.tag.title)
                                            .font(CaveTypography.title(15))
                                            .foregroundStyle(CavePalette.gold)
                                        Text("Chamber \(entry.chamberId) · \(String(format: "%02d:00", entry.hour))")
                                            .font(CaveTypography.caption())
                                            .foregroundStyle(CavePalette.cream.opacity(0.7))
                                    }
                                    Spacer()
                                }
                            }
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
        .navigationTitle("Hex Radar")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

struct HexTagPicker: View {
    var onPick: (HexTag) -> Void

    var body: some View {
        CavePanel {
            VStack(alignment: .leading, spacing: 10) {
                Text("Tag the Hex")
                    .font(CaveTypography.title(18))
                    .foregroundStyle(CavePalette.gold)
                Text("What broke the rite? This feeds Hex Radar.")
                    .font(CaveTypography.caption())
                    .foregroundStyle(CavePalette.cream.opacity(0.8))
                ForEach(HexTag.allCases) { tag in
                    Button {
                        onPick(tag)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tag.title)
                                .font(CaveTypography.title(14))
                            Text(tag.detail)
                                .font(CaveTypography.caption(11))
                        }
                        .foregroundStyle(CavePalette.cream)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(CavePalette.void.opacity(0.4))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 20)
    }
}
