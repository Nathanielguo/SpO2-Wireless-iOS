import SwiftUI

/// 单路波形的绘制视图：网格背景 + 滚动波形线 + 扫描游标。
///
/// 使用 SwiftUI `Canvas` 重写 Android 版 `SpO2.onDraw()`，
/// 数据来自 `WaveformBuffer`（已在主线程更新），因此绘制本身
/// 不涉及任何跨线程状态，天然规避了 Java 版的同步问题。
struct WaveformCanvasView: View {
    @ObservedObject var buffer: WaveformBuffer
    let lineColor: Color

    /// 网格列数 / 行数（仅用于视觉参考，类似心电图纸）
    private let gridColumns = 8
    private let gridRows = 4

    var body: some View {
        Canvas { context, size in
            drawGrid(context: &context, size: size)
            drawWave(context: &context, size: size)
            drawCursor(context: &context, size: size)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 110)
        .background(Color(uiColor: .tertiarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func drawGrid(context: inout GraphicsContext, size: CGSize) {
        var path = Path()
        for i in 0...gridColumns {
            let x = size.width * CGFloat(i) / CGFloat(gridColumns)
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: size.height))
        }
        for i in 0...gridRows {
            let y = size.height * CGFloat(i) / CGFloat(gridRows)
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: size.width, y: y))
        }
        context.stroke(path, with: .color(AppTheme.waveGrid), lineWidth: 0.5)
    }

    private func drawWave(context: inout GraphicsContext, size: CGSize) {
        let samples = buffer.samples
        guard samples.count > 1 else { return }

        let stepX = size.width / CGFloat(samples.count - 1)
        var path = Path()
        for (index, value) in samples.enumerated() {
            let x = CGFloat(index) * stepX
            // 顶部留白 8%，避免波峰贴边
            let y = size.height * (1 - value * 0.84 - 0.08)
            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        context.stroke(path, with: .color(lineColor), lineWidth: 2)
    }

    /// 扫描游标：标记当前写入位置，模拟监护仪的"扫描线"效果
    private func drawCursor(context: inout GraphicsContext, size: CGSize) {
        guard buffer.validCount < buffer.capacity, buffer.cursor > 0 else { return }
        let stepX = size.width / CGFloat(buffer.capacity - 1)
        let x = CGFloat(buffer.cursor) * stepX
        var path = Path()
        path.move(to: CGPoint(x: x, y: 0))
        path.addLine(to: CGPoint(x: x, y: size.height))
        context.stroke(path, with: .color(lineColor.opacity(0.3)), lineWidth: 1)
    }
}

#Preview {
    WaveformCanvasView(buffer: WaveformBuffer(), lineColor: AppTheme.wave660)
        .padding()
}
