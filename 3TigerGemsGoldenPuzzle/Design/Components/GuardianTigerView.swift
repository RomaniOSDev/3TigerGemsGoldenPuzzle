//
//  GuardianTigerView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

/// Tiger Mage portrait. Glows slowly at rest and jolts with a flash when `react` is true.
struct GuardianTigerView: View {
    var react: Bool
    var size: CGFloat = 120

    @State private var glow = false

    var body: some View {
        Image("guardian_tiger")
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [CavePalette.gold, CavePalette.goldDeep],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: max(2, size * 0.035)
                    )
            )
            .shadow(
                color: CavePalette.gold.opacity(react ? 0.9 : (glow ? 0.45 : 0.2)),
                radius: react ? 16 : (glow ? 10 : 5)
            )
            .scaleEffect(react ? 1.1 : 1)
            .rotationEffect(.degrees(react ? -4 : 0))
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: react)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                    glow = true
                }
            }
            .allowsHitTesting(false)
    }
}
