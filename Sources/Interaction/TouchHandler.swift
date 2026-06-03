import SceneKit

/// SCNView subclass that forwards touch events to a BreakableScene.
final class TouchSCNView: SCNView {
    weak var sceneDelegate: BreakableScene?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard let touch = touches.first else { return }
        sceneDelegate?.handleTouchBegan(at: touch.location(in: self), in: self)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        guard let touch = touches.first else { return }
        sceneDelegate?.handleTouchMoved(at: touch.location(in: self), in: self)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        guard let touch = touches.first else { return }
        let result = sceneDelegate?.handleTouchEnded(at: touch.location(in: self), in: self)
            ?? InteractionResult(broke: false, hapticPattern: nil, sound: nil)
        if result.broke {
            if let pattern = result.hapticPattern {
                HapticManager.shared.play(pattern)
            }
            if let sound = result.sound {
                AudioManager.shared.play(sound)
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        sceneDelegate?.handleTouchCancelled()
    }
}
