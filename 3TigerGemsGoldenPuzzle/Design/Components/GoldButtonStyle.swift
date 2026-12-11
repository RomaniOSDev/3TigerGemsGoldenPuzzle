//
//  GoldButtonStyle.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

/// Full-width gold plate button.
struct GoldButtonStyle: ButtonStyle {
    var enabled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(CaveTypography.title(18))
            .foregroundStyle(CavePalette.ink)
            .shadow(color: .white.opacity(0.35), radius: 0, y: 1)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 44)
            .frame(maxWidth: .infinity)
            .frame(height: CaveMetrics.buttonHeight)
            .background {
                // Plain resizable image: takes exactly the button frame.
                Image("btn_gold_plate")
                    .resizable()
            }
            .contentShape(Rectangle())
            .saturation(enabled ? 1 : 0.15)
            .opacity(enabled ? 1 : 0.6)
            .brightness(configuration.isPressed ? -0.06 : 0)
            .shadow(color: CavePalette.gold.opacity(configuration.isPressed ? 0.1 : 0.3), radius: configuration.isPressed ? 2 : 6, y: 2)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct CavePanel<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: CaveMetrics.panelRadius, style: .continuous)
                    .fill(CavePalette.panel)
                    .overlay(
                        RoundedRectangle(cornerRadius: CaveMetrics.panelRadius, style: .continuous)
                            .stroke(CavePalette.gold.opacity(0.35), lineWidth: 1.5)
                    )
            )
    }
}
