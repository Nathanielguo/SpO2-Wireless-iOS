import SwiftUI

/// 单路波形卡片：标题（DC/AC）+ 波长标签 + 波形图，
/// 对应 Android 版监测页中的四个波形卡片。
struct WaveformCardView: View {
    let channel: WaveChannel
    @ObservedObject var buffer: WaveformBuffer

    private var color: Color {
        switch channel.color {
        case .wave660: return AppTheme.wave660
        case .wave940: return AppTheme.wave940
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(channel.componentLabel)
                .font(.subheadline.weight(.semibold))
            Text(channel.wavelengthLabel)
                .font(.caption)
                .foregroundStyle(color)

            WaveformCanvasView(buffer: buffer, lineColor: color)
        }
        .cardStyle()
    }
}

#Preview {
    WaveformCardView(channel: .dc660, buffer: WaveformBuffer())
        .padding()
}
