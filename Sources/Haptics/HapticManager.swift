import CoreHaptics
import UIKit

final class HapticManager {
    static let shared = HapticManager()

    private var engine: CHHapticEngine?
    private var continuousPlayer: CHHapticAdvancedPatternPlayer?

    private init() {
        prepare()
    }

    func prepare() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
            engine?.stoppedHandler = { [weak self] reason in
                self?.continuousPlayer = nil
                try? self?.engine?.start()
            }
            engine?.resetHandler = { [weak self] in
                self?.continuousPlayer = nil
                try? self?.engine?.start()
            }
        } catch {
            engine = nil
        }
    }

    func play(_ pattern: HapticPattern) {
        guard let engine else {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            return
        }
        do {
            let hapticPattern: CHHapticPattern
            switch pattern {
            case .pop:
                hapticPattern = try CHHapticPattern(events: [
                    CHHapticEvent(eventType: .hapticTransient,
                                  parameters: [
                                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)
                                  ],
                                  relativeTime: 0)
                ], parameters: [])

            case .crunch:
                var events = [CHHapticEvent]()
                for i in 0..<6 {
                    events.append(CHHapticEvent(
                        eventType: .hapticTransient,
                        parameters: [
                            CHHapticEventParameter(parameterID: .hapticIntensity, value: Float.random(in: 0.4...0.8)),
                            CHHapticEventParameter(parameterID: .hapticSharpness, value: Float.random(in: 0.3...0.7))
                        ],
                        relativeTime: TimeInterval(i) * 0.05 + Double.random(in: 0...0.02)
                    ))
                }
                hapticPattern = try CHHapticPattern(events: events, parameters: [])

            case .rumble(let progress):
                let intensity = 0.3 + Float(progress) * 0.4
                hapticPattern = try CHHapticPattern(events: [
                    CHHapticEvent(eventType: .hapticContinuous,
                                  parameters: [
                                    CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
                                  ],
                                  relativeTime: 0,
                                  duration: 0.1)
                ], parameters: [])
            }

            let player = try engine.makePlayer(with: hapticPattern)
            try player.start(atTime: 0)
        } catch {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }

    func stopContinuous() {
        guard let player = continuousPlayer else { return }
        do {
            try player.stop(atTime: 0)
        } catch {}
        continuousPlayer = nil
    }
}
