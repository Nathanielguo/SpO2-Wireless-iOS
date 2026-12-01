<h1 align="center">SpO₂ Wireless</h1>

<p align="center"><strong>让双波长信号，在屏幕上清晰可见。</strong></p>
<p align="center">A native iOS waveform client for STM32 + ESP8266 sensor systems.</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17.0%2B-202B3A?style=flat-square" alt="iOS: 17.0+">
  <img src="https://img.shields.io/badge/UI-SwiftUI-087EA4?style=flat-square" alt="UI: SwiftUI">
  <img src="https://img.shields.io/badge/IPA-unsigned-A66321?style=flat-square" alt="IPA: unsigned">
  <img src="https://img.shields.io/badge/dependencies-Apple%20frameworks-52616B?style=flat-square" alt="dependencies: Apple frameworks">
</p>

<p align="center">
  <a href="#preview">界面与流程</a> · <a href="#features">功能</a> · <a href="#download">下载安装</a> · <a href="#development">开发</a> · <a href="#privacy">隐私</a> · <a href="https://github.com/Nathanielguo/SpO2-Wireless-iOS/issues">反馈问题</a>
</p>

面向教学与硬件联调的 iPhone/iPad 客户端，通过 Wi-Fi TCP 接收 660 nm / 940 nm 双波长信号，以 SwiftUI Canvas 展示 DC / AC 四路波形。它沿用 [Android 版本](https://github.com/Nathanielguo/SpO2-Wireless-Android) 的硬件通信约定，不包含 STM32 固件或硬件原理图。

> **当前是波形查看与协议验证工具。** 尚未实现 SpO₂、心率数值计算或报警，不用于临床诊断或健康决策。

<a id="preview"></a>

## 界面预览

| 实时监测（iPhone） | 无线连接（iPhone） | 关于（iPhone） |
| :---: | :---: | :---: |
| <img src="docs/images/monitor_iphone.png" width="220"> | <img src="docs/images/connect_iphone.png" width="220"> | <img src="docs/images/about_iphone.png" width="220"> |

**实时监测（iPad，`NavigationSplitView` 双栏布局）**

<img src="docs/images/monitor_ipad.png" width="600">

配色延续 Android 版的医疗科技风格：深青绿主色（`BrandPrimary`）+ 660nm 红 / 940nm 蓝双波形配色，状态色采用系统语义色（绿/橙/红），自动适配浅色与深色模式。

> 仓库内 `docs/preview.html` 为可交互的完整静态预览（含全部页面与图例），可直接用浏览器打开查看。上方截图均由该文件渲染生成。

---

<a id="features"></a>

## 主要功能

| 能力 | 说明 |
| --- | --- |
| 四通道波形 | 660 nm / 940 nm 的 DC 与 AC，带网格和扫描游标 |
| TCP 接收 | 使用 `NWConnection` 接收并解析 10 字节定长帧 |
| 连接配置 | IPv4 与端口校验，使用 UserDefaults 保留设置 |
| 状态反馈 | 显示连接中、已连接、断开与失败，手动开始或停止 |
| iPhone / iPad | 紧凑导航与宽屏双栏，支持系统深色模式与动态字体 |
| 系统框架 | SwiftUI、Network、Foundation，无第三方运行时依赖 |

<a id="download"></a>

## 下载与安装

**[下载 IPA](https://github.com/Nathanielguo/SpO2-Wireless-iOS/releases/download/ipa-20261201-v1.0-build1/SpO2Wireless-1.0-build1-unsigned.ipa)** · [版本说明与校验文件](https://github.com/Nathanielguo/SpO2-Wireless-iOS/releases/tag/ipa-20261201-v1.0-build1) · [全部版本](https://github.com/Nathanielguo/SpO2-Wireless-iOS/releases)

| 版本 | 最低系统 | 分发方式 |
| --- | --- | --- |
| 1.0 · Build 1 | iOS / iPadOS 17.0+ | 未签名预发布包 |

1. 从同一 Release 下载 IPA 与 `SHA256SUMS.txt`，在下载目录执行 `shasum -a 256 -c SHA256SUMS.txt` 核对文件。
2. 使用自己的有效证书和描述文件重新签名，再按签名工具的流程安装。
3. 保留项目要求的能力；含小组件时，需要同时签名主 App 与扩展。

IPA 无法直接安装。签名能力和有效期取决于自己的 Apple 开发团队；覆盖安装还需要与原应用兼容的签名身份，操作前请保留重要数据。

2026-12-01 的安装包已通过 iPhoneOS Release 构建、包结构与下载 SHA-256 校验；本次未进行真机安装或完整硬件验收。

**系统要求说明：** 工程原配置为 iOS 16，但当前源码使用 iOS 17 的 `ContentUnavailableView`。已发布 IPA 通过 `IPHONEOS_DEPLOYMENT_TARGET=17.0` 构建，实际要求 iOS 17+；下方开发命令采用相同设置。

## 数据链路与协议

```mermaid
flowchart LR
    A[双波长光电前端] --> B[STM32 采样]
    B --> C[ESP8266 SoftAP]
    C -->|Wi-Fi TCP| D[NWConnection]
    D --> E[SensorFrame]
    E --> F[四路 Canvas 波形]
```

默认地址为 `192.168.4.1:8080`，可在 App 中修改。每帧 10 字节，通道值按大端 `UInt16` 读取：

| 字节 | 内容 |
| --- | --- |
| 0–1 | 帧头 / 保留位 |
| 2–3 | 660 nm DC |
| 4–5 | 940 nm DC |
| 6–7 | 660 nm AC |
| 8–9 | 940 nm AC |

数据定义见 [SensorFrame.swift](SpO2Wireless/Models/SensorFrame.swift)。ADC 预期为 12 位；当前解析器检查帧长度，没有完整帧头、校验和或数值范围验证。

<a id="development"></a>

## 开发与运行

2026-12-01 安装包使用 Xcode 26.3 构建。请准备可运行 iOS 17+ 的模拟器或实体设备；连接 ESP8266 热点应在真机验收。

```sh
git clone https://github.com/Nathanielguo/SpO2-Wireless-iOS.git
cd SpO2-Wireless-iOS
open SpO2Wireless.xcodeproj
```

在 Xcode 中为 App target 将部署目标设为 iOS 17+，配置自己的 Team 后运行。命令行可用同样的构建覆盖参数：

```sh
xcodebuild build \
  -project SpO2Wireless.xcodeproj \
  -target SpO2Wireless \
  -configuration Release \
  -sdk iphoneos \
  IPHONEOS_DEPLOYMENT_TARGET=17.0 \
  CODE_SIGNING_ALLOWED=NO
```

### 硬件联调

1. 给下位机上电，确认 ESP8266 的 SoftAP 与 TCP 服务可用。
2. iPhone/iPad 连接设备热点，在 App 中核对 IP 与端口。
3. 进入实时监测并开始连接，按系统要求允许本地网络访问。
4. 检查连接状态与四路波形；无数据时核对硬件是否持续发送正确的 10 字节帧。

当前工程未配置 `NSLocalNetworkUsageDescription`。真机联调前应补充准确的本地网络用途说明；连接失败时检查系统本地网络权限。现有安装包尚未完成真机 Wi-Fi 连接验收，不能保证权限弹窗或通信成功。

<a id="privacy"></a>

## 数据与边界

App 连接用户配置的 TCP 设备，连接参数保存在本机；没有项目自建云端服务。当前不提供波形历史存储、导出、自动重连、协议版本协商或报警。TCP 链路没有额外应用层加密与设备认证，请仅在可信的测试网络中使用。

2026-12-01 已完成未签名 Release 设备构建、包结构和下载校验。本次没有连接真实传感器，也没有验证 SpO₂ 或心率算法。

<details>
<summary><strong>项目结构与 Android 模块对照</strong></summary>

## 项目结构

```
SpO2-Wireless-iOS/
├── SpO2Wireless.xcodeproj/          # Xcode 工程文件
└── SpO2Wireless/
    ├── SpO2WirelessApp.swift        # App 入口（@main）
    ├── Theme/
    │   └── AppTheme.swift           # 配色、卡片样式
    ├── Models/
    │   ├── ConnectionSettings.swift # 连接配置：校验 + UserDefaults 持久化
    │   ├── SensorFrame.swift        # 10 字节定长帧解析 + 通道枚举
    │   └── WaveformBuffer.swift     # 单路波形滚动缓冲区（@MainActor）
    ├── Networking/
    │   └── SensorConnection.swift   # NWConnection TCP 客户端，定长帧读取
    ├── Views/
    │   ├── RootView.swift           # NavigationSplitView 根导航（iPhone/iPad自适应）
    │   ├── SplashView.swift         # 启动页
    │   ├── ConnectionSettingsView.swift # 无线连接配置页
    │   ├── MonitorView.swift        # 实时监测页（状态 + 波形网格）
    │   ├── WaveformCardView.swift   # 单路波形卡片（标题 + 波形）
    │   ├── WaveformCanvasView.swift # Canvas 波形绘制
    │   └── AboutView.swift          # 关于页
    ├── Assets.xcassets/             # 颜色资源（BrandPrimary / AccentColor / AppIcon）
    └── Preview Content/              # SwiftUI 预览资源
```

---

## 与 Android 版的对应关系

| 功能 / 模块 | Android (Java) | iOS (Swift) |
| --- | --- | --- |
| 连接配置 + 校验 + 持久化 | `FirstActivity` + `SharedPreferences` | `ConnectionSettingsView` + `ConnectionSettings`（`UserDefaults`） |
| TCP 定长帧接收 | `SecondActivity` + `DataInputStream.readFully()` | `SensorConnection` + `NWConnection.receive(minimumIncompleteLength:maximumLength:)` |
| 波形数据模型 | 解包后的 4 个 `int` | `SensorFrame`（10 字节 → 4×`UInt16`） |
| 波形绘制 | 自定义 `View` + `Canvas`（`SpO2.java`） | `WaveformCanvasView`（SwiftUI `Canvas`） |
| 波形数据缓冲 / 线程安全 | `synchronized` + 主线程 `postInvalidate` | `WaveformBuffer`（`@MainActor` + `ObservableObject`） |
| 连接状态指示 | 状态点 + `TextView` | 状态点 + `Text`，`SensorConnectionState` 枚举 |
| 主菜单导航 | `MainActivity` 三按钮 | `RootView`（`NavigationSplitView`，iPad 侧边栏 / iPhone 导航栈） |
| 关于页 | `ThirdActivity` | `AboutView` |
| 启动页 | `SplashActivity`（2 秒延时） | `SplashView`（1.5 秒延时） |

---

</details>

## 后续方向

- 在带参考数据的条件下实现并验证 SpO₂ / 心率算法。
- 补充帧头、范围和损坏数据处理，再完善断线恢复。
- 增加本地历史、导出与自动化协议测试。
- 补齐 AppIcon 和真机本地网络权限配置。

这些是后续开发方向，当前版本尚不包含。

## 反馈与许可

请在 [Issues](https://github.com/Nathanielguo/SpO2-Wireless-iOS/issues) 附上设备系统、IP/端口、连接状态与可公开的示例数据帧。硬件背景见 [Android 项目](https://github.com/Nathanielguo/SpO2-Wireless-Android)。

项目用于教学和研究，尚未附带显式开源许可证；复用或再分发前请联系作者确认授权。
