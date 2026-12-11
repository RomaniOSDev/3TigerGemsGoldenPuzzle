//
//  StoryCopy.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation

struct StoryPage: Identifiable {
    let id: Int
    let title: String
    let body: String
    let imageName: String
}

enum StoryCopy {
    static let pages: [StoryPage] = [
        StoryPage(
            id: 0,
            title: "The Vault Vein",
            body: "Under purple stone and gold ore, a living vault waits. The Tiger Mage keeps the rite — not a random spin, but a planned unbinding of cursed relics.",
            imageName: "story_cave"
        ),
        StoryPage(
            id: 1,
            title: "The Hex Intruder",
            body: "A Blue Skeleton Cat slipped the wards, hexed the chests, and scattered gems into a labyrinth. Every chain is a ledger mark of that curse.",
            imageName: "story_intruder"
        ),
        StoryPage(
            id: 2,
            title: "The Matching Pact",
            body: "Align relics into shining rows to lift seals. Fireballs, Golden Tigers, and Chest rites are forged by shape — skill, not luck wheels.",
            imageName: "story_pact"
        ),
        StoryPage(
            id: 3,
            title: "Seal the Chamber",
            body: "After each clear, seal blessings for the next cave. Tag hex pressure when a rite fails. The Vault Brief carries yesterday’s seal into today’s quiet window.",
            imageName: "story_quest"
        )
    ]
}
