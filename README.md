# Buble — 3D 解压 App

利用 TrueDepth + Core Haptics 实现的拟真按压破碎解压 App。按压屏幕中的气泡布、薯片、燕麦片等场景，通过 3D 动画、震动反馈和音效获得解压体验。

## 项目结构

```
Buble/
├── Sources/
│   ├── App/
│   │   ├── BubleApp.swift          # App 入口，初始化引擎
│   │   ├── ContentView.swift       # 主视图，SceneKit 容器 + 场景管理
│   │   └── ScenePickerView.swift   # 场景选择器
│   ├── Scenes/
│   │   ├── SceneType.swift         # 场景枚举定义
│   │   ├── GradientHelper.swift    # 渐变色背景工具
│   │   └── Scenes/
│   │       ├── BubbleWrapScene.swift  # 气泡布场景（已完成）
│   │       └── PlaceholderScene.swift # 占位场景（待实现）
│   ├── Interaction/
│   │   ├── BreakableProtocol.swift  # 破碎协议、交互结果类型
│   │   └── TouchHandler.swift       # 触摸事件转发
│   ├── Haptics/
│   │   └── HapticManager.swift      # Core Haptics 引擎
│   └── Audio/
│       └── AudioManager.swift       # 程序化音效生成
├── Resources/
│   ├── Assets.xcassets/
│   └── Sounds/
├── project.yml                      # XcodeGen 项目配置
├── Makefile                         # 构建命令
├── Info.plist                       # App 配置
└── .github/workflows/ci.yml         # CI 配置
```

## 技术栈

| 技术 | 用途 |
|------|------|
| SwiftUI | UI 框架（场景选择器、状态管理） |
| SceneKit | 3D 渲染、物理模拟、粒子系统 |
| Core Haptics | 触觉反馈引擎（TrueDepth 震动） |
| AVFoundation | 程序化音效生成（无需资源文件） |
| XcodeGen | 项目文件生成 |

## 环境要求

- Xcode 15.4+
- iOS 16.0+
- 真机调试需要 iPhone XS 或更新机型（TrueDepth + Core Haptics）

## 快速开始

```bash
# 1. 生成 Xcode 项目
make project

# 2. 打开项目
make open

# 3. 编译
make build

# 4. 清理
make clean
```

## 架构说明

### 交互流程

```
触摸事件 → TouchSCNView (SCNView 子类)
              ↓
          BreakableScene 协议
              ↓
    ┌─────────┼─────────┐
    │         │         │
BubbleWrap  Chips   Oatmeal
(已完成)   (待实现)  (待实现)
              ↓
    HapticManager + AudioManager
    (震动反馈 + 音效)
```

### 场景管理

`SceneManager` 负责场景的懒加载和复用。每个场景类型只会创建一次实例，切换场景时不销毁。

### 触觉反馈

- **pop**: 短促的尖锐震动（气泡按破）
- **crunch**: 多段随机震动（薯片捏碎）
- **rumble**: 持续低频震动（按压过程）

### 音效

所有音效通过 Core Audio 程序化生成，无需任何音频资源文件，开箱即用。

## 场景状态

| 场景 | 状态 | 说明 |
|------|------|------|
| 气泡布 | ✅ 已完成 | 12×8 网格，物理材质，粒子特效，全破庆祝动画 |
| 薯片 | ⏳ 待实现 | 占位符 |
| 燕麦片 | ⏳ 待实现 | 占位符 |

## 开发路线

1. ✅ 项目骨架搭建
2. ✅ 气泡布场景（核心交互、震动、音效）
3. ⏳ 薯片/燕麦片场景（3D 建模 + 破碎物理）
4. ⏳ TrueDepth 深度按压集成
5. ⏳ 性能优化 & 更多场景
