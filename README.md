# 网络测速 SpeedTest

一款简洁好看的 iOS 网络测速 App，SwiftUI 单文件实现，支持中文 / English。
A clean, good-looking iOS network speed test app, built as a single SwiftUI file, in Chinese and English.

<p align="center">
  <img src="IMG_0479.jpeg" width="300" alt="网络测速界面预览 / SpeedTest preview">
  <img src="IMG_0481.png" width="300" alt="网络测速界面预览 / SpeedTest preview">
</p>

---

## 中文介绍

### 功能

- **下载速度测试**：多连接并行下载测试文件并计时，跑满带宽
- **上传速度测试**：多连接并行上传，实时计算上行速率
- **延迟（Ping）、抖动与丢包率**：多次采样取平均，抖动与丢包率单独显示
- **实时仪表盘动画**：测速时弧线平滑转动，延迟 / 下载 / 上传 / 完成各阶段颜色不同，带进度条
- **单位切换**：Mbps / MB/s 一键切换（1 MB/s = 8 Mbps），仪表盘、指标卡片、历史记录同步换算，选择会被记住
- **节点切换**：国内节点（自动 / 中国移动 / 中国联通 / 中国电信）与全球节点下拉选择，国内下载走国内镜像双源并行，300 兆宽带也能测满
- **网络信息**：连接方式（Wi-Fi / 蜂窝 / 有线）、蜂窝制式（5G / LTE）、局域网 IP、公网 IP、出口地区与节点
- **历史记录**：每次结果自动保存（含丢包率），带趋势折线图与最高 / 最低 / 平均速度、稳定性评级，可清空，也可长按删除单条
- **中英文界面**：跟随系统 / 中文 / English，右上角地球图标切换
- **刷新按钮**：重新获取 IP 信息，点击后转圈提示
- **关于页面**：右上角 ⓘ 查看版本与说明，可点击跳转到本仓库
- **自定义图标**：白色仪表盘图标

### 使用说明

国内节点下载走国内镜像（华为云 + 清华）双源并行，上传走全球节点；全球节点走 Cloudflare 全球网络。开着代理或 VPN 时，测到的是代理线路的速度和延迟；想测真实宽带，请关掉代理再测。

### 编译方法

本项目用 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 生成 Xcode 工程，源码只有一个文件：`SpeedTest/SpeedTestApp.swift`，最低支持 iOS 15。注意：`project.yml` 和 `.github/workflows/build.yml` 必须放在仓库根目录，不要再套一层文件夹。

**方式一：GitHub Actions 自动编译（推荐）**

推送到 `main` 分支后，`.github/workflows/build.yml` 会在 macOS 上自动编译未签名 IPA，编译完成后在 Actions 页面的 Artifacts 里下载 `SpeedTest-ipa`，解压得到 `SpeedTest.ipa`。

**方式二：本地 Xcode**

```bash
brew install xcodegen
xcodegen generate
open SpeedTest.xcodeproj
```

### 安装

编译出的 IPA 未签名，需要用自己的 Apple ID 签名后安装，AltStore 或 Sideloadly 均可。免费 Apple ID 签名有效期 7 天，过期重新签名即可，无需任何额外权限。

---

## English

### Features

- **Download speed test**: parallel connections download a test file against the clock to saturate your bandwidth
- **Upload speed test**: parallel uploads with live upstream rate calculation
- **Ping, jitter & packet loss**: averaged over multiple samples, jitter and loss shown separately
- **Live gauge animation**: smooth arc animation while testing, with a different color and progress bar for each phase (ping / download / upload / done)
- **Unit toggle**: switch between Mbps and MB/s (1 MB/s = 8 Mbps); the gauge, metric cards and history all convert together, and your choice is remembered
- **Server switch**: China servers (Auto / China Mobile / China Unicom / China Telecom) or Global, via dropdown; domestic download uses dual mirrors and saturates 300 Mbps broadband
- **Network info**: connection type (Wi-Fi / cellular / ethernet), cellular type (5G / LTE), local IP, public IP, exit region and node
- **History**: every result is saved automatically (including packet loss) with a trend chart, max / min / average speed and a stability rating; clear all or long-press to delete a single entry
- **Bilingual UI**: System / 中文 / English, switchable via the globe icon
- **Refresh button**: re-checks your IP info with a spinning indicator
- **About page**: tap the ⓘ icon for version and notes, with a link back to this repository
- **Custom icon**: white speedometer gauge

### Notes

China servers download from domestic mirrors (Huawei Cloud + Tsinghua) in parallel and upload via the global node; Global runs against Cloudflare. With a proxy or VPN on, you measure the proxy route; turn it off to measure your real connection.

### Building

The Xcode project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen). The whole app is one file, `SpeedTest/SpeedTestApp.swift`, targeting iOS 15+. Note: `project.yml` and `.github/workflows/build.yml` must sit at the repository root, not inside an extra folder.

**Option 1: GitHub Actions (recommended)**

Pushing to `main` triggers `.github/workflows/build.yml`, which builds an unsigned IPA on macOS. Download `SpeedTest-ipa` from the Artifacts section of the Actions run and unzip it to get `SpeedTest.ipa`.

**Option 2: Local Xcode**

```bash
brew install xcodegen
xcodegen generate
open SpeedTest.xcodeproj
```

### Installing

The IPA is unsigned. Sign it with your own Apple ID using AltStore or Sideloadly. A free Apple ID works (7-day validity, just re-sign when it expires); no extra entitlements are needed.
