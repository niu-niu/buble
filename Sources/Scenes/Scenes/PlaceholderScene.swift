import SceneKit

/// Placeholder for future scenes (chips, oatmeal, etc.).
/// Displays a floating label saying the scene is coming soon.
final class PlaceholderScene: BreakableScene {
    private let sceneKitScene = SCNScene()
    private let type: SceneType
    private var textNodes: [SCNNode] = []

    var scene: SCNScene { sceneKitScene }

    init(type: SceneType) {
        self.type = type
        setupScene()
    }

    private func setupScene() {
        // Background
        sceneKitScene.background.contents = makeGradientImage(
            top: UIColor(red: 0.05, green: 0.05, blue: 0.12, alpha: 1),
            bottom: UIColor(red: 0.10, green: 0.10, blue: 0.25, alpha: 1)
        )

        // Camera
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(0, 0, 5)
        sceneKitScene.rootNode.addChildNode(cameraNode)

        // "Coming soon" text
        let text = SCNText(string: "\(type.displayName)\n即将推出", extrusionDepth: 0.3)
        text.firstMaterial?.diffuse.contents = UIColor.gray
        text.font = UIFont.systemFont(ofSize: 1.2, weight: .medium)
        text.alignmentMode = CATextLayerAlignmentMode.center.rawValue

        let textNode = SCNNode(geometry: text)
        textNode.position = SCNVector3(-2, 0, 0)
        sceneKitScene.rootNode.addChildNode(textNode)
        textNodes.append(textNode)
    }

    // MARK: - BreakableScene

    func handleTouchBegan(at point: CGPoint, in view: SCNView) {}
    func handleTouchMoved(at point: CGPoint, in view: SCNView) {}
    func handleTouchEnded(at point: CGPoint, in view: SCNView) -> InteractionResult {
        InteractionResult(broke: false, hapticPattern: nil, sound: nil)
    }
    func handleTouchCancelled() {}
    func reset() {}
}

