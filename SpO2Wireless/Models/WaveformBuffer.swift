import Foundation
import SwiftUI

/// 单路波形的滚动缓冲区。
///
/// 设计说明（对应 Android 版 SpO2.java 的职责，但用 Swift 的方式规避了
/// 原版的线程安全问题）：
///  - 所有写入（`append`）与读取（`samples`）都被限定在 `@MainActor`，
///    即必须在主线程调用。`SensorConnection` 在收到数据后会切回主线程
///    再调用 `append`，因此不存在跨线程数据竞争。
///  - 内部使用定长数组模拟"满屏后从头覆盖"的滚动效果，
///    与 Android 版的视觉表现一致，但不存在数组越界问题。
@MainActor
final class WaveformBuffer: ObservableObject {

    /// 屏幕上同时显示的采样点数（决定滚动窗口宽度）
    let capacity: Int

    /// 归一化后的采样值，范围 0...1，对应绘制时的纵轴位置（0=底部, 1=顶部）
    @Published private(set) var samples: [CGFloat] = []

    /// 写入位置（用于"满屏后覆盖"逻辑）
    private var writeIndex = 0
    private var isFull = false

    init(capacity: Int = 200) {
        self.capacity = capacity
        self.samples = Array(repeating: 0, count: capacity)
    }

    /// 写入一个新的 ADC 原始值（0...4095），自动归一化并滚动覆盖
    func append(rawValue: UInt16) {
        let normalized = min(1, max(0, CGFloat(rawValue) / CGFloat(SensorFrame.adcMax)))

        if writeIndex >= capacity {
            writeIndex = 0
            isFull = true
        }
        samples[writeIndex] = normalized
        writeIndex += 1

        // 触发 @Published 更新（数组内容已变，赋值给自身以发出通知）
        objectWillChange.send()
    }

    /// 重置缓冲区（停止监测时调用）
    func reset() {
        samples = Array(repeating: 0, count: capacity)
        writeIndex = 0
        isFull = false
    }

    /// 当前已写入的有效点数（未写满前用于裁剪绘制范围，避免显示初始的全 0 占位）
    var validCount: Int {
        isFull ? capacity : writeIndex
    }

    /// 当前写入游标，绘制时用于标记"波形头部"位置（可选用于高亮最新点）
    var cursor: Int {
        writeIndex
    }
}
