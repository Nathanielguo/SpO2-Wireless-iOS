# SpO2-Wireless-iOS

> 基于 STM32F405VGT6 的无线血氧双波长（660 nm / 940 nm）监测系统 —— iOS 上位机（SwiftUI）

![Platform](https://img.shields.io/badge/platform-iOS%2016%2B-000000?logo=apple)
![Language](https://img.shields.io/badge/language-Swift%205-FA7343?logo=swift)
![UI](https://img.shields.io/badge/UI-SwiftUI-blue)
![Devices](https://img.shields.io/badge/devices-iPhone%20%7C%20iPad-lightgrey)
![Networking](https://img.shields.io/badge/network-Network.framework-0A84FF?logo=apple)
![Dependencies](https://img.shields.io/badge/dependencies-0-34C759)
![Scope](https://img.shields.io/badge/scope-iOS%20client%20only-64748B)

本仓库是 [SpO2-Wireless-Android](https://github.com/Nathanielguo/SpO2-Wireless-Android) 的 **iOS 重写版**，沿用同一套硬件协议（STM32F405VGT6 + ESP8266 SoftAP，10 字节定长帧，660nm/940nm 双波长 DC/AC 四通道），界面采用 **SwiftUI + Apple Human Interface Guidelines** 重新设计，原生适配 iPhone 与 iPad。

> 本仓库只包含 iOS 客户端源码，不含 STM32 固件与硬件原理图。硬件与通信协议与 Android 版完全一致，可参考 [SpO2-Wireless-Android 的协议说明](https://github.com/Nathanielguo/SpO2-Wireless-Android#通信协议)。

> [!IMPORTANT]
> **研究用途边界：** 当前版本用于四路 PPG 波形的接收与观测，不包含 SpO₂ / 心率数值计算，也不得用于临床诊断或健康决策。

> [!NOTE]
> **跨平台配套：** 本项目由 [Nathaniel Guo](https://github.com/Nathanielguo) 维护；可与 [SpO2-Wireless-Android](https://github.com/Nathanielguo/SpO2-Wireless-Android) 并排阅读，对照 Network framework 与 Java Socket、SwiftUI Canvas 与 Android View 的原生实现取舍。

---

## 目录

- [功能特性](#功能特性)
- [界面预览](#界面预览)
- [系统架构](#系统架构)
- [项目结构](#项目结构)
- [技术栈](#技术栈)
- [快速开始](#快速开始)
- [硬件联调指引](#硬件联调指引)
- [与 Android 版的对应关系](#与-android-版的对应关系)
- [二次开发建议](#二次开发建议)
- [已知限制](#已知限制)
- [许可与免责声明](#许可与免责声明)

---

## 功能特性

- **四路实时波形**：660nm / 940nm 的直流分量（DC）与交流分量（AC），使用 SwiftUI `Canvas` 原生绘制，带网格背景与扫描游标。
- **自适应布局**：
  - **iPhone**：`NavigationStack` 单栏导航，波形卡片纵向堆叠。
  - **iPad**：`NavigationSplitView` 侧边栏 + 详情双栏布局，波形卡片以 2 列网格展示，充分利用大屏空间。
- **可配置无线连接**：原生 `Form`/`LabeledContent` 输入 IP 与端口，IPv4 格式与端口范围（1-65535）校验，通过 `UserDefaults` 持久化并自动回填。
- **健壮的 TCP 接收**：基于 `Network` framework 的 `NWConnection`，使用 `receive(minimumIncompleteLength:maximumLength:)` 精确读取 10 字节定长帧，等价于"readFully"，正确处理连接断开。
- **连接状态可视化**：状态点 + 文字（未连接 / 连接中 / 已连接 / 连接失败），开始/停止按钮控制连接生命周期，离开页面自动断开。
- **深色模式 / 动态字体**：全部使用系统语义颜色与字体，自动适配深色模式与无障碍字号。
- **零第三方依赖**：纯 SwiftUI + Network framework + Foundation。

---

## 界面预览

| 实时监测（iPhone） | 无线连接（iPhone） | 关于（iPhone） |
| :---: | :---: | :---: |
| <img src="docs/images/monitor_iphone.png" width="220"> | <img src="docs/images/connect_iphone.png" width="220"> | <img src="docs/images/about_iphone.png" width="220"> |

**实时监测（iPad，`NavigationSplitView` 双栏布局）**

<img src="docs/images/monitor_ipad.png" width="600">

配色延续 Android 版的医疗科技风格：深青绿主色（`BrandPrimary`）+ 660nm 红 / 940nm 蓝双波形配色，状态色采用系统语义色（绿/橙/红），自动适配浅色与深色模式。

> 仓库内 `docs/preview.html` 为可交互的完整静态预览（含全部页面与图例），可直接用浏览器打开查看。上方截图均由该文件渲染生成。

---

## 系统架构

```
┌─────────────────────────┐      Wi-Fi (SoftAP)      ┌──────────────────────────┐
│  下位机 / 数据源          │                          │  iOS 上位机 (本仓库)       │
│                          │                          │                          │
│  光电前端 (660/940nm)     │                          │  NWConnection (TCP)      │
│        │                 │      TCP Socket          │   可在"无线连接"页配置     │
│  STM32F405VGT6 (12bit ADC)│ ───────────────────────▶ │  默认 192.168.4.1:8080   │
│        │                 │   10 字节/帧, 4×16bit     │        │                 │
│  ESP8266 (汇承 HC, AP)    │                          │  receive(minimumIncomplete│
│  默认网关 192.168.4.1     │                          │  Length: maximumLength:) │
│                          │                          │        │                 │
│                          │                          │  WaveformBuffer ×4        │
│                          │                          │  (@MainActor, Canvas绘制) │
└─────────────────────────┘                          └──────────────────────────┘
```

---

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

## 技术栈

| 项目 | 说明 |
| --- | --- |
| 语言 | Swift 5 |
| UI 框架 | SwiftUI（`NavigationSplitView`、`Canvas`、`Form`） |
| 网络 | `Network` framework（`NWConnection`，TCP） |
| 持久化 | `UserDefaults` |
| 部署目标 | iOS 16.0+ |
| 设备支持 | iPhone、iPad（`TARGETED_DEVICE_FAMILY = 1,2`），通用 App |
| 第三方依赖 | 无 |

---

## 快速开始

### 环境要求

- macOS + Xcode 15 或更高版本
- iOS 16.0+ 真机或模拟器（建议真机，便于连接 Wi-Fi 热点）

### 运行步骤

```bash
git clone https://github.com/Nathanielguo/SpO2-Wireless-iOS.git
cd SpO2-Wireless-iOS
open SpO2Wireless.xcodeproj
```

在 Xcode 中选择目标设备（iPhone 或 iPad 真机/模拟器），⌘R 运行。

> 项目使用 `GENERATE_INFOPLIST_FILE = YES`（Xcode 自动生成 Info.plist），无需手动配置权限项；本地网络访问权限会在首次连接时由系统弹窗请求（iOS 14+ 的 Local Network 权限）。

---

## 硬件联调指引

1. 给下位机上电，确认 ESP8266 进入 SoftAP（热点）模式。
2. iPhone/iPad **连接 ESP8266 的 Wi-Fi 热点**（网段 `192.168.4.x`，网关 `192.168.4.1`）。
3. 打开 App，进入"无线连接"，确认/修改 IP 与端口（默认 `192.168.4.1` / `8080`）后点击"确认"。
4. 进入"实时监测"，点击"开始"；首次连接会弹出 **本地网络访问权限** 请求，需允许。
5. 状态指示变为"已连接"后，四路波形开始实时滚动。

**排查建议**

- 状态显示"连接失败"：检查是否已连接到 ESP8266 热点、IP/端口是否正确、是否已授权本地网络权限（设置 → 隐私与安全性 → 本地网络）。
- 波形长时间无变化：检查下位机是否按 10 字节定长帧持续发送数据。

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

## 二次开发建议

- **算法落地**：基于四路 DC/AC 计算 R 值与 SpO₂、心率（PR），并在 UI 上展示数值与异常报警。
- **历史数据**：增加波形/数值的本地存储（如 SwiftData）与导出（CSV/PDF）。
- **断线重连**：`SensorConnection` 增加自动重连与心跳保活。
- **Apple Watch 配套**：基于现有 `WaveformBuffer`/`SensorConnection` 架构，扩展 watchOS 伴侣 App 实时显示关键数值。
- **App Icon / 启动图**：当前 `AppIcon.appiconset` 为占位配置，建议补充实际图标资源。

---

## 已知限制

- 当前仅实现波形显示，**未包含 SpO₂ / 心率的数值计算与报警逻辑**（与 Android 版一致）。
- 数据帧格式（10 字节定长）为硬编码，缺少协议版本协商机制。
- `AppIcon.appiconset` 未包含实际图标图片，需要在 Xcode 中补充。
- 项目未配置签名团队（`CODE_SIGN_STYLE = Automatic`），首次运行需在 Xcode 中选择开发者账号。

---

## 许可与免责声明

本项目为本科毕业设计配套教学/研究用途源码，仅供学习与算法验证参考。

> ⚠️ 本软件**不是医疗器械**，输出结果不得用于任何临床诊断或健康决策。如需用于医疗场景，必须满足相应法规与认证要求。

仓库未附带显式许可证；如需复用或二次发布，请先联系作者确认授权。
