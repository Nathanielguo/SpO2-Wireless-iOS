import SwiftUI

/// 与 Android 版保持一致的医疗科技配色，同时遵循 Apple HIG：
/// 优先使用语义化系统颜色（Label / SecondaryLabel / SystemBackground 等），
/// 仅在需要强调品牌识别度的位置（主色、波形通道色、状态色）使用自定义颜色，
/// 并通过 Asset Catalog 的 Any/Dark 变体自动适配深色模式。
enum AppTheme {

    /// 主品牌色：医疗科技深青绿
    static let primary = Color("BrandPrimary")

    /// 660nm（红光）通道色
    static let wave660 = Color(red: 0.886, green: 0.263, blue: 0.235) // #E2433C

    /// 940nm（近红外）通道色
    static let wave940 = Color(red: 0.114, green: 0.435, blue: 0.722) // #1D6FB8

    /// 网格线颜色（随浅/深色模式自动调整透明度）
    static let waveGrid = Color.secondary.opacity(0.25)

    /// 连接状态色
    static let statusConnected = Color.green
    static let statusConnecting = Color.orange
    static let statusDisconnected = Color.red

    /// 卡片圆角，符合 iOS 现代卡片风格
    static let cardCornerRadius: CGFloat = 16

    /// 标准卡片内边距
    static let cardPadding: CGFloat = 16
}

/// 通用卡片容器样式，跨页面复用，呈现 iOS "Grouped" 风格的分组卡片外观
struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(AppTheme.cardPadding)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemGroupedBackground))
            )
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardBackground())
    }
}
