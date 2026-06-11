import Foundation

/// 单帧数据：对应下位机通过 ESP8266 发送的 10 字节定长帧。
/// 字节布局（大端）：
///   buffer[0..1]  帧头 / 保留
///   buffer[2..3]  660nm 直流分量 (DC)
///   buffer[4..5]  940nm 直流分量 (DC)
///   buffer[6..7]  660nm 交流分量 (AC)
///   buffer[8..9]  940nm 交流分量 (AC)
/// 每个通道值范围 0-4095，对应 STM32 12 位 ADC。
struct SensorFrame {
    static let byteCount = 10
    static let adcMax: UInt16 = 4096

    let dc660: UInt16
    let dc940: UInt16
    let ac660: UInt16
    let ac940: UInt16

    /// 从 10 字节定长帧解析；若长度不足返回 nil
    init?(bytes: [UInt8]) {
        guard bytes.count == Self.byteCount else { return nil }
        func u16(_ hi: UInt8, _ lo: UInt8) -> UInt16 {
            (UInt16(hi) << 8) | UInt16(lo)
        }
        dc660 = u16(bytes[2], bytes[3])
        dc940 = u16(bytes[4], bytes[5])
        ac660 = u16(bytes[6], bytes[7])
        ac940 = u16(bytes[8], bytes[9])
    }
}

/// 四路波形通道标识，用于 UI 标签与配色
enum WaveChannel: String, CaseIterable, Identifiable {
    case dc660, dc940, ac660, ac940

    var id: String { rawValue }

    var componentLabel: String {
        switch self {
        case .dc660, .dc940: return "直流分量 (DC)"
        case .ac660, .ac940: return "交流分量 (AC)"
        }
    }

    var wavelengthLabel: String {
        switch self {
        case .dc660, .ac660: return "660nm"
        case .dc940, .ac940: return "940nm"
        }
    }

    var color: ChannelColor {
        switch self {
        case .dc660, .ac660: return .wave660
        case .dc940, .ac940: return .wave940
        }
    }

    enum ChannelColor {
        case wave660, wave940
    }
}
