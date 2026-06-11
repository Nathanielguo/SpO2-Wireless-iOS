import SwiftUI

/// 实时监测页：对应 Android 版 SecondActivity。
/// - 顶部显示连接状态（未连接 / 连接中 / 已连接 / 连接失败）
/// - 四路波形卡片：iPad（regular 宽度）2 列网格，iPhone（compact）单列堆叠
/// - 开始/停止按钮控制 `SensorConnection` 的生命周期
/// - 离开页面时自动断开连接，避免资源泄漏
struct MonitorView: View {
    @EnvironmentObject private var settings: ConnectionSettings
    @StateObject private var connection = SensorConnection()
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var columns: [GridItem] {
        let count = horizontalSizeClass == .regular ? 2 : 1
        return Array(repeating: GridItem(.flexible(), spacing: 16), count: count)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                statusBanner

                LazyVGrid(columns: columns, spacing: 16) {
                    WaveformCardView(channel: .dc660, buffer: connection.dc660)
                    WaveformCardView(channel: .dc940, buffer: connection.dc940)
                    WaveformCardView(channel: .ac660, buffer: connection.ac660)
                    WaveformCardView(channel: .ac940, buffer: connection.ac940)
                }

                toggleButton
            }
            .padding()
            .frame(maxWidth: 900) // iPad 上限制最大宽度，避免过度拉伸
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("实时监测")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(uiColor: .systemGroupedBackground))
        .onDisappear {
            connection.stop()
        }
    }

    private var statusBanner: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(statusColor)
                .frame(width: 10, height: 10)
            Text(connection.state.label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text("\(settings.host):\(settings.portText)")
                .font(.footnote.monospaced())
                .foregroundStyle(.tertiary)
        }
        .cardStyle()
    }

    private var statusColor: Color {
        switch connection.state {
        case .connected: return AppTheme.statusConnected
        case .connecting: return AppTheme.statusConnecting
        case .disconnected, .failed: return AppTheme.statusDisconnected
        }
    }

    private var toggleButton: some View {
        Button {
            if connection.isActive {
                connection.stop()
            } else {
                connection.start(host: settings.host, port: settings.port)
            }
        } label: {
            Text(connection.isActive ? "停止" : "开始")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .tint(AppTheme.primary)
        .controlSize(.large)
    }
}

#Preview {
    NavigationStack {
        MonitorView()
            .environmentObject(ConnectionSettings.shared)
    }
}
