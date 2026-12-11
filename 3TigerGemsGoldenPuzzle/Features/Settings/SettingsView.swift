//
//  SettingsView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import StoreKit
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: ProgressStore

    var body: some View {
        ZStack {
            CaveBackgroundView()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Ward")
                        .font(CaveTypography.display(28))
                        .foregroundStyle(CavePalette.gold)

                    CavePanel {
                        Toggle(isOn: Binding(
                            get: { store.hapticsEnabled },
                            set: { store.setHaptics($0) }
                        )) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Haptics")
                                    .font(CaveTypography.title(16))
                                    .foregroundStyle(CavePalette.cream)
                                Text("Pulse on strong rite matches.")
                                    .font(CaveTypography.caption())
                                    .foregroundStyle(CavePalette.cream.opacity(0.7))
                            }
                        }
                        .tint(CavePalette.gold)
                    }

                    CavePanel {
                        Toggle(isOn: Binding(
                            get: { store.soundEnabled },
                            set: { store.setSound($0) }
                        )) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Cave Ambience")
                                    .font(CaveTypography.title(16))
                                    .foregroundStyle(CavePalette.cream)
                                Text("A low cave drone with drips while the app is open.")
                                    .font(CaveTypography.caption())
                                    .foregroundStyle(CavePalette.cream.opacity(0.7))
                            }
                        }
                        .tint(CavePalette.gold)
                    }

                    CavePanel {
                        VStack(spacing: 2) {
                            legalRow(title: "Rate Us", symbol: "star.fill", action: rateApp)
                            legalRow(title: "Privacy", symbol: "hand.raised.fill") {
                                openLink(.privacy)
                            }
                            legalRow(title: "Terms", symbol: "doc.text.fill") {
                                openLink(.terms)
                            }
                        }
                    }

                    CavePanel {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("How the Rite Works")
                                .font(CaveTypography.title(16))
                                .foregroundStyle(CavePalette.gold)
                            Text("Swap neighbors into rows of 3+. Four forges a Fireball, five a Golden Tiger, L/T shapes a Chest. After a clear, Chamber Seal carries blessings. After a fail, tag Hex Ledger for Radar insights and tomorrow’s Vault Brief.")
                                .font(CaveTypography.body(14))
                                .foregroundStyle(CavePalette.cream.opacity(0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    NavigationLink {
                        HexRadarView()
                    } label: {
                        Text("Open Hex Radar")
                    }
                    .buttonStyle(GoldButtonStyle())
                }
                .padding(.horizontal, CaveMetrics.screenPadding)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .clearScrollBackground()
        }
        .transparentScreenChrome()
        .navigationTitle("Ward")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func legalRow(title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(CavePalette.gold)
                    .frame(width: 24)
                Text(title)
                    .font(CaveTypography.title(16))
                    .foregroundStyle(CavePalette.cream)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(CavePalette.gold.opacity(0.7))
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func openLink(_ link: AppLink) {
        if let url = URL(string: link.rawValue) {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
