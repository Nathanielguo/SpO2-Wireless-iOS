import SwiftUI

/// 关于页：对应 Android 版 ThirdActivity
struct AboutView: View {
    var body: some View {
        Form {
            Section {
                Text("这是一款通过 WiFi 无线传输的血氧双波监测软件。")
                    .font(.body)
            }

            Section("操作方法") {
                instructionRow(number: 1, text: "首先开启硬件 SpO2 监测设备，手机打开 Wi-Fi 搜索 “WiFi_SpO2” 输入密码并连接；")
                instructionRow(number: 2, text: "然后进入「无线连接」页输入正确的 IP 和端口号；")
                instructionRow(number: 3, text: "返回首页，点击「实时监测」，即可查看实时血氧双波。")
            }

            Section {
                LabeledContent("版本", value: "1.0")
                LabeledContent("平台", value: "iOS (SwiftUI)")
            } header: {
                Text("关于本应用")
            } footer: {
                Text("本软件不是医疗器械，输出结果不得用于临床诊断或健康决策。")
                    .font(.footnote)
            }
        }
        .navigationTitle("关于")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func instructionRow(number: Int, text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(number)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 20, height: 20)
                .background(Circle().fill(AppTheme.primary))
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    NavigationStack {
        AboutView()
    }
}
