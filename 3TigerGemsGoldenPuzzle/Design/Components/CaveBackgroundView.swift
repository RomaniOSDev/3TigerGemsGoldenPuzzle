//
//  CaveBackgroundView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct CaveBackgroundView: View {
    var body: some View {
        // The color defines the size; the image only decorates it, so the
        // background can never grow wider than the screen.
        CavePalette.void
            .overlay(
                Image("bg_rite_banner")
                    .resizable()
                    .scaledToFill()
            )
            .overlay(
                LinearGradient(
                    colors: [
                        CavePalette.void.opacity(0.55),
                        CavePalette.caveDeep.opacity(0.72),
                        CavePalette.purpleShadow.opacity(0.8)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .clipped()
            .ignoresSafeArea()
    }
}

/// Image that fills whatever frame its container gives it, without affecting layout.
struct FillImage: View {
    let name: String

    var body: some View {
        Color.clear
            .overlay(
                Image(name)
                    .resizable()
                    .scaledToFill()
            )
            .clipped()
    }
}
