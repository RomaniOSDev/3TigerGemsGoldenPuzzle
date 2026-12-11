//
//  StoryView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct StoryView: View {
    var body: some View {
        ZStack {
            CaveBackgroundView()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Codex of the Vault")
                        .font(CaveTypography.display(30))
                        .foregroundStyle(CavePalette.gold)

                    Text("A rite of matching — seal, ledger, and quiet windows.")
                        .font(CaveTypography.body(15))
                        .foregroundStyle(CavePalette.cream.opacity(0.9))

                    ForEach(StoryCopy.pages) { page in
                        CavePanel {
                            VStack(alignment: .leading, spacing: 10) {
                                FillImage(name: page.imageName)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 170)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(CavePalette.gold.opacity(0.35), lineWidth: 1)
                                    )

                                Text(page.title)
                                    .font(CaveTypography.title(20))
                                    .foregroundStyle(CavePalette.gold)
                                Text(page.body)
                                    .font(CaveTypography.body(15))
                                    .foregroundStyle(CavePalette.cream.opacity(0.92))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }

                    HStack(spacing: 16) {
                        GuardianTigerView(react: false, size: 76)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Tiger Mage")
                                .font(CaveTypography.title(16))
                                .foregroundStyle(CavePalette.gold)
                            Text("Guardian of the vault vein. His crest flares when a strong match lands.")
                                .font(CaveTypography.caption())
                                .foregroundStyle(CavePalette.cream.opacity(0.85))
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, CaveMetrics.screenPadding)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .clearScrollBackground()
        }
        .transparentScreenChrome()
        .navigationTitle("Codex")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
