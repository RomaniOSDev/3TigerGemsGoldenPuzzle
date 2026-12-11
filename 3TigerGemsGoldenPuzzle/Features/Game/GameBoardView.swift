//
//  GameBoardView.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import SwiftUI

struct GameBoardView: View {
    @ObservedObject var session: GameSession

    var body: some View {
        GeometryReader { geo in
            let size = session.level.boardSize
            let gap = CaveMetrics.boardGap
            let pad: CGFloat = 8
            let cell = min(
                (geo.size.width - pad * 2 - gap * CGFloat(size - 1)) / CGFloat(size),
                (geo.size.height - pad * 2 - gap * CGFloat(size - 1)) / CGFloat(size)
            )

            ZStack {
                VStack(spacing: gap) {
                    ForEach(0..<size, id: \.self) { row in
                        HStack(spacing: gap) {
                            ForEach(0..<size, id: \.self) { col in
                                let coord = BoardCoord(row: row, col: col)
                                cellView(coord: coord, side: cell)
                            }
                        }
                    }
                }
                .padding(pad)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(CavePalette.boardSlot)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(CavePalette.boardStroke, lineWidth: 2)
                        )
                )

                MatchBurstView(
                    bursts: session.matchBursts,
                    boardSize: size,
                    cell: cell,
                    gap: gap
                )
                .padding(pad)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @ViewBuilder
    private func cellView(coord: BoardCoord, side: CGFloat) -> some View {
        let selected = session.selected == coord
        let highlighted = session.lastCleared.contains(coord)

        Button {
            session.tap(at: coord)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(CavePalette.void.opacity(0.35))
                    .frame(width: side, height: side)

                if let cell = session.board[coord.row][coord.col] {
                    TileArtView(cell: cell, selected: selected, highlighted: highlighted)
                        .frame(width: side, height: side)
                        .transition(
                            .asymmetric(
                                insertion: .scale(scale: 0.4).combined(with: .opacity),
                                removal: .scale(scale: 1.4).combined(with: .opacity)
                            )
                        )
                }
            }
            .frame(width: side, height: side)
        }
        .buttonStyle(.plain)
        .disabled(session.phase != .playing && session.boosterMode == .none)
    }
}
