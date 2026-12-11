//
//  ComboBannerView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/20/26.
//

import SwiftUI

struct ComboBanner: Identifiable, Equatable {
    let id: UUID
    let multiplier: Int

    var headline: String {
        switch multiplier {
        case 2: return "DOUBLE"
        case 3: return "TRIPLE"
        case 4: return "QUAD"
        case 5: return "FURY"
        case 6: return "BLAZE"
        default: return "STORM"
        }
    }

    var mark: String { "x\(multiplier)" }
}

struct ComboBannerView: View {
    let banner: ComboBanner?

    @State private var visible = false
    @State private var lift: CGFloat = 0
    @State private var spin: Double = -10
    @State private var shownID: UUID?

    var body: some View {
        ZStack {
            if let banner, visible {
                VStack(spacing: 2) {
                    Text(banner.mark)
                        .font(CaveTypography.display(banner.multiplier >= 4 ? 64 : 54))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [CavePalette.cream, CavePalette.gold, CavePalette.ember],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: CavePalette.gold.opacity(0.9), radius: 12, y: 2)
                        .shadow(color: CavePalette.ember.opacity(0.55), radius: 18, y: 0)

                    Text(banner.headline)
                        .font(CaveTypography.title(banner.multiplier >= 4 ? 26 : 22))
                        .tracking(3)
                        .foregroundStyle(CavePalette.cream)
                        .shadow(color: .black.opacity(0.7), radius: 3, y: 2)
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(CavePalette.void.opacity(0.45))
                        .overlay(
                            Capsule()
                                .stroke(
                                    LinearGradient(
                                        colors: [CavePalette.gold, CavePalette.ember.opacity(0.7)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    lineWidth: 1.5
                                )
                        )
                )
                .scaleEffect(visible ? 1 : 0.35)
                .rotationEffect(.degrees(spin))
                .offset(y: lift)
                .opacity(visible ? 1 : 0)
                .transition(.scale.combined(with: .opacity))
                .id(banner.id)
            }
        }
        .allowsHitTesting(false)
        .onChange(of: banner) { _, next in
            guard let next else {
                dismissBanner()
                return
            }
            present(next)
        }
        .onAppear {
            if let banner {
                present(banner)
            }
        }
    }

    private func present(_ banner: ComboBanner) {
        shownID = banner.id
        lift = 18
        spin = banner.multiplier % 2 == 0 ? -12 : 12
        visible = false

        withAnimation(.spring(response: 0.34, dampingFraction: 0.48)) {
            visible = true
            lift = -8
            spin = 0
        }


        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 420_000_000)
            guard shownID == banner.id else { return }
            withAnimation(.easeIn(duration: 0.28)) {
                lift = -42
                visible = false
            }
        }
    }

    private func dismissBanner() {
        withAnimation(.easeOut(duration: 0.15)) {
            visible = false
        }
    }
}
