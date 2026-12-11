//
//  OnboardingView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/16/26.
//

import SwiftUI

struct OnboardingView: View {
    var onFinish: () -> Void

    @State private var page = 0

    private let pages: [Page] = [
        Page(
            title: "The Living Vault",
            body: "Under purple stone and gold ore, the Tiger Mage keeps a vault of cursed relics. Nothing here is a spin of chance.",
            imageName: "story_cave"
        ),
        Page(
            title: "Match the Relics",
            body: "Swap neighbors into rows of three or more. Four forges a Fireball, five a Golden Tiger, and an L or T shape opens a Chest.",
            imageName: "story_pact"
        ),
        Page(
            title: "Seal What You Learn",
            body: "After a clear, carry blessings into the next chamber. After a fail, tag the hex so tomorrow’s brief knows where the curse pressed.",
            imageName: "story_quest"
        )
    ]

    var body: some View {
        ZStack {
            CaveBackgroundView()

            VStack(spacing: 16) {
                HStack {
                    Spacer()
                    if page < pages.count - 1 {
                        Button("Skip", action: onFinish)
                            .font(CaveTypography.title(16))
                            .foregroundStyle(CavePalette.cream.opacity(0.9))
                    }
                }
                .frame(height: 28)

                VStack(spacing: 16) {
                    FillImage(name: pages[page].imageName)
                        .frame(maxWidth: .infinity)
                        .frame(height: 230)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(CavePalette.gold.opacity(0.4), lineWidth: 1)
                        )

                    Text(pages[page].title)
                        .font(CaveTypography.display(30))
                        .foregroundStyle(CavePalette.gold)
                        .shadow(color: .black.opacity(0.55), radius: 4, y: 2)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)

                    Text(pages[page].body)
                        .font(CaveTypography.body(16))
                        .foregroundStyle(CavePalette.cream.opacity(0.92))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .id(page)
                .gesture(pageDrag)

                Spacer(minLength: 0)

                HStack(spacing: 8) {
                    ForEach(pages.indices, id: \.self) { index in
                        Capsule()
                            .fill(index == page ? CavePalette.gold : CavePalette.cream.opacity(0.35))
                            .frame(width: index == page ? 22 : 8, height: 8)
                    }
                }

                Button(page == pages.count - 1 ? "Enter the Vault" : "Continue") {
                    advance()
                }
                .buttonStyle(GoldButtonStyle())
            }
            .padding(.horizontal, CaveMetrics.screenPadding)
            .padding(.top, 12)
            .padding(.bottom, 24)
            .animation(.easeInOut(duration: 0.25), value: page)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .transparentScreenChrome()
    }

    private var pageDrag: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                if value.translation.width < -40 {
                    advance()
                } else if value.translation.width > 40, page > 0 {
                    page -= 1
                }
            }
    }

    private func advance() {
        if page < pages.count - 1 {
            page += 1
        } else {
            onFinish()
        }
    }

    private struct Page {
        let title: String
        let body: String
        let imageName: String
    }
}
