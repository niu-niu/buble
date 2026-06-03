import SceneKit

final class BubbleWrapScene: BreakableScene {
    private let sceneKitScene = SCNScene()
    private var bubbleNodes: [[SCNNode]] = []
    private var poppedStates: Set<String> = []
    private var activeTouchNode: SCNNode?

    private weak var activeTextNode: SCNNode?

    private let rows = 12
    private let cols = 8
    private let bubbleRadius: Float = 0.18
    private let spacing: Float = 0.5

    var scene: SCNScene { sceneKitScene }

    init() {
        setupEnvironment()
        buildBubbleGrid()
    }

    // MARK: - Scene Setup

    private func setupEnvironment() {
        // Gradient background
        sceneKitScene.background.contents = makeGradientImage(
            top: UIColor(red: 0.05, green: 0.05, blue: 0.12, alpha: 1),
            bottom: UIColor(red: 0.10, green: 0.10, blue: 0.25, alpha: 1)
        )

        // Camera
        let camera = SCNCamera()
        camera.zNear = 0.1
        camera.zFar = 100
        camera.fieldOfView = 50

        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 1.5, 5.5)
        cameraNode.look(at: SCNVector3(0, 0.3, 0))
        sceneKitScene.rootNode.addChildNode(cameraNode)

        // Lighting — key light
        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .directional
        key.light?.castsShadow = true
        key.light?.color = UIColor(white: 0.9, alpha: 1)
        key.light?.shadowColor = UIColor.black.withAlphaComponent(0.3)
        key.position = SCNVector3(3, 5, 4)
        key.look(at: SCNVector3(0, 0, 0))
        sceneKitScene.rootNode.addChildNode(key)

        // Fill light
        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .directional
        fill.light?.color = UIColor(white: 0.3, alpha: 1)
        fill.position = SCNVector3(-3, 1, 3)
        fill.look(at: SCNVector3(0, 0, 0))
        sceneKitScene.rootNode.addChildNode(fill)

        // Ambient
        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.color = UIColor(white: 0.15, alpha: 1)
        sceneKitScene.rootNode.addChildNode(ambient)

        // Backing board
        let board = SCNPlane(width: CGFloat(cols) * 0.52, height: CGFloat(rows) * 0.52)
        board.firstMaterial?.diffuse.contents = UIColor(white: 0.92, alpha: 1)
        board.firstMaterial?.roughness.contents = 0.8
        board.firstMaterial?.isDoubleSided = true

