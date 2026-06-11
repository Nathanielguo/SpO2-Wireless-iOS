import Foundation
import Network

/// 连接状态，对应 Android 版监测页的状态指示灯
enum SensorConnectionState: Equatable {
    case disconnected
    case connecting
    case connected
    case failed(String)

    var label: String {
        switch self {
        case .disconnected: return "未连接"
        case .connecting: return "连接中…"
        case .connected: return "已连接"
        case .failed: return "连接失败"
        }
    }
}

/// 与下位机（ESP8266 SoftAP，默认 192.168.4.1:8080）建立 TCP 连接，
/// 按 10 字节定长帧持续读取并解析 660nm/940nm 的 DC/AC 四路数据。
///
/// 对应 Android 版 SecondActivity 的修复点：
///  - 使用 `receive(minimumIncompleteLength: maximumLength:)` 读满定长帧，
///    等价于 Java 版的 `DataInputStream.readFully()`。
///  - `state` 为 `.connected/.failed` 等明确状态，连接断开会被立即感知。
///  - `isRunning` 防止重复点击"开始"产生多个并发连接。
///  - `stop()` / `deinit` 中取消连接，避免资源泄漏。
@MainActor
final class SensorConnection: ObservableObject {

    @Published private(set) var state: SensorConnectionState = .disconnected

    let dc660 = WaveformBuffer()
    let dc940 = WaveformBuffer()
    let ac660 = WaveformBuffer()
    let ac940 = WaveformBuffer()

    private var connection: NWConnection?
    private let queue = DispatchQueue(label: "com.spo2wireless.sensor-connection")
    private var isRunning = false

    var isActive: Bool {
        isRunning
    }

    /// 启动连接（若已在运行则忽略）
    func start(host: String, port: UInt16) {
        guard !isRunning else { return }
        isRunning = true
        state = .connecting

        let nwHost = NWEndpoint.Host(host)
        guard let nwPort = NWEndpoint.Port(rawValue: port) else {
            state = .failed("端口号无效")
            isRunning = false
            return
        }

        let params = NWParameters.tcp
        let conn = NWConnection(host: nwHost, port: nwPort, using: params)
        connection = conn

        conn.stateUpdateHandler = { [weak self] newState in
            guard let self else { return }
            Task { @MainActor in
                self.handleStateUpdate(newState)
            }
        }
        conn.start(queue: queue)
    }

    /// 停止连接
    func stop() {
        isRunning = false
        connection?.cancel()
        connection = nil
        state = .disconnected
    }

    private func handleStateUpdate(_ newState: NWConnection.State) {
        switch newState {
        case .ready:
            guard isRunning else { return }
            state = .connected
            receiveNextFrame()
        case .failed(let error):
            guard isRunning else { return }
            state = .failed(error.localizedDescription)
            isRunning = false
            connection?.cancel()
            connection = nil
        case .cancelled:
            if isRunning {
                isRunning = false
                state = .disconnected
            }
        default:
            break
        }
    }

    /// 持续读取定长帧：每次精确读取 SensorFrame.byteCount 字节，
    /// 等价于 Java 版的 readFully()，避免半帧/错位数据。
    private func receiveNextFrame() {
        guard let connection, isRunning else { return }
        connection.receive(
            minimumIncompleteLength: SensorFrame.byteCount,
            maximumLength: SensorFrame.byteCount
        ) { [weak self] data, _, isComplete, error in
            guard let self else { return }

            if let data, data.count == SensorFrame.byteCount,
               let frame = SensorFrame(bytes: [UInt8](data)) {
                Task { @MainActor in
                    self.apply(frame: frame)
                    self.receiveNextFrame()
                }
                return
            }

            if isComplete || error != nil {
                Task { @MainActor in
                    guard self.isRunning else { return }
                    if let error {
                        self.state = .failed(error.localizedDescription)
                    } else {
                        self.state = .failed("连接已断开")
                    }
                    self.isRunning = false
                    self.connection?.cancel()
                    self.connection = nil
                }
                return
            }

            // 数据不完整且连接未结束：继续等待下一段数据
            Task { @MainActor in
                self.receiveNextFrame()
            }
        }
    }

    private func apply(frame: SensorFrame) {
        dc660.append(rawValue: frame.dc660)
        dc940.append(rawValue: frame.dc940)
        ac660.append(rawValue: frame.ac660)
        ac940.append(rawValue: frame.ac940)
    }

    deinit {
        connection?.cancel()
    }
}
