import SwiftUI
import SceneKit

struct ContentView: View {
    @State private var selectedScene: SceneType = .bubbleWrap
    @StateObject private var sceneManager = SceneManager()

    var body: some View {
        ZStack(alignment: .bottom) {
            SceneContainerView(sceneManager: sceneManager, sceneType: selectedScene)
                .ignoresSafeArea()

            VStack(spacing: 8) {
                Button {
                    sceneManager.reset(selectedScene)
                } label: {
                    Label("重置", systemImage: "arrow.counterclockwise")
                        .font(.caption)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(.ultraThinMaterial))
                }
                .buttonStyle(.plain)

                ScenePickerView(selection: $selectedScene)
            }
            .padding(.bottom, 20)
        }
        .statusBar(hidden: true)
    }
}

// MARK: - Scene Manager

final class SceneManager: ObservableObject {
    private var scenes: [SceneType: BreakableScene] = [:]

    func scene(for type: SceneType) -> BreakableScene {
        if let existing = scenes[type] { return existing }
        let new: BreakableScene
        switch type {
        case .bubbleWrap:
            new = BubbleWrapScene()
        case .chips, .oatmeal:
            new = PlaceholderScene(type: type)
        }
        scenes[type] = new
        return new
    }

    func reset(_ type: SceneType) {
        scenes[type]?.reset()
    }
}

// MARK: - SceneKit Container

struct SceneContainerView: UIViewRepresentable {
    let sceneManager: SceneManager
    let sceneType: SceneType

    func makeUIView(context: Context) -> TouchSCNView {
        let view = TouchSCNView()
        view.allowsCameraControl = false
        view.autoenablesDefaultLighting = false
        view.antialiasingMode = .multisampling4X
        view.backgroundColor = .black
        view.showsStatistics = false
        view.isMultipleTouchEnabled = false

        let scene = sceneManager.scene(for: sceneType)
        view.scene = scene.scene
        view.sceneDelegate = scene
        context.coordinator.currentType = sceneType

        return view
    }

    func updateUIView(_ view: TouchSCNView, context: Context) {
        guard context.coordinator.currentType != sceneType else { return }
        let scene = sceneManager.scene(for: sceneType)
        view.scene = scene.scene
        view.sceneDelegate = scene
        context.coordinator.currentType = sceneType
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        var currentType: SceneType?
    }
}
