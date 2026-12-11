//
//  ProgressStore.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/15/26.
//

import Foundation
import Combine

@MainActor
final class ProgressStore: ObservableObject {
    static let shared = ProgressStore()

    @Published private(set) var unlockedLevel: Int
    @Published private(set) var gold: Int
    @Published private(set) var stars: [Int: Int]
    @Published private(set) var boosters: [BoosterKind: Int]
    @Published private(set) var activeBlessings: [RiteBlessing]
    @Published private(set) var lastSeal: ChamberSealRecord?
    @Published private(set) var hexLog: [HexLogEntry]
    @Published private(set) var pendingSealLevel: LevelDefinition?
    @Published var soundEnabled: Bool
    @Published var hapticsEnabled: Bool
    @Published var showVaultBrief: Bool
    @Published private(set) var didFinishOnboarding: Bool

    private let defaults = UserDefaults.standard
    private enum Key {
        static let unlocked = "rite.unlockedLevel"
        static let gold = "rite.gold"
        static let stars = "rite.stars"
        static let boosters = "rite.boosters"
        static let blessings = "rite.activeBlessings"
        static let lastSeal = "rite.lastSeal"
        static let hexLog = "rite.hexLog"
        static let sound = "rite.sound"
        static let haptics = "rite.haptics"
        static let briefSeenDay = "rite.briefSeenDay"
        static let onboarding = "rite.onboardingDone"
        // migrate from older keys once
        static let legacyUnlocked = "cave.unlockedLevel"
        static let legacyGold = "cave.gold"
        static let legacyStars = "cave.stars"
    }

    private init() {
        if defaults.object(forKey: Key.unlocked) == nil, defaults.object(forKey: Key.legacyUnlocked) != nil {
            unlockedLevel = max(1, defaults.integer(forKey: Key.legacyUnlocked))
            gold = defaults.object(forKey: Key.legacyGold) == nil ? 200 : defaults.integer(forKey: Key.legacyGold)
        } else {
            unlockedLevel = max(1, defaults.integer(forKey: Key.unlocked) == 0 ? 1 : defaults.integer(forKey: Key.unlocked))
            gold = defaults.object(forKey: Key.gold) == nil ? 220 : defaults.integer(forKey: Key.gold)
        }

        var loadedStars: [Int: Int] = [:]
        if let data = defaults.data(forKey: Key.stars),
           let decoded = try? JSONDecoder().decode([Int: Int].self, from: data) {
            loadedStars = decoded
        }
        // Stars saved under the older keys were not carried over; keep the best of both.
        if let data = defaults.data(forKey: Key.legacyStars),
           let legacy = try? JSONDecoder().decode([Int: Int].self, from: data) {
            loadedStars.merge(legacy) { max($0, $1) }
        }
        stars = loadedStars

        if let data = defaults.data(forKey: Key.boosters),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            var map: [BoosterKind: Int] = [:]
            for kind in BoosterKind.allCases {
                map[kind] = decoded[kind.rawValue] ?? 1
            }
            boosters = map
        } else {
            boosters = Dictionary(uniqueKeysWithValues: BoosterKind.allCases.map { ($0, 1) })
        }

        let loadedBlessings: [RiteBlessing]
        if let data = defaults.data(forKey: Key.blessings),
           let decoded = try? JSONDecoder().decode([RiteBlessing].self, from: data) {
            loadedBlessings = decoded
        } else {
            loadedBlessings = []
        }
        activeBlessings = loadedBlessings

        let loadedSeal: ChamberSealRecord?
        if let data = defaults.data(forKey: Key.lastSeal),
           let decoded = try? JSONDecoder().decode(ChamberSealRecord.self, from: data) {
            loadedSeal = decoded
        } else {
            loadedSeal = nil
        }
        lastSeal = loadedSeal

        if let data = defaults.data(forKey: Key.hexLog),
           let decoded = try? JSONDecoder().decode([HexLogEntry].self, from: data) {
            hexLog = decoded
        } else {
            hexLog = []
        }

        soundEnabled = defaults.object(forKey: Key.sound) as? Bool ?? true
        hapticsEnabled = defaults.object(forKey: Key.haptics) as? Bool ?? true
        didFinishOnboarding = defaults.bool(forKey: Key.onboarding)
        pendingSealLevel = nil

