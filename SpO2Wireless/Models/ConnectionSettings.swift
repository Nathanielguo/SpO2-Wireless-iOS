import Foundation
import Combine

/// 连接配置：保存设备 IP / 端口，对应 Android 版的 FirstActivity + SharedPreferences。
/// 使用 @AppStorage 等价的 UserDefaults 持久化，校验逻辑与 Android 版一致
/// （IPv4 正则 + 端口 1-65535）。
final class ConnectionSettings: ObservableObject {

    static let shared = ConnectionSettings()

    private static let defaultHost = "192.168.4.1"
    private static let defaultPort = "8080"

    private static let hostKey = "spo2.connection.host"
    private static let portKey = "spo2.connection.port"

    @Published var host: String {
        didSet { UserDefaults.standard.set(host, forKey: Self.hostKey) }
    }

    @Published var portText: String {
        didSet { UserDefaults.standard.set(portText, forKey: Self.portKey) }
    }

    private init() {
        let defaults = UserDefaults.standard
        self.host = defaults.string(forKey: Self.hostKey) ?? Self.defaultHost
        self.portText = defaults.string(forKey: Self.portKey) ?? Self.defaultPort
    }

    /// 当前端口（解析失败时回退默认值）
    var port: UInt16 {
        UInt16(portText) ?? UInt16(Self.defaultPort)!
    }

    // MARK: - 校验

    enum ValidationError: LocalizedError {
        case emptyHost
        case invalidHost
        case emptyPort
        case invalidPort

        var errorDescription: String? {
            switch self {
            case .emptyHost: return "请输入 IP 地址"
            case .invalidHost: return "IP 地址格式不正确"
            case .emptyPort: return "请输入端口号"
            case .invalidPort: return "端口号需为 1-65535 之间的数字"
            }
        }
    }

    /// 校验当前 host / port 是否合法，返回错误信息（nil 表示通过）
    func validate() -> ValidationError? {
        let trimmedHost = host.trimmingCharacters(in: .whitespaces)
        if trimmedHost.isEmpty {
            return .emptyHost
        }
        if !Self.isValidIPv4(trimmedHost) {
            return .invalidHost
        }

        let trimmedPort = portText.trimmingCharacters(in: .whitespaces)
        if trimmedPort.isEmpty {
            return .emptyPort
        }
        guard let portValue = Int(trimmedPort), portValue >= 1, portValue <= 65535 else {
            return .invalidPort
        }
        return nil
    }

    /// 简单 IPv4 格式校验，与 Android 版正则等价
    private static func isValidIPv4(_ value: String) -> Bool {
        let parts = value.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4 else { return false }
        for part in parts {
            guard let number = Int(part), number >= 0, number <= 255 else { return false }
            // 不允许多余前导零，例如 "01"
            if part.count > 1 && part.first == "0" { return false }
        }
        return true
    }
}