        let boardNode = SCNNode(geometry: board)
        boardNode.position = SCNVector3(0, 0.3, -0.5)
        boardNode.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0)
        sceneKitScene.rootNode.addChildNode(boardNode)
    }

    private func buildBubbleGrid() {
        let startX = -Float(cols - 1) * spacing / 2
        let startY = Float(rows - 1) * spacing / 2

        // Slight randomization seed
        var rng = SeededRandom(seed: 42)

        for row in 0..<rows {
            var rowNodes: [SCNNode] = []
            for col in 0..<cols {
                // Vary radius slightly for organic feel
                let radius = bubbleRadius * (0.85 + rng.next() * 0.3)
                let bubble = SCNSphere(radius: CGFloat(radius))
                bubble.segmentCount = 24

                // PBR material
                let mat = SCNMaterial()
                mat.lightingModel = .physicallyBased
                mat.diffuse.contents = UIColor(red: 0.6 + rng.next() * 0.15,
                                               green: 0.7 + rng.next() * 0.15,
                                               blue: 0.95 + rng.next() * 0.05,
                                               alpha: 0.7)
                mat.roughness.contents = 0.15
                mat.metalness.contents = 0.05
                mat.transparency = 0.7
                mat.isDoubleSided = true
                bubble.materials = [mat]

                let node = SCNNode(geometry: bubble)
                // Jitter position slightly
                let jx = (rng.next() - 0.5) * 0.08
                let jy = (rng.next() - 0.5) * 0.08
                node.position = SCNVector3(
                    startX + Float(col) * spacing + jx,
                    startY - Float(row) * spacing + jy,
                    0.1 + rng.next() * 0.05
                )
                // Random rotation for specular variety
                node.eulerAngles = SCNVector3(rng.next() * 0.5, rng.next() * 0.5, 0)
                node.name = "b_\(row)_\(col)"

                sceneKitScene.rootNode.addChildNode(node)
                rowNodes.append(node)
            }
            bubbleNodes.append(rowNodes)
        }
    }

    // MARK: - BreakableScene

    func handleTouchBegan(at point: CGPoint, in view: SCNView) {
        guard let node = hitBubble(at: point, in: view),
              let name = node.name,
              !poppedStates.contains(name) else { return }

        activeTouchNode = node

        // Squish animation
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.08
        node.scale = SCNVector3(0.88, 0.88, 0.88)
        node.position.z += 0.08
        // Darken material
        if let mat = node.geometry?.materials.first {
            mat.diffuse.contents = UIColor(red: 0.3, green: 0.4, blue: 0.7, alpha: 0.9)
        }
        SCNTransaction.commit()
    }

    func handleTouchMoved(at point: CGPoint, in view: SCNView) {
        guard let node = activeTouchNode else { return }
        let hit = hitBubble(at: point, in: view)
        if hit != node {
            // Finger moved off bubble — revert squish
            revertSquish(node)
            activeTouchNode = nil
        }
    }

    func handleTouchEnded(at point: CGPoint, in view: SCNView) -> InteractionResult {
        guard let node = activeTouchNode,
              let name = node.name,
              !poppedStates.contains(name) else {
            activeTouchNode = nil
            return InteractionResult(broke: false, hapticPattern: nil, sound: nil)
        }

        // Double-check the finger is still on this bubble
        let hit = hitBubble(at: point, in: view)
        guard hit == node else {
            revertSquish(node)
            activeTouchNode = nil
            return InteractionResult(broke: false, hapticPattern: nil, sound: nil)
        }

        poppedStates.insert(name)
        animatePop(node)
        activeTouchNode = nil

        // Check if all popped
        if poppedStates.count >= rows * cols {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.showAllPoppedLabel(in: view)
            }
        }

        return InteractionResult(broke: true, hapticPattern: .pop, sound: .pop)
    }

    func handleTouchCancelled() {
        if let node = activeTouchNode {
            revertSquish(node)
        }
        activeTouchNode = nil
    }

    func reset() {
        poppedStates.removeAll()
        activeTouchNode = nil
        activeTextNode?.removeFromParentNode()
        activeTextNode = nil

        for row in bubbleNodes {
            for node in row {
                node.scale = SCNVector3(1, 1, 1)
                node.opacity = 1.0
                node.position.z = node.position.z > 0.5 ? 0.1 : node.position.z
                if let mat = node.geometry?.materials.first {
                    mat.diffuse.contents = UIColor(red: 0.6, green: 0.7, blue: 0.95, alpha: 0.7)
                }
            }
        }
    }

    // MARK: - Private Helpers

    private func hitBubble(at point: CGPoint, in view: SCNView) -> SCNNode? {
        let options: [SCNHitTestOption: Any] = [
            .searchMode: SCNHitTestSearchMode.all.rawValue,
            .boundingBoxOnly: false
        ]
        return view.hitTest(point, options: options)
            .first(where: {
                $0.node.name?.hasPrefix("b_") == true &&
                !poppedStates.contains($0.node.name ?? "")
            })?.node
    }

    private func animatePop(_ node: SCNNode) {
        // Pop animation: stretch → shrink to nothing
        let stretch = SCNAction.scale(to: 1.25, duration: 0.04)
        stretch.timingMode = .easeOut

        let pop = SCNAction.scale(to: 0.01, duration: 0.1)
        pop.timingMode = .easeIn

        let fade = SCNAction.fadeOut(duration: 0.08)

        let group = SCNAction.group([
            SCNAction.sequence([stretch, pop]),
            fade
        ])

        node.runAction(group) {
            // Add small debris particles at pop position
            let particles = SCNParticleSystem()
            particles.birthRate = 80
            particles.loops = false
            particles.emissionDuration = 0.05
            particles.particleLifeSpan = 0.4
            particles.particleLifeSpanVariation = 0.1
            particles.speedFactor = 0.5
            particles.particleVelocity = 0.8
            particles.particleAngularVelocity = 4
            particles.spreadingAngle = 30
            particles.particleSize = 0.03
            particles.particleSizeVariation = 0.02
            particles.stretchFactor = 0.0
            particles.isAffectedByGravity = true
            particles.particleColor = UIColor(white: 0.8, alpha: 0.6)
            particles.particleColorVariation = SCNVector4(0.3, 0.2, 0.1, 0.3)
            particles.blendMode = .additive
            particles.emitterShape = SCNSphere(radius: 0.02)

            let particleNode = SCNNode()
            particleNode.position = node.position
            particleNode.position.z += 0.05
            self.sceneKitScene.rootNode.addChildNode(particleNode)
            particleNode.addParticleSystem(particles)

            // Remove particle node after particles finish
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                particleNode.removeFromParentNode()
            }
        }
    }

    private func revertSquish(_ node: SCNNode) {
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.12
        node.scale = SCNVector3(1, 1, 1)
        node.position.z -= 0.08
        if let mat = node.geometry?.materials.first {
            mat.diffuse.contents = UIColor(red: 0.6, green: 0.7, blue: 0.95, alpha: 0.7)
        }
        SCNTransaction.commit()
    }

    private func showAllPoppedLabel(in view: SCNView) {
        let text = SCNText(string: "✅ 全部按破！点重置继续", extrusionDepth: 0.5)
        text.firstMaterial?.diffuse.contents = UIColor.white
        text.font = UIFont.systemFont(ofSize: 1.5)
        text.alignmentMode = CATextLayerAlignmentMode.center.rawValue

        let textNode = SCNNode(geometry: text)
        textNode.position = SCNVector3(-2.5, 0, 0.5)
        sceneKitScene.rootNode.addChildNode(textNode)
        activeTextNode = textNode

        // Float up and fade
        let up = SCNAction.moveBy(x: 0, y: 0.5, z: 0, duration: 1.5)
        let fade = SCNAction.fadeOut(duration: 1.5)
        let seq = SCNAction.group([up, fade])
        textNode.runAction(seq) { [weak self] in
            guard self?.activeTextNode == textNode else { return }
            textNode.removeFromParentNode()
            self?.activeTextNode = nil
        }
    }
}

// MARK: - Simple seeded RNG for deterministic bubble variation

private struct SeededRandom {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> Float {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        let x = (state >> 32) as UInt32
        return Float(x) / Float(UInt32.max)
    }
}

