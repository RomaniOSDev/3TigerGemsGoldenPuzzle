//
//  CaveMetrics.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import CoreGraphics

enum CaveMetrics {
    static let screenPadding: CGFloat = 20
    static let panelRadius: CGFloat = 18
    static let buttonHeight: CGFloat = 56
    static let boardGap: CGFloat = 3
    static let tabClearance: CGFloat = 24
}

import SwiftUI

extension View {
    func clearScrollBackground() -> some View {
        scrollContentBackground(.hidden)
            .background(Color.clear)
    }

    func transparentScreenChrome() -> some View {
        background(Color.clear)
    }
}
