import SwiftUI

struct ScenePickerView: View {
    @Binding var selection: SceneType

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(SceneType.allCases) { scene in
                    Button {
                        withAnimation(.spring(response: 0.35)) {
                            selection = scene
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: scene.iconName)
                                .font(.title2)
                            Text(scene.displayName)
                                .font(.caption2)
                        }
                        .frame(width: 64, height: 64)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(selection == scene ? scene.tintColor.opacity(0.3) : .ultraThinMaterial)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(selection == scene ? scene.tintColor : .clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(.ultraThinMaterial)
    }
}
