import SwiftUI

enum SceneType: String, CaseIterable, Identifiable {
    case bubbleWrap
    case chips
    case oatmeal

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .bubbleWrap: return "气泡布"
        case .chips: return "薯片"
        case .oatmeal: return "燕麦片"
        }
    }

    var iconName: String {
        switch self {
        case .bubbleWrap: return "circle.hexagongrid"
        case .chips: return "circle.dashed"
        case .oatmeal: return "circle.grid.3x3"
        }
    }

    var tintColor: Color {
        switch self {
        case .bubbleWrap: return .cyan
        case .chips: return .orange
        case .oatmeal: return .brown
        }
    }
}