        let day = Self.dayStamp(Date())
        let seen = defaults.string(forKey: Key.briefSeenDay)
        showVaultBrief = (loadedSeal != nil || !loadedBlessings.isEmpty) && seen != day
    }

    func isUnlocked(_ levelId: Int) -> Bool {
        levelId <= unlockedLevel
    }

    func markBriefSeen() {
        defaults.set(Self.dayStamp(Date()), forKey: Key.briefSeenDay)
        showVaultBrief = false
    }

    func vaultBrief() -> VaultBrief {
        let insight = hexRadar()
        return VaultBrief(
            blessings: activeBlessings,
            suggestedGem: insight.suggestedGem,
            quietHint: insight.quietWindow,
            fromChamberId: lastSeal?.chamberId
        )
    }

    func complete(level: LevelDefinition, score: Int, movesLeft: Int) {
        let starCount: Int
        if movesLeft >= 8 { starCount = 3 }
        else if movesLeft >= 3 { starCount = 2 }
        else { starCount = 1 }

        let previous = stars[level.id] ?? 0
        if starCount > previous {
            stars[level.id] = starCount
        }

        if level.id >= unlockedLevel, level.id < LevelCatalog.all.count {
            unlockedLevel = level.id + 1
        } else if level.id >= unlockedLevel {
            unlockedLevel = level.id
        }

        gold += level.rewardGold + (starCount * 10)
        // Blessings are consumed when a chamber starts; seal comes next.
        pendingSealLevel = level
        persist()
    }

    func sealChamber(blessings: [RiteBlessing], residueNote: String) {
        let chosen = Array(blessings.prefix(3))
        activeBlessings = chosen
        let record = ChamberSealRecord(
            chamberId: pendingSealLevel?.id ?? lastSeal?.chamberId ?? 1,
            blessings: chosen,
            residueNote: residueNote,
            sealedAt: Date()
        )
        lastSeal = record
        pendingSealLevel = nil
        showVaultBrief = true
        persist()
    }

    func consumeBlessingsForRun() -> [RiteBlessing] {
        let current = activeBlessings
        activeBlessings = []
        persist()
        return current
    }

    func peekBlessings() -> [RiteBlessing] {
        activeBlessings
    }

    func logHex(_ tag: HexTag, chamberId: Int) {
        hexLog.insert(HexLogEntry(tag: tag, chamberId: chamberId), at: 0)
        if hexLog.count > 80 {
            hexLog = Array(hexLog.prefix(80))
        }
        persist()
    }

    func hexRadar() -> HexRadarInsight {
        guard !hexLog.isEmpty else {
            return HexRadarInsight(
                topTag: nil,
                peakHour: nil,
                quietWindow: "No hex pressure logged yet. Seal a chamber to begin the ledger.",
                suggestedGem: .ruby
            )
        }

        var counts: [HexTag: Int] = [:]
        var hours: [Int: Int] = [:]
        for entry in hexLog {
            counts[entry.tag, default: 0] += 1
            hours[entry.hour, default: 0] += 1
        }
        let top = counts.max(by: { $0.value < $1.value })?.key
        let peak = hours.max(by: { $0.value < $1.value })?.key
        let quiet = quietWindow(around: peak)
        let gem: GemKind
        switch top {
        case .boneDrought: gem = .blueBone
        case .chainBind: gem = .coin
        case .emberFade: gem = .amulet
        case .catLaugh: gem = .tigerMask
        case .vaultEcho: gem = .dogKing
        case .none: gem = .ruby
        }

        return HexRadarInsight(
            topTag: top,
            peakHour: peak,
            quietWindow: quiet,
            suggestedGem: gem
        )
    }

    func buyBooster(_ kind: BoosterKind) -> Bool {
        guard gold >= kind.goldPrice else { return false }
        gold -= kind.goldPrice
        boosters[kind, default: 0] += kind.packCount
        persist()
        return true
    }

    func consumeBooster(_ kind: BoosterKind) -> Bool {
        guard (boosters[kind] ?? 0) > 0 else { return false }
        boosters[kind, default: 0] -= 1
        persist()
        return true
    }

    func setSound(_ value: Bool) {
        soundEnabled = value
        defaults.set(value, forKey: Key.sound)
    }

    func setHaptics(_ value: Bool) {
        hapticsEnabled = value
        defaults.set(value, forKey: Key.haptics)
    }

    func finishOnboarding() {
        didFinishOnboarding = true
        defaults.set(true, forKey: Key.onboarding)
    }

    private func quietWindow(around peak: Int?) -> String {
        guard let peak else {
            return "Log hex tags after tough rites to map a quiet window."
        }
        let start = (peak + 4) % 24
        let end = (peak + 7) % 24
        return String(format: "Quiet window often near %02d:00–%02d:00 after peak hex hour %02d:00.", start, end, peak)
    }

    private static func dayStamp(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar.current
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    private func persist() {
        defaults.set(unlockedLevel, forKey: Key.unlocked)
        defaults.set(gold, forKey: Key.gold)
        if let starsData = try? JSONEncoder().encode(stars) {
            defaults.set(starsData, forKey: Key.stars)
        }
        let raw = Dictionary(uniqueKeysWithValues: boosters.map { ($0.key.rawValue, $0.value) })
        if let boosterData = try? JSONEncoder().encode(raw) {
            defaults.set(boosterData, forKey: Key.boosters)
        }
        if let blessData = try? JSONEncoder().encode(activeBlessings) {
            defaults.set(blessData, forKey: Key.blessings)
        }
        if let seal = lastSeal, let sealData = try? JSONEncoder().encode(seal) {
            defaults.set(sealData, forKey: Key.lastSeal)
        }
        if let hexData = try? JSONEncoder().encode(hexLog) {
            defaults.set(hexData, forKey: Key.hexLog)
        }
    }
}
