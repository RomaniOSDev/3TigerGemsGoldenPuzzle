//
//  ContentView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var store = ProgressStore.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var showBrief = false
    @State private var path = NavigationPath()

    var body: some View {
        Group {
            if store.didFinishOnboarding {
                home
            } else {
                OnboardingView(onFinish: store.finishOnboarding)
            }
        }
        .environmentObject(store)
        .preferredColorScheme(.dark)
        .onAppear {
            CaveAmbiencePlayer.shared.setEnabled(store.soundEnabled)
        }
        .onChange(of: store.soundEnabled) { _, enabled in
            CaveAmbiencePlayer.shared.setEnabled(enabled)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                CaveAmbiencePlayer.shared.setEnabled(store.soundEnabled)
            }
        }
    }

    private var home: some View {
        NavigationStack(path: $path) {
            ZStack {
                CaveBackgroundView()

                ScrollView {
                    VStack(spacing: 18) {
                        VStack(spacing: 10) {
                            GuardianTigerView(react: false, size: 132)
                                .padding(.bottom, 4)
                            Text("The Vault Awaits")
                                .font(CaveTypography.display(32))
                                .foregroundStyle(CavePalette.gold)
                                .shadow(color: .black.opacity(0.6), radius: 4, y: 2)
                                .multilineTextAlignment(.center)
                            Text("Seal blessings. Log hex pressure. Match relics with intent — never chance spins.")
                                .font(CaveTypography.body(15))
                                .foregroundStyle(CavePalette.cream.opacity(0.9))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 16)

                        HStack {
                            Label("\(store.gold) gold", systemImage: "bitcoinsign.circle.fill")
                            Spacer()
                            Label("Chamber \(min(store.unlockedLevel, LevelCatalog.all.count))", systemImage: "map.fill")
                        }
                        .font(CaveTypography.body(14))
                        .foregroundStyle(CavePalette.gold)
                        .padding(.horizontal, 4)

                        if !store.activeBlessings.isEmpty {
                            CavePanel {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Carried Seal")
                                        .font(CaveTypography.title(14))
                                        .foregroundStyle(CavePalette.gold)
                                    Text(store.activeBlessings.map(\.title).joined(separator: " · "))
                                        .font(CaveTypography.caption())
                                        .foregroundStyle(CavePalette.cream.opacity(0.85))
                                }
                            }
                        }

                        NavigationLink {
                            LevelSelectView()
                        } label: {
                            Text("Enter the Chambers")
                        }
                        .buttonStyle(GoldButtonStyle())

                        NavigationLink {
                            HexRadarView()
                        } label: {
                            Text("Hex Radar")
                        }
                        .buttonStyle(GoldButtonStyle())

                        NavigationLink {
                            StoryView()
                        } label: {
                            Text("Codex")
                        }
                        .buttonStyle(GoldButtonStyle())

                        NavigationLink {
                            ShopView()
                        } label: {
                            Text("Reliquary")
                        }
                        .buttonStyle(GoldButtonStyle())

                        NavigationLink {
                            SettingsView()
                        } label: {
                            Text("Ward")
                        }
                        .buttonStyle(GoldButtonStyle())

                        CavePanel {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Relic Skins")
                                    .font(CaveTypography.title(16))
                                    .foregroundStyle(CavePalette.gold)
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                    ForEach(GemKind.allCases) { gem in
                                        VStack(spacing: 6) {
                                            Image(gem.assetName)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 56, height: 56)
                                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                        .stroke(CavePalette.gold.opacity(0.45), lineWidth: 1)
                                                )
                                            Text(gem.displayName)
                                                .font(CaveTypography.caption(11))
                                                .foregroundStyle(CavePalette.cream.opacity(0.85))
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.7)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, CaveMetrics.screenPadding)
                    .padding(.bottom, 36)
                }
                .clearScrollBackground()

                if showBrief {
                    Color.black.opacity(0.55).ignoresSafeArea()
                    VaultBriefCard(
                        brief: store.vaultBrief(),
                        onDismiss: {
                            store.markBriefSeen()
                            showBrief = false
                        },
                        onOpenRadar: {
                            store.markBriefSeen()
                            showBrief = false
                            path.append("radar")
                        }
                    )
                    .padding(.horizontal, 20)
                }
            }
            .transparentScreenChrome()
            .navigationDestination(for: String.self) { value in
                if value == "radar" {
                    HexRadarView()
                }
            }
            .onAppear {
                if store.showVaultBrief {
                    showBrief = true
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
