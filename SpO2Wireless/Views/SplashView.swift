import SwiftUI

/// 启动页：对应 Android 版 SplashActivity（2 秒后自动进入主界面）
struct SplashView: View {
    @State private var showRoot = false

    var body: some View {
        Group {
            if showRoot {
                RootView()
                    .transition(.opacity)
            } else {
                splashContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showRoot)
        .task {
            try? await Task.sleep(for: .seconds(1.5))
            showRoot = true
        }
    }

    private var splashContent: some View {
        ZStack {
            AppTheme.primary.ignoresSafeArea()

            VStack(spacing: 12) {
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(.white)

                Text("无线血氧双波监测")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)

                Text("V1.0")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.7))

                Spacer().frame(height: 60)

                Text("温馨提示：请先连接 Wi-Fi 并接入硬件")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))

                Text("Designed by Nathaniel Guo")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.top, 40)
            }
        }
    }
}

#Preview {
    SplashView()
        .environmentObject(ConnectionSettings.shared)
}
