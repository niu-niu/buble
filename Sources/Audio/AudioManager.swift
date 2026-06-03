import AVFoundation
import UIKit

final class AudioManager {
    static let shared = AudioManager()

    private var players: [SoundType: AVAudioPlayer] = [:]
    private var isMuted = false

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
        preloadBuiltInSounds()
    }

    /// Preload sounds using Core Audio tone generation so the app has
    /// working audio out of the box with zero resource files.
    private func preloadBuiltInSounds() {
        players[.pop] = makeTonePlayer(frequency: 800, duration: 0.08, volume: 0.6)
        players[.crunch] = makeNoisePlayer(duration: 0.15, volume: 0.5)
        players[.crisp] = makeTonePlayer(frequency: 1200, duration: 0.05, volume: 0.4)
    }

    func play(_ sound: SoundType) {
        guard !isMuted, let player = players[sound] else { return }
        player.currentTime = 0
        player.play()
    }

    func setMuted(_ muted: Bool) {
        isMuted = muted
    }

    func toggleMute() -> Bool {
        isMuted.toggle()
        return isMuted
    }

    var muted: Bool { isMuted }

    // MARK: — Built-in tone generators

    private func makeTonePlayer(frequency: Double, duration: TimeInterval, volume: Float) -> AVAudioPlayer? {
        let sampleRate = 44100
        let totalSamples = Int(duration * Double(sampleRate))
        let envelopeSamples = min(totalSamples / 4, 2000)

        var samples = [Float](repeating: 0, count: totalSamples)
        for i in 0..<totalSamples {
            let t = Double(i) / Double(sampleRate)
            // Sine wave with decay envelope
            let decay: Double
            if i < envelopeSamples {
                decay = Double(i) / Double(envelopeSamples)
            } else {
                let remaining = totalSamples - i
                decay = remaining > 0 ? Double(remaining) / Double(envelopeSamples) : 0
            }
            samples[i] = Float(sin(2.0 * .pi * frequency * t) * decay * 0.8)
        }

        return player(from: samples, sampleRate: sampleRate, volume: volume)
    }

    private func makeNoisePlayer(duration: TimeInterval, volume: Float) -> AVAudioPlayer? {
        let sampleRate = 44100
        let totalSamples = Int(duration * Double(sampleRate))
        let envelopeSamples = min(totalSamples / 3, 3000)

        var samples = [Float](repeating: 0, count: totalSamples)
        for i in 0..<totalSamples {
            let decay: Double
            if i < envelopeSamples {
                decay = Double(i) / Double(envelopeSamples)
            } else {
                let remaining = totalSamples - i
                decay = remaining > 0 ? Double(remaining) / Double(envelopeSamples) : 0
            }
            samples[i] = Float.random(in: -1...1) * Float(decay) * 0.6
        }

        return player(from: samples, sampleRate: sampleRate, volume: volume)
    }

    private func player(from samples: [Float], sampleRate: Int, volume: Float) -> AVAudioPlayer? {
        let frameLength = samples.count
        let bytes = Data(bytes: samples, count: frameLength * MemoryLayout<Float>.size)

        guard let format = AVAudioFormat(commonFormat: .pcmFormatFloat32,
                                         sampleRate: Double(sampleRate),
                                         channels: 1,
                                         interleaved: false),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameLength))
        else { return nil }

        buffer.frameLength = AVAudioFrameCount(frameLength)
        let channelData = buffer.floatChannelData?[0]
        samples.withUnsafeBufferPointer { ptr in
            channelData?.assign(from: ptr.baseAddress!, count: frameLength)
        }

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("buble_\(UUID().uuidString).wav")
        guard let audioFile = try? AVAudioFile(forWriting: url,
                                                settings: format.settings,
                                                commonFormat: .pcmFormatFloat32,
                                                interleaved: false) else { return nil }

        try? audioFile.write(from: buffer)
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.volume = volume
        player?.prepareToPlay()
        return player
    }
}
