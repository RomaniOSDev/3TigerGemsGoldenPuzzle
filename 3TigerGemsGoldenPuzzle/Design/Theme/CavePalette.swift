//
//  CavePalette.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

enum CavePalette {
    static let void = Color(red: 0.07, green: 0.04, blue: 0.12)
    static let caveDeep = Color(red: 0.14, green: 0.08, blue: 0.22)
    static let purpleShadow = Color(red: 0.35, green: 0.16, blue: 0.48)
    static let violetMist = Color(red: 0.48, green: 0.28, blue: 0.72)
    static let gold = Color(red: 0.98, green: 0.78, blue: 0.28)
    static let goldDeep = Color(red: 0.82, green: 0.55, blue: 0.12)
    static let ember = Color(red: 1.0, green: 0.45, blue: 0.18)
    static let cream = Color(red: 1.0, green: 0.96, blue: 0.88)
    /// Dark engraved text on gold plates.
    static let ink = Color(red: 0.22, green: 0.11, blue: 0.04)
    static let panel = Color(red: 0.18, green: 0.10, blue: 0.28).opacity(0.88)
    static let danger = Color(red: 0.85, green: 0.22, blue: 0.28)

    static let boardSlot = Color.black.opacity(0.28)
    static let boardStroke = gold.opacity(0.55)

    static func gem(_ kind: GemKind) -> Color {
        switch kind {
        case .ruby: return Color(red: 0.92, green: 0.18, blue: 0.22)
        case .coin: return gold
        case .amulet: return Color(red: 0.72, green: 0.28, blue: 0.92)
        case .tigerMask: return Color(red: 0.95, green: 0.72, blue: 0.22)
        case .dogKing: return Color(red: 0.78, green: 0.55, blue: 0.28)
        case .blueBone: return Color(red: 0.35, green: 0.62, blue: 0.95)
        }
    }
}
