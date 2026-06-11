import SwiftUI

/// 根导航：对应 Android 版 MainActivity 的三个入口。
///
/// 使用 `NavigationSplitView`：
///  - 在 iPad（regular 宽度）上自动呈现侧边栏 + 详情的双栏布局；
///  - 在 iPhone（compact 宽度）上自动折叠为单栏导航栈；
/// 这是 Apple 推荐的自适应方式，无需手写 size class 分支。
struct RootView: View {
    enum Destination: String, CaseIterable, Identifiable {
        case connection = "无线连接"
        case monitor = "实时监测"
        case about = "关于"

        var id: String { rawValue }

        var systemImage: String {
            switch self {
            case .connection: return "wifi"
            case .monitor: return "waveform.path.ecg"
            case .about: return "info.circle"
            }
        }
    }

    @State private var selection: Destination? = .monitor

    var body: some View {
        NavigationSplitView {
            List(Destination.allCases, selection: $selection) { destination in
                Label(destination.rawValue, systemImage: destination.systemImage)
                    .tag(destination)
            }
            .navigationTitle("无线血氧双波监测")
        } detail: {
            NavigationStack {
                switch selection {
                case .connection:
                    ConnectionSettingsView()
                case .monitor:
                    MonitorView()
                case .about:
                    AboutView()
                case .none:
                    ContentUnavailableView(
                        "请选择功能",
                        systemImage: "sidebar.left",
                        description: Text("从左侧选择无线连接、实时监测或关于")
                    )
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
    }
}

#Preview {
    RootView()
        .environmentObject(ConnectionSettings.shared)
}
