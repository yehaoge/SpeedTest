# 网络测速 SpeedTest

一款简洁好看的 iOS 网络测速 App，SwiftUI 单文件实现，支持中文 / English，支持 iOS 15 及以上系统安装。
A clean, good-looking iOS network speed test app, built as a single SwiftUI file, in Chinese and English. Requires iOS 15 or later.

<p align="center">
  <img src="IMG_0511.jpeg" width="260" alt="网络测速界面预览 / SpeedTest preview">
  <img src="IMG_0512.jpeg" width="260" alt="网络测速界面预览 / SpeedTest preview">
  <img src="IMG_0513.jpeg" width="260" alt="网络测速界面预览 / SpeedTest preview">
</p>

---

## 中文介绍

### 功能

- **下载速度测试**：多连接并行下载并计时（10 秒，预热不计，结果为去极值平均），跑满带宽，仪表盘刻度支持到 2500 Mbps
- **上传速度测试**：多连接并行上传（10 秒，预热不计，结果为去极值平均），实时计算上行速率
- **延迟（Ping）、抖动与丢包率**：TCP 握手延迟，自动选最快线路，50 次采样去掉尖峰，数字又快又稳；失败重试后才计丢包
- **实时仪表盘动画**：测速时弧线平滑转动，各阶段颜色不同，带进度条；测到一半可随时点「停止测速」
- **单位切换**：Mbps / MB/s 一键切换（1 MB/s = 8 Mbps），仪表盘、指标卡片、历史记录同步换算，选择会被记住
- **节点选择**（下拉菜单）：
  - 国内节点 · 自动 / 中国移动 / 中国联通 / 中国电信：先测全部线路延迟，下载、上传、延迟都优先最快路线；下载走华为云、清华、南大、浙大四镜像加三网各地区节点并行，上传走三网节点加 Cloudflare 兜底，国内自动另带全球线路兜底，国外 IP 也能测
  - 全球节点 · 自动：先测十四条线路延迟，下载用最快的四条并行，延迟显示最快线路
  - 全球节点也可单独选：Cloudflare、香港、台湾、日本、韩国、新加坡、澳大利亚、美国、加拿大、德国、荷兰、瑞典、印度、以色列、芬兰、波兰、意大利、土耳其、西班牙、英国；其中日本 5 条、韩国 2 条、新加坡 6 条、澳大利亚 7 条、美国 7 条、加拿大 6 条地区线路，延迟全部探测，下载、上传优先最快路线，上传带 Cloudflare 兜底
- **网络信息**：连接方式（Wi-Fi / 蜂窝 / 有线）、蜂窝制式（5G / LTE）、局域网 IP、子网掩码、公网 IPv4 / IPv6、出口地区与节点
- **IP 和手机号码归属地**：自动显示 IP 归属地（国家 · 省 · 市）与运营商；点归属地一行可打开查询页，输入任意 IP 查询归属地、运营商与 ASN，也可查询手机号码归属地与运营商，国际号码带 + 区号可识别国家
- **历史记录**：每次结果自动保存（含丢包率），带趋势折线图与最高 / 最低 / 平均速度、稳定性评级，可清空，也可长按删除单条
- **中英文界面**：跟随系统 / 中文 / English，右上角地球图标切换
- **刷新按钮**：重新获取 IP 与归属地信息，点击后转圈提示
- **关于页面**：右上角 ⓘ 查看版本与软件介绍，介绍文字可在框内滚动查看
- **自定义图标**：白色仪表盘图标

### 使用说明

国内节点下载走华为云、清华、南大、浙大四镜像加三网各地区节点并行并优先最快路线，上传走三网节点加 Cloudflare 全球线路兜底；全球下载多线路并行、失败自动切换，日本、韩国、新加坡、澳大利亚、美国、加拿大按延迟优先最快路线，上传多路并行并带 Cloudflare 兜底。开着代理或 VPN 时，测到的是代理线路的速度和延迟；想测真实宽带，请关掉代理再测。蜂窝网络测速会消耗较多流量，建议在 Wi-Fi 下使用。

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

- **Download speed test**: parallel connections saturate your bandwidth (10 s, warmup excluded, trimmed-mean result), gauge scale up to 2500 Mbps
- **Upload speed test**: parallel uploads with live upstream rate calculation (10 s, warmup excluded, trimmed-mean result)
- **Ping, jitter & packet loss**: TCP-handshake latency over the fastest route, 50 samples with spikes trimmed; a failure only counts as loss after a retry
- **Live gauge animation**: smooth arc with a different color per phase and a progress bar; tap Stop anytime mid-test
- **Unit toggle**: switch between Mbps and MB/s (1 MB/s = 8 Mbps); gauge, metric cards and history convert together, and your choice is remembered
- **Server selection** (dropdown):
  - China · Auto / China Mobile / China Unicom / China Telecom: all routes are latency-probed first and download, upload and ping all prefer the fastest route; downloads run over the Huawei Cloud, Tsinghua, Nanjing and Zhejiang university mirrors plus carrier nodes across regions in parallel, uploads run over carrier nodes with a Cloudflare fallback, and China · Auto also carries a global fallback so it works from a non-China IP
  - Global · Auto: probes fourteen routes first, downloads over the four fastest in parallel, and shows the fastest route's latency
  - Or pick a single global node — Cloudflare, Hong Kong, Taiwan, Japan, Korea, Singapore, Australia, USA, Canada, Germany, Netherlands, Sweden, India, Israel, Finland, Poland, Italy, Turkey, Spain or United Kingdom; Japan (5 routes), Korea (2), Singapore (6), Australia (7), USA (7) and Canada (6) probe every regional route and prefer the fastest for download and upload, with a Cloudflare upload fallback
- **Network info**: connection type (Wi-Fi / cellular / ethernet), cellular type (5G / LTE), local IP, subnet mask, public IPv4 / IPv6, exit region and node
- **IP & phone lookup**: your IP location (country · region · city) and ISP shown automatically; tap the location row to look up any IP's location, ISP and ASN, or a phone number's location and carrier, with + country codes recognized
- **History**: every result is saved automatically (including packet loss) with a trend chart, max / min / average speed and a stability rating; clear all or long-press to delete a single entry
- **Bilingual UI**: System / 中文 / English, switchable via the globe icon
- **Refresh button**: re-checks your IP and location info with a spinning indicator
- **About page**: tap the ⓘ icon for the version and an introduction that scrolls inside its box
- **Custom icon**: white speedometer gauge

### Notes

China servers download from four domestic mirrors (Huawei Cloud, Tsinghua, Nanjing University, Zhejiang University) plus carrier nodes across regions in parallel, preferring the fastest route, and upload via carrier nodes with a Cloudflare global fallback; Global downloads run over many routes in parallel with automatic failover; Japan, Korea, Singapore, Australia, USA and Canada prefer their fastest route by latency, and uploads run many streams in parallel with a Cloudflare fallback. With a proxy or VPN on, you measure the proxy route; turn it off to measure your real connection. Testing on cellular uses a lot of data, so Wi-Fi is recommended.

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
