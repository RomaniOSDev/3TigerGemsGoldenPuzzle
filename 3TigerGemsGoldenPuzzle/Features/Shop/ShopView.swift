//
//  ShopView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct ShopView: View {
    @EnvironmentObject private var store: ProgressStore
    @State private var banner: String?

    var body: some View {
        ZStack {
            CaveBackgroundView()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Reliquary")
                            .font(CaveTypography.display(28))
                            .foregroundStyle(CavePalette.gold)
                        Spacer()
                        Label("\(store.gold)", systemImage: "bitcoinsign.circle.fill")
                            .font(CaveTypography.title(16))
                            .foregroundStyle(CavePalette.gold)
                    }

                    Text("Rite tools only — helpers for planned swaps, never prize wheels.")
                        .font(CaveTypography.body(14))
                        .foregroundStyle(CavePalette.cream.opacity(0.85))

                    if let banner {
                        Text(banner)
                            .font(CaveTypography.caption())
                            .foregroundStyle(CavePalette.gold)
                    }

                    Text("Rite Tools")
                        .font(CaveTypography.title(18))
                        .foregroundStyle(CavePalette.cream)

                    ForEach(BoosterKind.allCases) { kind in
                        CavePanel {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 10) {
                                    Image(kind.assetName)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 44, height: 44)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    Text(kind.title)
                                        .font(CaveTypography.title(17))
                                        .foregroundStyle(CavePalette.gold)
                                    Spacer()
                                    Text("Owned \(store.boosters[kind] ?? 0)")
                                        .font(CaveTypography.caption())
                                        .foregroundStyle(CavePalette.cream.opacity(0.75))
                                }
                                Text(kind.detail)
                                    .font(CaveTypography.body(14))
                                    .foregroundStyle(CavePalette.cream.opacity(0.9))
                                Text("+\(kind.packCount) for \(kind.goldPrice) gold")
                                    .font(CaveTypography.caption())
                                    .foregroundStyle(CavePalette.cream.opacity(0.7))
                                Button("Buy Pack") {
                                    if store.buyBooster(kind) {
                                        banner = "\(kind.title) pack added."
                                    } else {
                                        banner = "Not enough gold."
                                    }
                                }
                                .buttonStyle(GoldButtonStyle(enabled: store.gold >= kind.goldPrice))
                                .disabled(store.gold < kind.goldPrice)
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
        .navigationTitle("Reliquary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
