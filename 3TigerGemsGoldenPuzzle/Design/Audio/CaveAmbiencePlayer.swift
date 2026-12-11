//
//  CaveAmbiencePlayer.swift
//  3TigerGemsGoldenPuzzle
//
//  Created by Roman on 11/16/26.
//

import AVFoundation

/// Looping cave drone for the Ward ambience toggle. Uses the ambient session, so the mute switch silences it.
@MainActor
final class CaveAmbiencePlayer {
    static let shared = CaveAmbiencePlayer()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var buffer: AVAudioPCMBuffer?
    private var prepared = false
    private var scheduled = false

    private init() {}

    func setEnabled(_ enabled: Bool) {
        if enabled {
            start()
        } else {
            player.pause()
            engine.pause()
        }
    }

    private func start() {
        prepareIfNeeded()
        guard let buffer else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default)
            try session.setActive(true)
            if !engine.isRunning {
                try engine.start()
                scheduled = false
            }
            if !scheduled {
                player.scheduleBuffer(buffer, at: nil, options: .loops)
                scheduled = true
            }
            if !player.isPlaying {
                player.play()
            }
            player.volume = 0.55
        } catch {
            scheduled = false
        }
    }

    private func prepareIfNeeded() {
        guard !prepared else { return }
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 22_050, channels: 1) else { return }
        buffer = makeBuffer(format: format)
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        prepared = true
    }

    /// Eight seconds: a low vein drone, soft cave air, and a few water drips. The seam is crossfaded so the loop does not click.
    private func makeBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let sampleRate = format.sampleRate
        let seconds = 8.0
        let count = AVAudioFrameCount(sampleRate * seconds)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count),
              let channel = buffer.floatChannelData else { return nil }
        buffer.frameLength = count
        let samples = channel[0]

        var rng: UInt64 = 0xC0FFEE
        var wind: Float = 0
        let total = Int(count)
        for index in 0..<total {
            let time = Double(index) / sampleRate
            let tremolo = 0.82 + 0.18 * sin(2 * .pi * 0.25 * time)
            let drone = sin(2 * .pi * 55 * time) * 0.16 * tremolo
            let overtone = sin(2 * .pi * 82.5 * time) * 0.05

            rng = rng &* 6364136223846793005 &+ 1
            let unit = Float(rng >> 40) / Float(1 << 24)
            wind = wind * 0.992 + (unit * 2 - 1) * 0.008

            var drip = 0.0
            for hit in [1.4, 3.6, 5.9, 7.2] {
                let delta = time - hit
                if delta >= 0, delta < 0.45 {
                    let envelope = exp(-delta * 9)
                    drip += sin(2 * .pi * (740 - delta * 180) * delta) * envelope * 0.12
                }
            }

            let mixed = Float(drone + overtone + drip) + wind * 3.2
            samples[index] = min(1, max(-1, mixed))
        }

        let fade = Int(sampleRate * 0.12)
        if fade > 0, fade < total {
            for index in 0..<fade {
                let weight = Float(index) / Float(fade)
                let tail = total - fade + index
                samples[tail] = samples[tail] * (1 - weight) + samples[index] * weight
            }
        }
        return buffer
    }
}
