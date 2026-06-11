import SwiftUI

/// 连接配置页：对应 Android 版 FirstActivity。
/// 使用原生 `Form`（在 iPhone 上呈现分组列表，在 iPad 上自动适配为
/// 居中的设置样式），输入做格式校验，保存后持久化到 UserDefaults
/// 并自动回填（由 `ConnectionSettings` 负责）。
struct ConnectionSettingsView: View {
    @EnvironmentObject private var settings: ConnectionSettings

    @State private var errorMessage: String?
    @State private var showSavedConfirmation = false

    var body: some View {
        Form {
            Section {
                LabeledContent("设备 IP 地址") {
                    TextField("192.168.4.1", text: $settings.host)
                        .keyboardType(.numbersAndPunctuation)
                        .multilineTextAlignment(.trailing)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
                LabeledContent("端口号") {
                    TextField("8080", text: $settings.portText)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }
            } header: {
                Text("无线连接")
            } footer: {
                if let errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                        .font(.footnote)
                } else {
                    Text("ESP8266 SoftAP 默认网关地址为 192.168.4.1，端口为 8080。")
                        .font(.footnote)
                }
            }

            Section {
                Button {
                    save()
                } label: {
                    HStack {
                        Spacer()
                        Text("确认")
                            .fontWeight(.semibold)
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle("无线连接")
        .navigationBarTitleDisplayMode(.inline)
        .alert("已保存", isPresented: $showSavedConfirmation) {
            Button("好", role: .cancel) {}
        } message: {
            Text("连接信息已保存，将在下次自动填充。")
        }
    }

    private func save() {
        if let error = settings.validate() {
            errorMessage = error.errorDescription
            return
        }
        errorMessage = nil
        showSavedConfirmation = true
    }
}

#Preview {
    NavigationStack {
        ConnectionSettingsView()
            .environmentObject(ConnectionSettings.shared)
    }
}
