import SceneKit
import CoreHaptics

struct InteractionResult {
    let broke: Bool
    let hapticPattern: HapticPattern?
    let sound: SoundType?
}

enum HapticPattern {
    case pop
    case crunch
    case rumble(progress: Float)
}

enum SoundType {
    case pop
    case crunch
    case crisp
}

protocol BreakableScene: AnyObject {
    /// The SceneKit scene to display.
    var scene: SCNScene { get }

    /// Called when a touch begins on the SCNView.
    func handleTouchBegan(at point: CGPoint, in view: SCNView)

    /// Called when the touch moves.
    func handleTouchMoved(at point: CGPoint, in view: SCNView)

    /// Called when the touch ends. Return the interaction result.
    func handleTouchEnded(at point: CGPoint, in view: SCNView) -> InteractionResult

    /// Called when the touch is cancelled.
    func handleTouchCancelled()

    /// Reset the scene to its initial state.
    func reset()
}
