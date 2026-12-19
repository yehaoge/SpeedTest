//
//  SpeedTestApp.swift
//  网络测速 / Speed Test（单文件版，iOS 15+，中文 / English）
//
//  使用方法：
//  1. Xcode 新建 iOS App（Interface: SwiftUI, Language: Swift）
//  2. 删除自动生成的 XXXApp.swift 和 ContentView.swift，把本文件拖进项目
//  3. 无需任何额外权限，免费 Apple ID 即可自签运行
//

import SwiftUI
import UIKit
import Network
import CoreTelephony
import CoreLocation
import CoreMotion
import Compression
import Foundation
import Darwin
import CoreFoundation
import SafariServices

// MARK: - App 入口

@main
struct SpeedTestApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

// MARK: - 多语言（中文 / English，默认跟随系统）

enum Lang { case zh, en }

enum AppLanguage: String, CaseIterable, Identifiable {
    case system, zh, en
    var id: String { rawValue }
}

enum K: Hashable {
    case title, connection, localIP, subnetMask, publicIP, publicIPv6, regionNode, cellularTech
    case ipLocation, ipPhoneQuery, ipQueryTitle, ipInputHint, query, querying, queryFailed, isp, asn
    case phoneQueryTitle, phoneInputHint, phoneLocation, phoneFailed, phoneNumber, ipSectionTitle
    case connChecking, connNone, connWifi, connCellular, connWired, connOther
    case phaseIdle, phasePing, phaseDownload, phaseUpload, phaseDone
    case download, upload, latency, jitter
    case start, running, stop, again
    case history, clear, noHistory, deleteItem, time, type, ipPrefix
    case testFailed, language, langSystem, unit
    case about, done, versionLabel, aboutFeatures, aboutNote, authorQQ, supportAuthor
    case statsMax, statsMin, statsAvg, stability, stableGood, stableOk, stableBad
    case liveCurve, loss, node, nodeChinaAuto, nodeMobile, nodeUnicom, nodeTelecom, nodeBroadnet, nodeEducation
    case nodeGlobal, nodeGlobalCloudflare, nodeGlobalTokyo, nodeGlobalSeoul
    case nodeGlobalSingapore, nodeGlobalSydney, nodeGlobalLosAngeles
    case nodeGlobalHongKong, nodeGlobalMacau, nodeGlobalTaiwan, nodeGlobalCanada
    case nodeGlobalGermany, nodeGlobalNetherlands, nodeGlobalSweden, nodeGlobalIndia, nodeGlobalIsrael, nodeGlobalFinland, nodeGlobalPoland, nodeGlobalItaly, nodeGlobalTurkey, nodeGlobalSpain, nodeGlobalUK, nodeGlobalPakistan
}

final class LanguageManager: ObservableObject {
    private let key = "app.language"

    @Published var setting: AppLanguage {
        didSet { UserDefaults.standard.set(setting.rawValue, forKey: key) }
    }

    init() {
        let saved = UserDefaults.standard.string(forKey: "app.language") ?? ""
        setting = AppLanguage(rawValue: saved) ?? .system
    }

    // 实际使用的语言：选"跟随系统"时按系统首选语言判断，中文系统用中文，其余用英文
    var lang: Lang {
        switch setting {
        case .zh: return .zh
        case .en: return .en
        case .system:
            let code = Locale.preferredLanguages.first ?? "en"
            return code.hasPrefix("zh") ? .zh : .en
        }
    }

    var locale: Locale { Locale(identifier: lang == .zh ? "zh_CN" : "en_US") }

    func t(_ k: K) -> String {
        guard let pair = Self.table[k] else { return "" }
        return lang == .zh ? pair.zh : pair.en
    }

    func name(of l: AppLanguage) -> String {
        switch l {
        case .system: return t(.langSystem)
        case .zh: return "中文"
        case .en: return "English"
        }
    }

    private typealias Pair = (zh: String, en: String)

    private static let table: [K: Pair] = [
        .title: ("网络测速", "Speed Test"),
        .connection: ("连接方式", "Connection"),
        .localIP: ("局域网 IP", "Local IP"),
        .subnetMask: ("子网掩码", "Subnet Mask"),
        .publicIP: ("公网 IPv4", "Public IPv4"),
        .publicIPv6: ("公网 IPv6", "Public IPv6"),
        .regionNode: ("出口地区 / 节点", "Region / Server"),
        .ipLocation: ("IP 归属地", "IP Location"),
        .ipPhoneQuery: ("IP 和手机号归属地查询", "IP & Phone Lookup"),
        .ipQueryTitle: ("IP 和手机号码归属地查询", "IP & Phone Lookup"),
        .phoneQueryTitle: ("手机号码归属地查询", "Phone Number Lookup"),
        .phoneInputHint: ("输入手机号码", "Enter a phone number"),
        .phoneLocation: ("手机归属地", "Phone Location"),
        .phoneFailed: ("查询失败，检查号码是否正确", "Lookup failed, check the number"),
        .phoneNumber: ("手机号码", "Phone Number"),
        .ipSectionTitle: ("IP 地址归属地查询", "IP Address Lookup"),
        .ipInputHint: ("输入 IP 地址", "Enter an IP address"),
        .query: ("查询", "Look Up"),
        .querying: ("查询中…", "Looking up…"),
        .queryFailed: ("查询失败，检查 IP 是否正确", "Lookup failed, check the IP"),
        .isp: ("运营商", "ISP"),
        .asn: ("ASN", "ASN"),
        .cellularTech: ("蜂窝制式", "Cellular"),
        .statsMax: ("最高", "Max"),
        .statsMin: ("最低", "Min"),
        .statsAvg: ("平均", "Avg"),
        .stability: ("稳定性", "Stability"),
        .stableGood: ("很稳定", "Very stable"),
        .stableOk: ("比较稳定", "Fairly stable"),
        .stableBad: ("波动较大", "Unstable"),
        .liveCurve: ("实时速度曲线", "Live Speed"),
        .loss: ("丢包", "Loss"),
        .node: ("测速节点", "Server"),
        .nodeChinaAuto: ("国内节点 · 自动", "China · Auto"),
        .nodeMobile: ("国内节点 · 中国移动", "China Mobile"),
        .nodeUnicom: ("国内节点 · 中国联通", "China Unicom"),
        .nodeTelecom: ("国内节点 · 中国电信", "China Telecom"),
        .nodeBroadnet: ("国内节点 · 中国广电", "China Broadnet"),
        .nodeEducation: ("国内节点 · 中国教育网", "China Education Network"),
        .nodeGlobal: ("全球节点 · 自动", "Global · Auto"),
        .nodeGlobalCloudflare: ("全球节点 · Cloudflare", "Global · Cloudflare"),
        .nodeGlobalTokyo: ("全球节点 · 日本", "Global · Japan"),
        .nodeGlobalSeoul: ("全球节点 · 韩国", "Global · Korea"),
        .nodeGlobalSingapore: ("全球节点 · 新加坡", "Global · Singapore"),
        .nodeGlobalSydney: ("全球节点 · 澳大利亚", "Global · Australia"),
        .nodeGlobalLosAngeles: ("全球节点 · 美国", "Global · USA"),
        .nodeGlobalHongKong: ("全球节点 · 香港", "Global · Hong Kong"),
        .nodeGlobalMacau: ("全球节点 · 澳门", "Global · Macau"),
        .nodeGlobalTaiwan: ("全球节点 · 台湾", "Global · Taiwan"),
        .nodeGlobalCanada: ("全球节点 · 加拿大", "Global · Canada"),
        .nodeGlobalGermany: ("全球节点 · 德国", "Global · Germany"),
        .nodeGlobalNetherlands: ("全球节点 · 荷兰", "Global · Netherlands"),
        .nodeGlobalSweden: ("全球节点 · 瑞典", "Global · Sweden"),
        .nodeGlobalIndia: ("全球节点 · 印度", "Global · India"),
        .nodeGlobalIsrael: ("全球节点 · 以色列", "Global · Israel"),
        .nodeGlobalFinland: ("全球节点 · 芬兰", "Global · Finland"),
        .nodeGlobalPoland: ("全球节点 · 波兰", "Global · Poland"),
        .nodeGlobalItaly: ("全球节点 · 意大利", "Global · Italy"),
        .nodeGlobalTurkey: ("全球节点 · 土耳其", "Global · Turkey"),
        .nodeGlobalSpain: ("全球节点 · 西班牙", "Global · Spain"),
        .nodeGlobalUK: ("全球节点 · 英国", "Global · United Kingdom"),
        .nodeGlobalPakistan: ("全球节点 · 巴基斯坦", "Global · Pakistan"),
        .connChecking: ("检测中…", "Checking…"),
        .connNone: ("未连接", "Offline"),
        .connWifi: ("Wi-Fi", "Wi-Fi"),
        .connCellular: ("蜂窝网络", "Cellular"),
        .connWired: ("有线网络", "Ethernet"),
        .connOther: ("其他", "Other"),
        .phaseIdle: ("准备就绪", "Ready"),
        .phasePing: ("测试延迟…", "Testing latency…"),
        .phaseDownload: ("测试下载…", "Testing download…"),
        .phaseUpload: ("测试上传…", "Testing upload…"),
        .phaseDone: ("测试完成", "Test complete"),
        .download: ("下载", "Download"),
        .upload: ("上传", "Upload"),
        .latency: ("延迟", "Ping"),
        .jitter: ("抖动", "Jitter"),
        .start: ("开始测速", "Start Test"),
        .running: ("测试中…", "Testing…"),
        .stop: ("停止测速", "Stop"),
        .again: ("重新测速", "Test Again"),
        .history: ("历史记录", "History"),
        .clear: ("清空", "Clear"),
        .noHistory: ("还没有测试记录", "No test results yet"),
        .deleteItem: ("删除这条", "Delete"),
        .time: ("时间", "Time"),
        .type: ("类型", "Type"),
        .ipPrefix: ("IP：", "IP: "),
        .testFailed: ("测试失败：请检查网络连接", "Test failed. Please check your network connection."),
        .language: ("语言", "Language"),
        .langSystem: ("跟随系统", "System"),
        .unit: ("单位", "Unit"),
        .about: ("关于", "About"),
        .done: ("完成", "Done"),
        .versionLabel: ("版本", "Version"),
        .aboutFeatures: (
            "「网络测速」是一款简洁的 iOS 网络测速工具，最高支持 5000 Mbps（5 Gbps）高速网络测试。可检测下载、上传、延迟、抖动与丢包，界面干净清爽，无多余干扰。\n\n• 实时仪表盘：测速过程动态显示，中途可随时停止\n• 多节点选择：国内自动 / 移动 / 联通 / 电信 / 广电 / 教育网；全球自动及香港、澳门、台湾、日本、韩国、新加坡、澳大利亚、美国、加拿大、德国、荷兰、瑞典、印度、以色列、芬兰、波兰、意大利、土耳其、西班牙、英国、巴基斯坦等节点，台湾 63 个、香港 27 个，国内自动 152 个节点，全部优先最快路线\n• 网络信息：连接方式、蜂窝制式、局域网 IP、子网掩码、公网 IPv4 / IPv6、出口地区、运营商、位置、GPS 经纬度与海拔\n• IP 和手机号码归属地：自动显示 IP 归属地与运营商，点一下可查询任意 IP 和手机号码，国际号码带 + 区号可识别国家，国内 IP 和手机号码都可以离线查询\n• 历史记录：自动保存，趋势图对比最高 / 最低 / 平均与稳定性\n• Mbps / MB/s 单位切换，中英文切换",
            "Speed Test measures download, upload, ping, jitter and packet loss in one run.\n\n• Live gauge with tap-to-stop during a test\n• Many servers: China Auto / Mobile / Unicom / Telecom / Broadnet / Education; Global Auto plus Hong Kong, Macau, Taiwan, Japan, Korea, Singapore, Australia, USA, Canada, Germany, Netherlands, Sweden, India, Israel, Finland, Poland, Italy, Turkey, Spain, United Kingdom, Pakistan and more, fastest route first\n• Network info: connection type, cellular radio, local IP, subnet mask, public IPv4 / IPv6, exit region, ISP, place, GPS coordinates and altitude\n• IP & phone lookup: your IP location and ISP shown automatically; tap to look up any IP or phone number, with + country codes recognized\n• History saved automatically with a trend chart and max / min / average stats\n• Mbps / MB/s units and Chinese / English language"
        ),
        .authorQQ: ("关注作者", "Follow the Author"),
        .supportAuthor: ("支持作者", "Support the author"),
        .aboutNote: (
            "国内下载走华为云、阿里云、清华、南大、浙大五镜像加移动、联通、电信、广电、教育网各地区节点并行、优先最快路线，上传走国内节点加 Cloudflare 全球线路兜底；全球下载多线路并行、失败自动切换，各国家地区线路全部测延迟，下载、上传优先最快路线，上传带 Cloudflare 兜底，延迟用 118 个延迟专用节点选最快的测平均值，下载上传结果取整个过程仪表盘平均，数字又快又稳。开着代理或 VPN 时，测到的是代理线路的速度和延迟；想测真实宽带，请关掉代理再测。蜂窝网络测速会消耗较多流量，建议在 Wi-Fi 下使用。右上角地球图标切换语言，刷新图标重新获取 IP 信息。",
            "China downloads run over Huawei Cloud, Aliyun, Tsinghua, Nanjing and Zhejiang university mirrors plus carrier nodes across regions in parallel, preferring the fastest route; uploads use carrier nodes with a Cloudflare global fallback; Global downloads run over many routes in parallel with automatic failover; every regional route is probed and the fastest is preferred for download and upload, with a Cloudflare upload fallback; ping uses the fastest of 118 dedicated latency nodes and averages it; download and upload results average the gauge readings, for fast and stable numbers. With a proxy or VPN on, you measure the proxy route; turn it off to measure your real connection. Testing on cellular uses a lot of data, so Wi-Fi is recommended. The globe icon switches language; the refresh icon re-checks your IP info."
        ),
    ]
}

// MARK: - 测速单位（Mbps / MB/s）

enum SpeedUnit: String, CaseIterable, Identifiable {
    case mbps
    case mbs

    var id: String { rawValue }

    var label: String {
        switch self {
        case .mbps: return "Mbps"
        case .mbs: return "MB/s"
        }
    }

    // 内部数据统一存 Mbps，显示时换算（1 MB/s = 8 Mbps）
    func convert(_ mbps: Double) -> Double {
        switch self {
        case .mbps: return mbps
        case .mbs: return mbps / 8
        }
    }
}

// MARK: - 测速节点（全球多节点 / 国内华为云镜像）

enum SpeedNode: String, CaseIterable, Identifiable {
    case chinaAuto      // 国内 · 自动（三家并行）
    case chinaMobile    // 国内 · 中国移动
    case chinaUnicom    // 国内 · 中国联通
    case chinaTelecom   // 国内 · 中国电信
    case chinaBroadnet  // 国内 · 中国广电
    case chinaEducation // 国内 · 中国教育网
    case cloudflare         // 全球 · 自动（多节点并行）
    case globalCloudflare   // 全球 · Cloudflare
    case globalHongKong     // 全球 · 香港
    case globalMacau        // 全球 · 澳门
    case globalTaiwan       // 全球 · 台湾（台北）
    case globalTokyo        // 全球 · 东京
    case globalSeoul        // 全球 · 首尔
    case globalSingapore    // 全球 · 新加坡
    case globalSydney       // 全球 · 悉尼
    case globalLosAngeles   // 全球 · 洛杉矶
    case globalCanada       // 全球 · 加拿大（多伦多+蒙特利尔）
    case globalGermany   // 全球 · 德国
    case globalNetherlands   // 全球 · 荷兰
    case globalSweden   // 全球 · 瑞典
    case globalIndia   // 全球 · 印度
    case globalIsrael   // 全球 · 以色列
    case globalFinland   // 全球 · 芬兰
    case globalPoland   // 全球 · 波兰
    case globalItaly   // 全球 · 意大利
    case globalTurkey   // 全球 · 土耳其
    case globalSpain   // 全球 · 西班牙
    case globalUK   // 全球 · 英国（伦敦）
    case globalPakistan   // 全球 · 巴基斯坦

    var id: String { rawValue }
    var isChina: Bool {
        switch self {
        case .chinaAuto, .chinaMobile, .chinaUnicom, .chinaTelecom, .chinaBroadnet, .chinaEducation: return true
        default: return false
        }
    }

    var labelKey: K {
        switch self {
        case .chinaAuto: return .nodeChinaAuto
        case .chinaMobile: return .nodeMobile
        case .chinaUnicom: return .nodeUnicom
        case .chinaTelecom: return .nodeTelecom
        case .chinaBroadnet: return .nodeBroadnet
        case .chinaEducation: return .nodeEducation
        case .cloudflare: return .nodeGlobal
        case .globalCloudflare: return .nodeGlobalCloudflare
        case .globalTokyo: return .nodeGlobalTokyo
        case .globalSeoul: return .nodeGlobalSeoul
        case .globalSingapore: return .nodeGlobalSingapore
        case .globalSydney: return .nodeGlobalSydney
        case .globalLosAngeles: return .nodeGlobalLosAngeles
        case .globalHongKong: return .nodeGlobalHongKong
        case .globalMacau: return .nodeGlobalMacau
        case .globalTaiwan: return .nodeGlobalTaiwan
        case .globalCanada: return .nodeGlobalCanada
        case .globalGermany: return .nodeGlobalGermany
        case .globalNetherlands: return .nodeGlobalNetherlands
        case .globalSweden: return .nodeGlobalSweden
        case .globalIndia: return .nodeGlobalIndia
        case .globalIsrael: return .nodeGlobalIsrael
        case .globalFinland: return .nodeGlobalFinland
        case .globalPoland: return .nodeGlobalPoland
        case .globalItaly: return .nodeGlobalItaly
        case .globalTurkey: return .nodeGlobalTurkey
        case .globalSpain: return .nodeGlobalSpain
        case .globalUK: return .nodeGlobalUK
        case .globalPakistan: return .nodeGlobalPakistan
        }
    }

    // 下载源：国内多镜像并行（华为云 + 清华 + 南大 + 浙大）；全球多地区节点并行，避免单节点限速
    var downloadURLs: [String] {
        if isChina {
            var urls = [
                "https://mirrors.huaweicloud.com/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
                "https://mirrors.aliyun.com/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
                "https://mirrors.tuna.tsinghua.edu.cn/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
                "https://mirror.nju.edu.cn/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
                "https://mirrors.zju.edu.cn/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
            ]
            if self == .chinaMobile {
                urls += [
                    "https://csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest.jsqiuying.com:8080/download?size=8000000",
                    "https://speedtest.139play.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://node-112-45-112-83.speedtest.cn:51090/download?size=8000000",
                    "https://speedtest1.sc.chinamobile.com:8080/download?size=8000000",
                    "https://node-183-213-92-194.speedtest.cn:51090/download?size=8000000",
                    "https://node-183-213-92-198.speedtest.cn:51090/download?size=8000000",
                    "https://5g.shunicomtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "http://speedtest.jsqiuying.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                ]
            }
            if self == .chinaUnicom {
                urls += [
                    "https://node-36-250-1-90.speedtest.cn:51090/download?size=8000000",
                    "https://node-124-160-78-98.speedtest.cn:51090/download?size=8000000",
                    "https://node-124-93-198-18.speedtest.cn:51090/download?size=8000000",
                    "https://node-218-26-162-114.speedtest.cn:51090/download?size=8000000",
                    "https://cuscspeed.169ol.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://node-221-10-136-162.speedtest.cn:51090/download?size=8000000",
                    "https://5g.shunicomtest.com.prod.hosts.ooklaserver.net:8088/download?size=8000000",
                    "https://beijing.unicomtest.com:8080/download?size=8000000",
                    "https://node-218-25-6-190.speedtest.cn:51090/download?size=8000000",
                    "https://server-24447.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://mobile.shunicomtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "http://mycuspeed.169ol.com:8080/download?size=8000000",
                    "http://mycuspeed.169ol.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "http://beijing.unicomtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "http://36.250.1.90:8080/download?size=8000000",
                ]
            }
            if self == .chinaTelecom {
                urls += [
                    "https://5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://node-59-175-206-86.speedtest.cn:51090/download?size=8000000",
                    "https://vipspeedtest8.wuhan.net.cn:8080/download?size=8000000",
                    "https://node-219-150-218-123.speedtest.cn:51090/download?size=8000000",
                    "https://node-125-76-88-10.speedtest.cn:51090/download?size=8000000",
                    "https://node-58-49-35-34.speedtest.cn:51090/download?size=8000000",
                    "https://speedtest1.online.sh.cn:8080/download?size=8000000",
                    "https://node-117-91-186-195.speedtest.cn:51090/download?size=8000000",
                    "http://speedtest1.sc.189.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "http://hntelecom5g.cn:8080/download?size=8000000",
                ]
}
            if self == .chinaBroadnet {
                urls += [
                    "https://node-111-42-93-106.speedtest.cn:51090/download?size=8000000",
                    "https://node-111-42-93-105.speedtest.cn:51090/download?size=8000000",
                    "https://speedtest1.cqccn.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                ]
            }
            if self == .chinaEducation {
                urls += ["https://speedtest.dukekunshan.edu.cn:8080/download?size=8000000"]
            }
            return urls
        }
        switch self {
        case .globalCloudflare:
            return ["https://speed.cloudflare.com/__down?bytes=8000000"]
        case .globalTokyo:
            return ["https://hnd-jp-ping.vultr.com/vultr.com.100MB.bin",
                    "http://speedtest.tyo11.jp.leaseweb.net/100mb.bin",
                    "https://ookla.mbspeed.net:8080/download?size=8000000",
                    "https://ookla2.mbspeed.net:8080/download?size=8000000",
                    "https://speed.udx.icscoe.jp:8080/download?size=8000000"]
        case .globalSeoul:
            return ["https://sel-kor-ping.vultr.com/vultr.com.100MB.bin",
                    "https://server-67564.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalSingapore:
            return ["https://sgp-ping.vultr.com/vultr.com.100MB.bin",
                    "http://speedtest.sin1.sg.leaseweb.net/100mb.bin",
                    "https://speedtest.singnet.com.sg.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://m1speedtest1.m1net.com.sg:8080/download?size=8000000",
                    "https://speedtest.myrepublic.com.sg:8080/download?size=8000000",
                    "https://speedtest10.vqbn.com.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalSydney:
            return ["https://syd-au-ping.vultr.com/vultr.com.100MB.bin",
                    "http://speedtest.syd12.au.leaseweb.net/100mb.bin",
                    "https://syd1.speedtest.telstra.net:8080/download?size=8000000",
                    "https://mel1.speedtest.telstra.net:8080/download?size=8000000",
                    "https://brs1.speedtest.telstra.net:8080/download?size=8000000",
                    "https://per1.speedtest.telstra.net:8080/download?size=8000000",
                    "https://speedtest-sydney.optusnet.com.au:8080/download?size=8000000"]
        case .globalLosAngeles:
            return ["https://lax-ca-us-ping.vultr.com/vultr.com.100MB.bin",
                    "http://speedtest.lax12.us.leaseweb.net/100mb.bin",
                    "https://seattle.speedtest.centurylink.net:8080/download?size=8000000",
                    "https://speedtest.sjc.sonic.net:8080/download?size=8000000",
                    "https://denver.speedtest.centurylink.net:8080/download?size=8000000",
                    "https://speedtest.iad.fdcservers.net:8080/download?size=8000000",
                    "https://speedtest03.bluestreamfiber.net.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalHongKong:
            return ["http://speedtest.hkg12.hk.leaseweb.net/100mb.bin"]
        case .globalMacau:
            return ["https://speedtest1.chinatelecom.com.mo:8080/download?size=8000000",
                    "https://speedtest2.mtel.mo:8080/download?size=8000000"]
        case .globalTaiwan:
            return ["https://lg.tw.psychz.net/200MB.test",
                    "https://tpv3-1.speedtest.idv.tw:8080/download?size=8000000",
                    "https://tp1.chtm.hinet.net:8080/download?size=8000000",
                    "https://spt1.seed.net.tw:8080/download?size=8000000"]
        case .globalCanada:
            return ["https://tor-ca-ping.vultr.com/vultr.com.100MB.bin",
                    "http://speedtest.mtl2.ca.leaseweb.net/100mb.bin",
                    "https://toronto.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://calgary.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://stottawa.rogers.com:8080/download?size=8000000"]
        case .globalGermany:
            return ["https://fsn1-speed.hetzner.com/100MB.bin",
                    "http://speedtest.fra1.de.leaseweb.net/100mb.bin",
                    "https://speedtest.internetx.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://hmb-tc.wsqm.telekom-dienste.de:8080/download?size=8000000",
                    "https://speedtest.58243.as.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalNetherlands:
            return ["https://ams-nl-ping.vultr.com/vultr.com.100MB.bin",
                    "http://speedtest.ams1.nl.leaseweb.net/100mb.bin",
                    "https://ams.speedtest.flavius.cloud.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest.ams.t-mobile.nl.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest.dfn.nl:8080/download?size=8000000"]
        case .globalSweden:
            return ["https://sto-se-ping.vultr.com/vultr.com.100MB.bin",
                    "https://sto-gul-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://gbg-shg-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://mmo-spv-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalIndia:
            return ["https://bom-in-ping.vultr.com/vultr.com.100MB.bin",
                    "https://blr-in-ping.vultr.com/vultr.com.100MB.bin",
                    "https://speedtest.logonbroadband.in.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest.worldphone.in:8080/download?size=8000000",
                    "https://speedtest.tnc.vodafoneidea.com:8080/download?size=8000000"]
        case .globalIsrael:
            return ["https://tlv-il-ping.vultr.com/vultr.com.100MB.bin",
                    "https://fibertest.bezeq.co.il:8080/download?size=8000000",
                    "https://speed1.live-mobile.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest-hfa.hotnet.net.il.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalFinland:
            return ["https://hel1-speed.hetzner.com/100MB.bin",
                    "https://hel.speedtest.flavius.cloud.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest2.saunalahti.fi.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest-tampere.lounea.fi.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalPoland:
            return ["https://waw-pl-ping.vultr.com/vultr.com.100MB.bin",
                    "https://war-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://kra-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://gda-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalItaly:
            return ["https://mxp-it-ping.vultr.com/vultr.com.100MB.bin",
                    "https://speedtest.unidata.it.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest1.top-ix.org.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalTurkey:
            return ["https://lg.turkvps.cloud/100MB.bin",
                    "https://speedtest.turk.net:8080/download?size=8000000",
                    "https://speedtest.vodafone.com.tr.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest3.vodafone.com.tr.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalSpain:
            return ["https://mad-es-ping.vultr.com/vultr.com.100MB.bin",
                    "https://testvelocidadmad.orange.es:8080/download?size=8000000",
                    "https://testvelocidadbar.orange.es:8080/download?size=8000000",
                    "https://speedtest-valencia.fibextelecom.net.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalUK:
            return ["https://lon-gb-ping.vultr.com/vultr.com.100MB.bin",
                    "http://speedtest.lon1.uk.leaseweb.net/100mb.bin",
                    "https://speedman.hyperoptic.com:8080/download?size=8000000",
                    "https://ookla.nwip.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "https://speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        case .globalPakistan:
            return ["https://arslantel.online.prod.hosts.ooklaserver.net:8080/download?size=8000000"]
        default:   // 全球 · 自动：十四条线路并行
            return [
                "https://speed.cloudflare.com/__down?bytes=8000000",
                "https://hnd-jp-ping.vultr.com/vultr.com.100MB.bin",
                "https://sel-kor-ping.vultr.com/vultr.com.100MB.bin",
                "https://sgp-ping.vultr.com/vultr.com.100MB.bin",
                "https://syd-au-ping.vultr.com/vultr.com.100MB.bin",
                "https://lax-ca-us-ping.vultr.com/vultr.com.100MB.bin",
                "http://speedtest.hkg12.hk.leaseweb.net/100mb.bin",
                "https://lg.tw.psychz.net/200MB.test",
                "http://speedtest.tyo11.jp.leaseweb.net/100mb.bin",
                "http://speedtest.sin1.sg.leaseweb.net/100mb.bin",
                "http://speedtest.syd12.au.leaseweb.net/100mb.bin",
                "http://speedtest.lax12.us.leaseweb.net/100mb.bin",
                "https://tor-ca-ping.vultr.com/vultr.com.100MB.bin",
                "http://speedtest.mtl2.ca.leaseweb.net/100mb.bin",
            ]
        }
    }

    // 上传源：统一走全球 Cloudflare 节点（国内上传节点跑不满）
    var uploadURLs: [String] {
        let cf = "https://speed.cloudflare.com/__up"
        // 国内上传：Cloudflare 兜底 + 三网国内节点并行
        switch self {
        case .chinaMobile:
            return [cf, cf, cf,
                    "https://csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest.jsqiuying.com:8080/upload",
                    "https://speedtest.139play.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://node-112-45-112-83.speedtest.cn:51090/upload",
                    "https://speedtest1.sc.chinamobile.com:8080/upload",
                    "https://node-183-213-92-194.speedtest.cn:51090/upload",
                    "https://node-183-213-92-198.speedtest.cn:51090/upload",
                    "https://speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "http://speedtest.jsqiuying.com.prod.hosts.ooklaserver.net:8080/upload",]
        case .chinaUnicom:
            return [cf, cf, cf,
                    "https://node-36-250-1-90.speedtest.cn:51090/upload",
                    "https://node-124-160-78-98.speedtest.cn:51090/upload",
                    "https://node-124-93-198-18.speedtest.cn:51090/upload",
                    "https://node-218-26-162-114.speedtest.cn:51090/upload",
                    "https://cuscspeed.169ol.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://node-221-10-136-162.speedtest.cn:51090/upload",
                    "https://5g.shunicomtest.com.prod.hosts.ooklaserver.net:8088/upload",
                    "https://beijing.unicomtest.com:8080/upload",
                    "https://node-218-25-6-190.speedtest.cn:51090/upload",
                    "https://server-24447.prod.hosts.ooklaserver.net:8080/upload",
                    "https://mobile.shunicomtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "http://mycuspeed.169ol.com:8080/upload",
                    "http://mycuspeed.169ol.com.prod.hosts.ooklaserver.net:8080/upload",
                    "http://beijing.unicomtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "http://36.250.1.90:8080/upload",]
        case .chinaTelecom:
            return [cf, cf, cf,
                    "https://5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/upload",
                    "https://4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/upload",
                    "https://cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "https://cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "https://node-59-175-206-86.speedtest.cn:51090/upload",
                    "https://vipspeedtest8.wuhan.net.cn:8080/upload",
                    "https://node-219-150-218-123.speedtest.cn:51090/upload",
                    "https://node-125-76-88-10.speedtest.cn:51090/upload",
                    "https://node-58-49-35-34.speedtest.cn:51090/upload",
                    "https://speedtest1.online.sh.cn:8080/upload",
                    "https://node-117-91-186-195.speedtest.cn:51090/upload",
                    "http://speedtest1.sc.189.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "http://hntelecom5g.cn:8080/upload",]
        case .chinaBroadnet:
            return [cf, cf, cf,
                    "https://node-111-42-93-106.speedtest.cn:51090/upload",
                    "https://node-111-42-93-105.speedtest.cn:51090/upload",
                    "https://speedtest1.cqccn.com.prod.hosts.ooklaserver.net:8080/upload"]
        case .chinaEducation:
            return [cf, cf, cf, "https://speedtest.dukekunshan.edu.cn:8080/upload"]
        case .chinaAuto:
            return [cf, cf, cf,
                    "https://csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://node-36-250-1-90.speedtest.cn:51090/upload",
                    "https://cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest.dukekunshan.edu.cn:8080/upload",
                    "http://5gtest.shangdu.com:8080/upload"]
        case .globalUK:
            return [cf,
                    "https://speedman.hyperoptic.com:8080/upload",
                    "https://ookla.nwip.io.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalPakistan:
            return [cf,
                    "https://arslantel.online.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalSpain:
            return [cf,
                    "https://testvelocidadmad.orange.es:8080/upload",
                    "https://testvelocidadbar.orange.es:8080/upload",
                    "https://speedtest-valencia.fibextelecom.net.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalTurkey:
            return [cf,
                    "https://speedtest.turk.net:8080/upload",
                    "https://speedtest.vodafone.com.tr.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest3.vodafone.com.tr.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalItaly:
            return [cf,
                    "https://speedtest.unidata.it.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest1.top-ix.org.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalPoland:
            return [cf,
                    "https://war-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/upload",
                    "https://kra-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/upload",
                    "https://gda-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalFinland:
            return [cf,
                    "https://hel.speedtest.flavius.cloud.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest2.saunalahti.fi.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest-tampere.lounea.fi.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalIsrael:
            return [cf,
                    "https://fibertest.bezeq.co.il:8080/upload",
                    "https://speed1.live-mobile.net.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest-hfa.hotnet.net.il.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalIndia:
            return [cf,
                    "https://speedtest.logonbroadband.in.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest.worldphone.in:8080/upload",
                    "https://speedtest.tnc.vodafoneidea.com:8080/upload"]
        case .globalSweden:
            return [cf,
                    "https://sto-gul-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/upload",
                    "https://gbg-shg-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/upload",
                    "https://mmo-spv-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalNetherlands:
            return [cf,
                    "https://ams.speedtest.flavius.cloud.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest.ams.t-mobile.nl.prod.hosts.ooklaserver.net:8080/upload",
                    "https://speedtest.dfn.nl:8080/upload"]
        case .globalGermany:
            return [cf,
                    "https://speedtest.internetx.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://hmb-tc.wsqm.telekom-dienste.de:8080/upload",
                    "https://speedtest.58243.as.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalCanada:
            return [cf,
                    "https://toronto.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://calgary.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/upload",
                    "https://stottawa.rogers.com:8080/upload"]
        case .globalLosAngeles:
            return [cf,
                    "https://seattle.speedtest.centurylink.net:8080/upload",
                    "https://speedtest.sjc.sonic.net:8080/upload",
                    "https://denver.speedtest.centurylink.net:8080/upload",
                    "https://speedtest.iad.fdcservers.net:8080/upload",
                    "https://speedtest03.bluestreamfiber.net.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalSydney:
            return [cf,
                    "https://syd1.speedtest.telstra.net:8080/upload",
                    "https://mel1.speedtest.telstra.net:8080/upload",
                    "https://brs1.speedtest.telstra.net:8080/upload",
                    "https://per1.speedtest.telstra.net:8080/upload",
                    "https://speedtest-sydney.optusnet.com.au:8080/upload"]
        case .globalSingapore:
            return [cf,
                    "https://speedtest.singnet.com.sg.prod.hosts.ooklaserver.net:8080/upload",
                    "https://m1speedtest1.m1net.com.sg:8080/upload",
                    "https://speedtest.myrepublic.com.sg:8080/upload",
                    "https://speedtest10.vqbn.com.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalSeoul:
            return [cf,
                    "https://server-67564.prod.hosts.ooklaserver.net:8080/upload"]
        case .globalTokyo:
            return [cf,
                    "https://ookla.mbspeed.net:8080/upload",
                    "https://ookla2.mbspeed.net:8080/upload",
                    "https://speed.udx.icscoe.jp:8080/upload"]
        case .globalTaiwan:
            return [cf,
                    "https://tpv3-1.speedtest.idv.tw:8080/upload",
                    "https://tp1.chtm.hinet.net:8080/upload",
                    "https://spt1.seed.net.tw:8080/upload"]
        default:
            return [cf]
        }
    }

    // 延迟候选：国内用四个镜像站首页（轻量），运行时自动选响应最快的一条线
    var pingCandidates: [String] {
        if isChina {
            return [
                "https://mirrors.huaweicloud.com/",
                "https://mirrors.tuna.tsinghua.edu.cn/",
                "https://mirror.nju.edu.cn/",
                "https://mirrors.zju.edu.cn/",
            ]
        }
        return [pingURL]
    }

    var pingURL: String {
        if isChina {
            return "https://mirrors.huaweicloud.com/"
        }
        switch self {
        case .globalTokyo: return "https://hnd-jp-ping.vultr.com/vultr.com.100MB.bin"
        case .globalSeoul: return "https://sel-kor-ping.vultr.com/vultr.com.100MB.bin"
        case .globalSingapore: return "https://sgp-ping.vultr.com/vultr.com.100MB.bin"
        case .globalSydney: return "https://syd-au-ping.vultr.com/vultr.com.100MB.bin"
        case .globalLosAngeles: return "https://lax-ca-us-ping.vultr.com/vultr.com.100MB.bin"
        case .globalHongKong: return "http://speedtest.hkg12.hk.leaseweb.net/100mb.bin"
        case .globalMacau: return "https://speedtest1.chinatelecom.com.mo:8080/download?size=8000000"
        case .globalTaiwan: return "https://lg.tw.psychz.net/200MB.test"
        case .globalCanada: return "https://tor-ca-ping.vultr.com/vultr.com.100MB.bin"
        case .globalGermany: return "https://fsn1-speed.hetzner.com/100MB.bin"
        case .globalNetherlands: return "https://ams-nl-ping.vultr.com/vultr.com.100MB.bin"
        case .globalSweden: return "https://sto-se-ping.vultr.com/vultr.com.100MB.bin"
        case .globalIndia: return "https://bom-in-ping.vultr.com/vultr.com.100MB.bin"
        case .globalIsrael: return "https://tlv-il-ping.vultr.com/vultr.com.100MB.bin"
        case .globalFinland: return "https://hel1-speed.hetzner.com/100MB.bin"
        case .globalPoland: return "https://waw-pl-ping.vultr.com/vultr.com.100MB.bin"
        case .globalItaly: return "https://mxp-it-ping.vultr.com/vultr.com.100MB.bin"
        case .globalTurkey: return "https://lg.turkvps.cloud/100MB.bin"
        case .globalSpain: return "https://mad-es-ping.vultr.com/vultr.com.100MB.bin"
        case .globalUK: return "https://lon-gb-ping.vultr.com/vultr.com.100MB.bin"
        case .globalPakistan: return "https://arslantel.online.prod.hosts.ooklaserver.net:8080/download?size=8000000"
        default: return "https://speed.cloudflare.com/__down?bytes=0"
        }
    }

    // 文件型节点延迟测试只发 HEAD，避免把 100MB 文件真的下下来
    var pingUsesHead: Bool {
        self != .cloudflare && self != .globalCloudflare
    }
}

// MARK: - 数据模型

struct TestResult: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var download: Double   // Mbps
    var upload: Double     // Mbps
    var ping: Double       // ms
    var jitter: Double     // ms
    var loss: Double?      // 丢包率 %
    var ip: String
}

// MARK: - 线程安全的字节计数器

final class ByteCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var _bytes: Int64 = 0
    private var _stopped = false
    private var _packetSize = 1_000_000   // 包大小动态调节 1MB~25MB
    var packetSize: Int { lock.lock(); defer { lock.unlock() }; return _packetSize }
    func setPacketSize(_ n: Int) { lock.lock(); _packetSize = 1_000_000; lock.unlock() }

    func add(_ n: Int64) { lock.lock(); _bytes += n; lock.unlock() }
    var total: Int64 { lock.lock(); defer { lock.unlock() }; return _bytes }
    func stop() { lock.lock(); _stopped = true; lock.unlock() }
    var stopped: Bool { lock.lock(); defer { lock.unlock() }; return _stopped }
}

// MARK: - 下载 / 上传 Delegate（任务结束后自动续上，保持带宽跑满）

final class DownloadDelegate: NSObject, URLSessionDataDelegate {
    let counter: ByteCounter
    let requests: [URLRequest]
    let shouldContinue: () -> Bool
    private var currentIndex: Int
    private var switchingNode = false

    init(counter: ByteCounter, requests: [URLRequest], startIndex: Int,
         shouldContinue: @escaping () -> Bool) {
        self.counter = counter
        self.requests = requests
        self.currentIndex = startIndex
        self.shouldContinue = shouldContinue
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask,
                    didReceive response: URLResponse,
                    completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            switchingNode = true
            completionHandler(.cancel)
        } else {
            completionHandler(.allow)
        }
    }

    // 按当前包大小改请求：size/bytes 参数或 Range
    func dynamicRequest(_ base: URLRequest) -> URLRequest {
        var req = base
        let size = 100_000_000
        if var url = req.url?.absoluteString {
            for old in ["size=8000000", "size=1000000"] {
                url = url.replacingOccurrences(of: old, with: "size=\(size)")
            }
            for old in ["bytes=8000000", "bytes=1000000"] {
                url = url.replacingOccurrences(of: old, with: "bytes=\(size)")
            }
            req.url = URL(string: url)
        }
        if req.value(forHTTPHeaderField: "Range") != nil {
            req.setValue("bytes=0-\(size - 1)", forHTTPHeaderField: "Range")
        }
        return req
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        counter.add(Int64(data.count))
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard !counter.stopped, shouldContinue() else { return }
        let failed = error != nil || switchingNode
        switchingNode = false
        if failed {
            // 当前节点失败就切到下一个，避免一条线路断了以后一直少一路速度
            currentIndex = (currentIndex + 1) % requests.count
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) { [weak self] in
                guard let self, !self.counter.stopped, self.shouldContinue() else { return }
                session.dataTask(with: self.dynamicRequest(self.requests[self.currentIndex])).resume()
            }
        } else {
            session.dataTask(with: dynamicRequest(requests[currentIndex])).resume()
        }
    }
}

final class UploadDelegate: NSObject, URLSessionTaskDelegate {
    let counter: ByteCounter
    let request: URLRequest
    let payload: Data
    private var payloadCache: [Int: Data] = [:]
    init(counter: ByteCounter, request: URLRequest, payload: Data) {
        self.counter = counter
        self.request = request
        self.payload = payload
    }
    func currentPayload() -> Data {
        let size = counter.packetSize
        if let cached = payloadCache[size] { return cached }
        let data = Data(count: size)
        payloadCache = [size: data]
        return data
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64,
                    totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {
        counter.add(bytesSent)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if error == nil && !counter.stopped {
            session.uploadTask(with: request, from: currentPayload()).resume()
        }
    }
}

// MARK: - 测速引擎

@MainActor
final class SpeedTestEngine: ObservableObject {
    enum Phase {
        case idle, ping, download, upload, done

        var titleKey: K {
            switch self {
            case .idle: return .phaseIdle
            case .ping: return .phasePing
            case .download: return .phaseDownload
            case .upload: return .phaseUpload
            case .done: return .phaseDone
            }
        }

        var color: Color {
            switch self {
            case .idle: return .blue
            case .ping: return .orange
            case .download: return .blue
            case .upload: return .green
            case .done: return .blue
            }
        }
    }

    @Published var phase: Phase = .idle
    @Published var liveSpeed: Double = 0
    @Published var speedHistory: [Double] = []
    @Published var progress: Double = 0
    @Published var download: Double = 0
    @Published var upload: Double = 0
    @Published var ping: Double = 0
    @Published var jitter: Double = 0
    @Published var loss: Double = 0
    @Published var history: [TestResult] = []
    @Published var errorDetail: String?

    private let historyKey = "speedtest.history.v1"
    private let base = "https://speed.cloudflare.com"
    private var node: SpeedNode = .chinaAuto
    private var stopped = false
    private var runGeneration = 0   // 每次开始/停止递增，旧任务靠它自检退出
    private var autoDownloadURLs: [String] = []   // 自动模式选出的最快下载线路
    private var autoUploadURLs: [String] = []     // 国内自动选出的最快上传线路
    private var activeSessions: [URLSession] = []

    func stop() {
        DispatchQueue.main.async { self.liveSpeed = 0; self.progress = 0; self.phase = .idle }
        runGeneration += 1
        stopped = true
        activeSessions.forEach { $0.invalidateAndCancel() }
        activeSessions = []
        phase = .idle
        liveSpeed = 0
        progress = 0
    }
    private let testDuration: TimeInterval = 15

    var isRunning: Bool { phase == .ping || phase == .download || phase == .upload }

    init() { loadHistory() }

    // 完整测试流程
    func start(ip: String, node: SpeedNode) async {
        guard !isRunning else { return }
        runGeneration += 1
        let gen = runGeneration
        stopped = false
        self.node = node
        errorDetail = nil
        download = 0; upload = 0; ping = 0; jitter = 0; loss = 0
        liveSpeed = 0; progress = 0; speedHistory = []
        autoDownloadURLs = []
        autoUploadURLs = []

        do {
            phase = .ping
            try await runPing(gen: gen)
            if stopped || gen != runGeneration { return }

            phase = .download
            liveSpeed = 0
            download = await runThroughput(upload: false, gen: gen)
            if stopped || gen != runGeneration { return }
            liveSpeed = download   // 仪表盘停在最终值，和卡片一致
            try? await Task.sleep(nanoseconds: 200_000_000)
            if stopped || gen != runGeneration { return }

            phase = .upload
            liveSpeed = 0
            upload = await runThroughput(upload: true, gen: gen)
            if stopped || gen != runGeneration { return }
            liveSpeed = upload
            try? await Task.sleep(nanoseconds: 200_000_000)
            if stopped || gen != runGeneration { return }

            progress = 1
            phase = .done
            liveSpeed = 0   // 测完仪表盘清零

            let result = TestResult(date: Date(), download: download, upload: upload,
                                    ping: ping, jitter: jitter, loss: loss, ip: ip)
            history.insert(result, at: 0)
            if history.count > 50 { history.removeLast(history.count - 50) }
            saveHistory()
        } catch {
            errorDetail = error.localizedDescription
            phase = .idle
        }
    }

    // TCP 连接延迟（只测握手往返，不含服务器处理时间）
    private func tcpPing(host: String, port overridePort: UInt16? = nil, timeout: TimeInterval = 3) async -> Double? {
        await withCheckedContinuation { cont in
            // Leaseweb 只有 HTTP 测 80；国内运营商节点在 8080/51090；其余测 443
            let port: NWEndpoint.Port
            if let overridePort { port = NWEndpoint.Port(rawValue: overridePort)! }
            else if host.contains("leaseweb.net") { port = 80 }
            else if host.hasSuffix(".speedtest.cn") { port = 51090 }
            else if host.hasSuffix(".tw")
                    || host.contains("dfn.nl")
                    || host.contains("worldphone.in")
                    || host.contains("vodafoneidea.com")
                    || host.contains("bezeq.co.il")
                    || host.contains("turk.net")
                    || host.contains("orange.es")
                    || host.contains("hyperoptic.com") { port = 8080 }
            else if host.contains("ooklaserver.net") || host.contains("unicomtest.com")
                    || host.contains("zjtelecom.com.cn") || host.contains("jsqiuying.com")
                    || host.contains("139play.com") || host.contains("chinamobile.com")
                    || host.contains("wuhan.net.cn") || host.contains("online.sh.cn")
                    || host.contains("jsinfo.net") || host.contains("shangdu.com")
                    || host.contains("dukekunshan.edu.cn") || host.contains("mbspeed.net")
                    || host.contains("icscoe.jp") || host.contains("m1net.com.sg")
                    || host.contains("myrepublic.com.sg") || host.contains("telstra.net")
                    || host.contains("optusnet.com.au") || host.contains("centurylink.net")
                    || host.contains("sonic.net") || host.contains("fdcservers.net") || host.contains("rogers.com") || host.contains("telekom-dienste.de") { port = 8080 }
            else { port = 443 }
            let conn = NWConnection(host: NWEndpoint.Host(host),
                                    port: port, using: .tcp)
            let queue = DispatchQueue(label: "tcp.ping")
            var resumed = false
            let t0 = CFAbsoluteTimeGetCurrent()
            func finish(_ value: Double?) {
                queue.async {
                    guard !resumed else { return }
                    resumed = true
                    conn.cancel()
                    cont.resume(returning: value)
                }
            }
            conn.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    finish((CFAbsoluteTimeGetCurrent() - t0) * 1000)
                case .failed, .cancelled:
                    finish(nil)
                default:
                    break
                }
            }
            conn.start(queue: queue)
            queue.asyncAfter(deadline: .now() + timeout) { finish(nil) }
        }
    }

    // 延迟与抖动
    private func runPing(gen: Int) async throws {
        // TCP 握手延迟，在候选线路里选最快的一条
        // 国内：多个国内大站；全球自动：Cloudflare + 五个城市选最快；单选城市测该城市
        do {
            let hosts: [String]
            if node == .chinaAuto {
                // 三网全部节点 + 四镜像一起测延迟，选最快的下载、上传和延迟
                hosts = ["www.baidu.com", "www.qq.com", "dns.alidns.com", "mirrors.huaweicloud.com", "mirrors.aliyun.com", "mirrors.tuna.tsinghua.edu.cn", "mirror.nju.edu.cn", "mirrors.zju.edu.cn", "csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net", "speedtest.jsqiuying.com", "speedtest.139play.com.prod.hosts.ooklaserver.net", "node-112-45-112-83.speedtest.cn", "speedtest1.sc.chinamobile.com", "node-183-213-92-194.speedtest.cn", "node-183-213-92-198.speedtest.cn", "node-36-250-1-90.speedtest.cn", "node-124-160-78-98.speedtest.cn", "node-124-93-198-18.speedtest.cn", "node-218-26-162-114.speedtest.cn", "cuscspeed.169ol.com.prod.hosts.ooklaserver.net", "node-221-10-136-162.speedtest.cn", "5g.shunicomtest.com.prod.hosts.ooklaserver.net", "beijing.unicomtest.com", "node-218-25-6-190.speedtest.cn", "server-24447.prod.hosts.ooklaserver.net", "mobile.shunicomtest.com.prod.hosts.ooklaserver.net", "5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net", "4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net", "cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net", "cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net", "node-59-175-206-86.speedtest.cn", "vipspeedtest8.wuhan.net.cn", "node-219-150-218-123.speedtest.cn", "node-125-76-88-10.speedtest.cn", "node-58-49-35-34.speedtest.cn", "speedtest1.online.sh.cn", "node-117-91-186-195.speedtest.cn", "speedtest.dukekunshan.edu.cn", "5gtest.shangdu.com", "test.ustc.edu.cn", "test.nju.edu.cn", "speed.nuaa.edu.cn", "dev.tongji.edu.cn", "speedtest.wasu.cn.prod.hosts.ooklaserver.net", "node-111-42-93-106.speedtest.cn", "node-111-42-93-105.speedtest.cn", "speedtest1.cqccn.com.prod.hosts.ooklaserver.net", "speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net", "speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net", "speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net", "www2.unicomtest.com", "bj3.unicomtest.com", "speedtest1.tj.chinamobile.com", "speedtest3.online.tj.cn", "speedtest1.he.chinamobile.com", "5g.unicomjnwy.com", "speedtest2.sd.huawei.com", "testsx.njgean.com", "nmgspeedtest1.ffcs.cn", "speedtest4.nm.chinamobile.com", "speedtest1.sd.huawei.com", "speedtest3.sd.huawei.com", "speedtest1.ah.chinamobile.com", "5ghenan.ha.chinamobile.com", "speedtest3.nm.chinamobile.com", "speedtest1.ln.chinamobile.com", "speedtest1.jlinfo.jl.cn", "speedtest1.nx.chinamobile.com", "speedtest.nx.chinamobile.com", "nxlt5g.icu", "112.122.10.26", "speedtest1.ah163.com", "speedtest2.ah.chinamobile.com", "4glianyungang1.speedtest.jsinfo.net", "speedtest02.js165.com", "owa.eastcom-sw.com", "speedtest.zjmobile.com", "5gnanjing.speedtest.jsinfo.net", "speedtest1.sn.chinamobile.com", "xatest.wo-xa.com", "speedtest.one-punch.win", "changzhou.bestlink.com.cn", "cmnet-speed.com", "speedtest-dku.oit.duke.edu", "5gtest.hl.chinamobile.com", "113.57.249.2", "vipspeedtest1.wuhan.net.cn", "speedtest.shunicomtest.com", "cmshqzst.com", "speedtest4.sh.chinamobile.com", "ltetest1.139site.com", "hz5gsp2.zj186.com", "122.229.136.10", "lanzhouunicom.com", "speedtest1.gs.chinamobile.com", "speedtest.bajianjun.com", "ltetest3.139site.com", "speedtest.nc.jx.chinamobile.com", "speedtest2.hn.chinamobile.com", "speedtest01.hn165.com", "mygod998.vicp.net", "speedtest02.hn165.com", "speedtest2.cq.chinamobile.com", "speedtest.cqwin.com", "speed.cqtelecom.com.cn", "speedtest1.wangjia.net", "speedtest2.sc.chinamobile.com", "speedtest1.sc.189.cn", "upload1.testspeed.kaopuyun.com", "speedtest1.fj.chinamobile.com", "speedtest1.gz.chinamobile.com", "speedtest1.gzuni.com", "speedtest1.gd.chinamobile.com", "www.gdspeedtest.com", "speedtest.75510010.com", "speedtest3.gd.chinamobile.com", "speedtest1.gx.chinamobile.com", "speed4.gxmenjin.com", "121.31.15.130", "speedtest1.yncuc.net", "speedtest1.hi.chinamobile.com", "speedtest6.xj.chinamobile.com", "4g.xj169.com", "speedtest.open189.net", "speedtest1.xz.chinamobile.com", "speedtest1.sc.189.cn.prod.hosts.ooklaserver.net", "mycuspeed.169ol.com", "hntelecom5g.cn", "beijing.unicomtest.com.prod.hosts.ooklaserver.net", "36.250.1.90", "speedtest.jsqiuying.com.prod.hosts.ooklaserver.net", "mycuspeed.169ol.com.prod.hosts.ooklaserver.net", "speedtest.sz.gd.shunshiidc.com", "speedtest.eastcom.site", "speedtest2.niutk.com", "speedtest.cnscn96655.com", "upload1.testspeed.cdn16.com", "unicomspeedtest.com", "hin-sanya1.netcute.com", "tjrate.tjtele.com", "speed.bajianjun.com", "iptv.tsinghua.edu.cn", "wsus.sjtu.edu.cn", "test6.ustc.edu.cn", "speed.neu.edu.cn", "speed.neu6.edu.cn", "www.lib.whu.edu.cn", "222.28.94.249", "xnfz.seu.edu.cn", "speedtest.shu.edu.cn", "speedtest6.shu.edu.cn", "speedtest.zju.edu.cn"]
            } else if node == .chinaMobile {
                hosts = ["www.baidu.com",
                         "www.qq.com",
                         "dns.alidns.com",
                         "mirrors.huaweicloud.com",
                         "mirrors.tuna.tsinghua.edu.cn",
                         "mirror.nju.edu.cn",
                         "mirrors.zju.edu.cn",
                         "csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net",
                         "speedtest.jsqiuying.com",
                         "speedtest.139play.com.prod.hosts.ooklaserver.net",
                         "node-112-45-112-83.speedtest.cn",
                         "speedtest1.sc.chinamobile.com",
                         "node-183-213-92-194.speedtest.cn",
                         "node-183-213-92-198.speedtest.cn",
                         "speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net",
                         "speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net",
                         "speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net",
                         "speedtest.jsqiuying.com.prod.hosts.ooklaserver.net",
                         "speedtest.sz.gd.shunshiidc.com",
                         "speedtest.eastcom.site"]
            } else if node == .chinaUnicom {
                hosts = ["www.baidu.com",
                         "www.qq.com",
                         "dns.alidns.com",
                         "mirrors.huaweicloud.com",
                         "mirrors.tuna.tsinghua.edu.cn",
                         "mirror.nju.edu.cn",
                         "mirrors.zju.edu.cn",
                         "node-36-250-1-90.speedtest.cn",
                         "node-124-160-78-98.speedtest.cn",
                         "node-124-93-198-18.speedtest.cn",
                         "node-218-26-162-114.speedtest.cn",
                         "cuscspeed.169ol.com.prod.hosts.ooklaserver.net",
                         "node-221-10-136-162.speedtest.cn",
                         "5g.shunicomtest.com.prod.hosts.ooklaserver.net",
                         "beijing.unicomtest.com",
                         "node-218-25-6-190.speedtest.cn",
                         "server-24447.prod.hosts.ooklaserver.net",
                         "mobile.shunicomtest.com.prod.hosts.ooklaserver.net",
                         "mycuspeed.169ol.com",
                         "mycuspeed.169ol.com.prod.hosts.ooklaserver.net",
                         "beijing.unicomtest.com.prod.hosts.ooklaserver.net",
                         "36.250.1.90",
                         "speedtest2.niutk.com",
                         "speedtest.cnscn96655.com",
                         "upload1.testspeed.cdn16.com",
                         "unicomspeedtest.com",
                         "hin-sanya1.netcute.com"]
            } else if node == .chinaTelecom {
                hosts = ["www.baidu.com",
                         "www.qq.com",
                         "dns.alidns.com",
                         "mirrors.huaweicloud.com",
                         "mirrors.tuna.tsinghua.edu.cn",
                         "mirror.nju.edu.cn",
                         "mirrors.zju.edu.cn",
                         "5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net",
                         "4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net",
                         "cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net",
                         "cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net",
                         "node-59-175-206-86.speedtest.cn",
                         "vipspeedtest8.wuhan.net.cn",
                         "node-219-150-218-123.speedtest.cn",
                         "node-125-76-88-10.speedtest.cn",
                         "node-58-49-35-34.speedtest.cn",
                         "speedtest1.online.sh.cn",
                         "node-117-91-186-195.speedtest.cn",
                         "speedtest1.sc.189.cn.prod.hosts.ooklaserver.net",
                         "hntelecom5g.cn",
                         "tjrate.tjtele.com",
                         "speed.bajianjun.com"]
            } else if node == .chinaBroadnet {
                hosts = ["node-111-42-93-106.speedtest.cn", "node-111-42-93-105.speedtest.cn",
                         "speedtest1.cqccn.com.prod.hosts.ooklaserver.net"]
            } else if node == .chinaEducation {
                hosts = ["mirrors.tuna.tsinghua.edu.cn", "mirror.nju.edu.cn",
                         "mirrors.zju.edu.cn", "test.ustc.edu.cn",
                         "test.nju.edu.cn", "speed.nuaa.edu.cn",
                         "dev.tongji.edu.cn", "speedtest.dukekunshan.edu.cn",
                         "iptv.tsinghua.edu.cn",
                         "wsus.sjtu.edu.cn",
                         "test6.ustc.edu.cn",
                         "speed.neu.edu.cn",
                         "speed.neu6.edu.cn",
                         "www.lib.whu.edu.cn",
                         "222.28.94.249",
                         "xnfz.seu.edu.cn",
                         "speedtest.shu.edu.cn",
                         "speedtest6.shu.edu.cn",
                         "speedtest.zju.edu.cn"]
            } else if node.isChina {
                hosts = ["www.baidu.com", "www.qq.com", "dns.alidns.com",
                         "mirrors.huaweicloud.com", "mirrors.tuna.tsinghua.edu.cn"]
            } else {
                switch node {
                case .cloudflare:
                    hosts = ["speed.cloudflare.com", "hnd-jp-ping.vultr.com",
                             "sel-kor-ping.vultr.com", "sgp-ping.vultr.com",
                             "syd-au-ping.vultr.com", "lax-ca-us-ping.vultr.com",
                             "speedtest.hkg12.hk.leaseweb.net", "lg.tw.psychz.net",
                             "tor-ca-ping.vultr.com",
                             "speedtest.tyo11.jp.leaseweb.net",
                             "speedtest.sin1.sg.leaseweb.net",
                             "speedtest.syd12.au.leaseweb.net",
                             "speedtest.lax12.us.leaseweb.net",
                             "speedtest.mtl2.ca.leaseweb.net",
                             "ookla.mbspeed.net",
                             "speed.udx.icscoe.jp",
                             "server-67564.prod.hosts.ooklaserver.net",
                             "speedtest.singnet.com.sg.prod.hosts.ooklaserver.net",
                             "m1speedtest1.m1net.com.sg",
                             "tpv3-1.speedtest.idv.tw",
                             "tp1.chtm.hinet.net",
                             "spt1.seed.net.tw",
                             "syd1.speedtest.telstra.net",
                             "seattle.speedtest.centurylink.net",
                             "speedtest.sjc.sonic.net",
                             "vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net",
                             "toronto.speedtest.telus.com.prod.hosts.ooklaserver.net",
                             "lon-gb-ping.vultr.com", "speedtest.lon1.uk.leaseweb.net",
                             "speedman.hyperoptic.com",
                             "ookla.nwip.io.prod.hosts.ooklaserver.net",
                             "speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net",
                             "lon-gb-ping.vultr.com", "speedtest.lon1.uk.leaseweb.net", "speedman.hyperoptic.com", "ookla.nwip.io.prod.hosts.ooklaserver.net", "speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net", "mad-es-ping.vultr.com", "testvelocidadmad.orange.es", "testvelocidadbar.orange.es", "speedtest-valencia.fibextelecom.net.prod.hosts.ooklaserver.net", "lg.turkvps.cloud", "speedtest.turk.net", "speedtest.vodafone.com.tr.prod.hosts.ooklaserver.net", "speedtest3.vodafone.com.tr.prod.hosts.ooklaserver.net", "mxp-it-ping.vultr.com", "speedtest.unidata.it.prod.hosts.ooklaserver.net", "speedtest1.top-ix.org.prod.hosts.ooklaserver.net", "waw-pl-ping.vultr.com", "war-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net", "kra-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net", "gda-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net", "hel1-speed.hetzner.com", "hel.speedtest.flavius.cloud.prod.hosts.ooklaserver.net", "speedtest2.saunalahti.fi.prod.hosts.ooklaserver.net", "speedtest-tampere.lounea.fi.prod.hosts.ooklaserver.net", "tlv-il-ping.vultr.com", "fibertest.bezeq.co.il", "speed1.live-mobile.net.prod.hosts.ooklaserver.net", "speedtest-hfa.hotnet.net.il.prod.hosts.ooklaserver.net", "bom-in-ping.vultr.com", "blr-in-ping.vultr.com", "speedtest.logonbroadband.in.prod.hosts.ooklaserver.net", "speedtest.worldphone.in", "speedtest.tnc.vodafoneidea.com", "sto-se-ping.vultr.com", "sto-gul-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net", "gbg-shg-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net", "mmo-spv-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net", "ams-nl-ping.vultr.com", "speedtest.ams1.nl.leaseweb.net", "ams.speedtest.flavius.cloud.prod.hosts.ooklaserver.net", "speedtest.ams.t-mobile.nl.prod.hosts.ooklaserver.net", "speedtest.dfn.nl", "fsn1-speed.hetzner.com", "speedtest.fra1.de.leaseweb.net", "speedtest.internetx.com.prod.hosts.ooklaserver.net", "hmb-tc.wsqm.telekom-dienste.de", "speedtest.58243.as.prod.hosts.ooklaserver.net", "tor-ca-ping.vultr.com", "speedtest.mtl2.ca.leaseweb.net", "toronto.speedtest.telus.com.prod.hosts.ooklaserver.net", "vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net", "calgary.speedtest.telus.com.prod.hosts.ooklaserver.net", "stottawa.rogers.com", "lax-ca-us-ping.vultr.com", "speedtest.lax12.us.leaseweb.net", "seattle.speedtest.centurylink.net", "speedtest.sjc.sonic.net", "denver.speedtest.centurylink.net", "speedtest.iad.fdcservers.net", "speedtest03.bluestreamfiber.net.prod.hosts.ooklaserver.net", "syd-au-ping.vultr.com", "speedtest.syd12.au.leaseweb.net", "syd1.speedtest.telstra.net", "mel1.speedtest.telstra.net", "brs1.speedtest.telstra.net", "per1.speedtest.telstra.net", "speedtest-sydney.optusnet.com.au", "sgp-ping.vultr.com", "speedtest.sin1.sg.leaseweb.net", "speedtest.singnet.com.sg.prod.hosts.ooklaserver.net", "m1speedtest1.m1net.com.sg", "speedtest.myrepublic.com.sg", "speedtest10.vqbn.com.prod.hosts.ooklaserver.net", "sel-kor-ping.vultr.com", "server-67564.prod.hosts.ooklaserver.net", "hnd-jp-ping.vultr.com", "speedtest.tyo11.jp.leaseweb.net", "ookla.mbspeed.net", "ookla2.mbspeed.net", "speed.udx.icscoe.jp", "www.baidu.com", "www.qq.com", "dns.alidns.com", "mirrors.huaweicloud.com", "mirrors.aliyun.com", "mirrors.tuna.tsinghua.edu.cn", "mirror.nju.edu.cn", "mirrors.zju.edu.cn", "csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net", "speedtest.jsqiuying.com", "speedtest.139play.com.prod.hosts.ooklaserver.net", "node-112-45-112-83.speedtest.cn", "speedtest1.sc.chinamobile.com", "node-183-213-92-194.speedtest.cn", "node-183-213-92-198.speedtest.cn", "node-36-250-1-90.speedtest.cn", "node-124-160-78-98.speedtest.cn", "node-124-93-198-18.speedtest.cn", "node-218-26-162-114.speedtest.cn", "cuscspeed.169ol.com.prod.hosts.ooklaserver.net", "node-221-10-136-162.speedtest.cn", "5g.shunicomtest.com.prod.hosts.ooklaserver.net", "beijing.unicomtest.com", "node-218-25-6-190.speedtest.cn", "server-24447.prod.hosts.ooklaserver.net", "mobile.shunicomtest.com.prod.hosts.ooklaserver.net", "5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net", "4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net", "cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net", "cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net", "node-59-175-206-86.speedtest.cn", "vipspeedtest8.wuhan.net.cn", "node-219-150-218-123.speedtest.cn", "node-125-76-88-10.speedtest.cn", "node-58-49-35-34.speedtest.cn", "speedtest1.online.sh.cn", "node-117-91-186-195.speedtest.cn", "speedtest.dukekunshan.edu.cn", "5gtest.shangdu.com", "test.ustc.edu.cn", "test.nju.edu.cn", "speed.nuaa.edu.cn", "dev.tongji.edu.cn", "speedtest.wasu.cn.prod.hosts.ooklaserver.net", "node-111-42-93-106.speedtest.cn", "node-111-42-93-105.speedtest.cn", "speedtest1.cqccn.com.prod.hosts.ooklaserver.net", "speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net", "speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net", "speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net", "www2.unicomtest.com", "bj3.unicomtest.com", "speedtest1.tj.chinamobile.com", "speedtest3.online.tj.cn", "speedtest1.he.chinamobile.com", "5g.unicomjnwy.com", "speedtest2.sd.huawei.com", "testsx.njgean.com", "nmgspeedtest1.ffcs.cn", "speedtest4.nm.chinamobile.com", "speedtest1.sd.huawei.com", "speedtest3.sd.huawei.com", "speedtest1.ah.chinamobile.com", "5ghenan.ha.chinamobile.com", "speedtest3.nm.chinamobile.com", "speedtest1.ln.chinamobile.com", "speedtest1.jlinfo.jl.cn", "speedtest1.nx.chinamobile.com", "speedtest.nx.chinamobile.com", "nxlt5g.icu", "112.122.10.26", "speedtest1.ah163.com", "speedtest2.ah.chinamobile.com", "4glianyungang1.speedtest.jsinfo.net", "speedtest02.js165.com", "owa.eastcom-sw.com", "speedtest.zjmobile.com", "5gnanjing.speedtest.jsinfo.net", "speedtest1.sn.chinamobile.com", "xatest.wo-xa.com", "speedtest.one-punch.win", "changzhou.bestlink.com.cn", "cmnet-speed.com", "speedtest-dku.oit.duke.edu", "5gtest.hl.chinamobile.com", "113.57.249.2", "vipspeedtest1.wuhan.net.cn", "speedtest.shunicomtest.com", "cmshqzst.com", "speedtest4.sh.chinamobile.com", "ltetest1.139site.com", "hz5gsp2.zj186.com", "122.229.136.10", "lanzhouunicom.com", "speedtest1.gs.chinamobile.com", "speedtest.bajianjun.com", "ltetest3.139site.com", "speedtest.nc.jx.chinamobile.com", "speedtest2.hn.chinamobile.com", "speedtest01.hn165.com", "mygod998.vicp.net", "speedtest02.hn165.com", "speedtest2.cq.chinamobile.com", "speedtest.cqwin.com", "speed.cqtelecom.com.cn", "speedtest1.wangjia.net", "speedtest2.sc.chinamobile.com", "speedtest1.sc.189.cn", "upload1.testspeed.kaopuyun.com", "speedtest1.fj.chinamobile.com", "speedtest1.gz.chinamobile.com", "speedtest1.gzuni.com", "speedtest1.gd.chinamobile.com", "www.gdspeedtest.com", "speedtest.75510010.com", "speedtest3.gd.chinamobile.com", "speedtest1.gx.chinamobile.com", "speed4.gxmenjin.com", "121.31.15.130", "speedtest1.yncuc.net", "speedtest1.hi.chinamobile.com", "speedtest6.xj.chinamobile.com", "4g.xj169.com", "speedtest.open189.net", "speedtest1.xz.chinamobile.com", "speedtest1.sc.189.cn.prod.hosts.ooklaserver.net", "mycuspeed.169ol.com", "hntelecom5g.cn", "beijing.unicomtest.com.prod.hosts.ooklaserver.net", "36.250.1.90", "speedtest.jsqiuying.com.prod.hosts.ooklaserver.net", "mycuspeed.169ol.com.prod.hosts.ooklaserver.net", "suntechspeedtest.com.prod.hosts.ooklaserver.net", "csl.hkspeedtest.com.prod.hosts.ooklaserver.net", "lg-hkg.fdcservers.net", "speedtest.hk.chinamobile.com", "speedtest.three.com.hk", "kami.smartone.com.prod.hosts.ooklaserver.net", "ookla-speedtest-central.hgconair.hgc.com.hk", "speedtestbb.hk.chinamobile.com", "1010.hkspeedtest.com.prod.hosts.ooklaserver.net", "hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net", "hk-hkg12.speed.misaka.one", "hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net", "hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net", "hkt.hkspeedtest.com.prod.hosts.ooklaserver.net", "sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net", "speedtest1c.hkix.net.prod.hosts.ooklaserver.net", "speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net", "hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net", "speedtest21.hkbn.net.prod.hosts.ooklaserver.net", "speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net", "speedtest-hkg.retn.net.prod.hosts.ooklaserver.net", "speedtest.rfchost.net.prod.hosts.ooklaserver.net", "hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net", "hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net", "hk01.bigball.top.prod.hosts.ooklaserver.net", "sp3.atcc-gns.net.prod.hosts.ooklaserver.net", "speedtest.softether.co.jp.prod.hosts.ooklaserver.net", "speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net", "kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net", "speed.coe.ad.jp.prod.hosts.ooklaserver.net", "speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net", "kochi1.denbroadband.in", "speedtest.hnd.fdcservers.net", "sp7.atcc-gns.net.prod.hosts.ooklaserver.net", "jp-nperf.verizon.net.prod.hosts.ooklaserver.net", "ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net", "tyo.speedtest.contabo.net", "speedtest.ddps.jp.prod.hosts.ooklaserver.net", "bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net", "speedtest.kairun.jp.prod.hosts.ooklaserver.net", "ookla.blazzinghost.com.prod.hosts.ooklaserver.net", "ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net", "tyo.st.spacecore.pro.prod.hosts.ooklaserver.net", "speedtest1.peakair.in.prod.hosts.ooklaserver.net", "speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net", "sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net", "speedtest-sg1.simba.sg", "speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net", "speedtest.singnet.com.sg", "speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net", "speedsin.phoenixnap.com.prod.hosts.ooklaserver.net", "speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net", "speedtest2.telin.sg.prod.hosts.ooklaserver.net", "sin.speedtest.contabo.net", "speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net", "speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net", "speedtest.sptel.com.prod.hosts.ooklaserver.net", "speedtest-sin.melbicom.net", "sg.cloudhost.asia", "sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net", "sgn-nperf.verizon.net.prod.hosts.ooklaserver.net", "speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net", "speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net", "sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net", "speedtest-sg.cbn.id", "speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net", "bassoon-sg-1.violin.co.th", "speedtest-sg.cni.net.id", "speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net", "speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net", "sg.st.spacecore.pro.prod.hosts.ooklaserver.net", "sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net", "speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net", "ks-speedtest.homeplus.net.tw", "sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net", "spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net", "spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net", "spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net", "spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net", "sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net", "spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net", "sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net", "custom.tbcnet.net.tw.prod.hosts.ooklaserver.net", "sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net", "speedtest.taifo.com.tw.prod.hosts.ooklaserver.net", "fetzl1.seed.net.tw.prod.hosts.ooklaserver.net", "ntp1.chtm.hinet.net", "hc1.chtm.hinet.net", "ty1.chtm.hinet.net", "tc1.chtm.hinet.net", "kh1.chtm.hinet.net", "klv3-1.speedtest.idv.tw", "dlv3-1.speedtest.idv.tw", "ttv3-1.speedtest.idv.tw", "tn1.chtm.hinet.net", "ch1.chtm.hinet.net", "tn-speedtest.homeplus.net.tw", "ntp-speedtest.homeplus.net.tw", "sky-speedtest.homeplus.net.tw", "ty-speedtest.homeplus.net.tw", "kl-speedtest.homeplus.net.tw", "gd-speedtest.homeplus.net.tw", "gh-speedtest.homeplus.net.tw", "sc-speedtest.homeplus.net.tw", "wd-speedtest.homeplus.net.tw", "speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net", "speedtest.sercomm.com", "speed.powerconnect.net.br", "speedtest.imcloud.tw.prod.hosts.ooklaserver.net", "speedtestookla.hya.tw.prod.hosts.ooklaserver.net", "seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net", "seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net", "speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net", "sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net", "speedtest.host.com.tw.prod.hosts.ooklaserver.net", "speedtest.twds.com.tw.prod.hosts.ooklaserver.net", "speedtest.netviatelecom.com.br", "speedtest.tinp.net.tw", "sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net", "ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net", "tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net", "tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net", "tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net", "txg-speedtest.infinirc.com", "teste.unifibranet.com.br", "speedtest.lazco.dev", "speedtest-tpe.retn.net.prod.hosts.ooklaserver.net", "fetsz1.seed.net.tw.prod.hosts.ooklaserver.net", "hk.ap.speedtest.i3d.net", "fetyl1.seed.net.tw", "fetnt1.seed.net.tw", "tpe01.speedtest.rfchost.com", "lg-tok.fdcservers.net", "speedtest.moack.co.kr", "speedtest.singapore.linode.com", "speedtest1.chinatelecom.com.mo", "speedtest2.mtel.mo", "arslantel.online.prod.hosts.ooklaserver.net", "speedtest.sz.gd.shunshiidc.com", "speedtest.eastcom.site", "speedtest2.niutk.com", "speedtest.cnscn96655.com", "upload1.testspeed.cdn16.com", "unicomspeedtest.com", "hin-sanya1.netcute.com", "tjrate.tjtele.com", "speed.bajianjun.com", "iptv.tsinghua.edu.cn", "wsus.sjtu.edu.cn", "test6.ustc.edu.cn", "speed.neu.edu.cn", "speed.neu6.edu.cn", "www.lib.whu.edu.cn", "222.28.94.249", "xnfz.seu.edu.cn", "speedtest.shu.edu.cn", "speedtest6.shu.edu.cn", "speedtest.zju.edu.cn"]
                case .globalCloudflare: hosts = ["speed.cloudflare.com"]
                case .globalTokyo: hosts = ["hnd-jp-ping.vultr.com",
                                              "speedtest.tyo11.jp.leaseweb.net",
                                              "ookla.mbspeed.net",
                                              "ookla2.mbspeed.net",
                                              "speed.udx.icscoe.jp",
                                              "sp3.atcc-gns.net.prod.hosts.ooklaserver.net",
                                              "speedtest.softether.co.jp.prod.hosts.ooklaserver.net",
                                              "speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net",
                                              "kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net",
                                              "speed.coe.ad.jp.prod.hosts.ooklaserver.net",
                                              "speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net",
                                              "kochi1.denbroadband.in",
                                              "speedtest.hnd.fdcservers.net",
                                              "sp7.atcc-gns.net.prod.hosts.ooklaserver.net",
                                              "jp-nperf.verizon.net.prod.hosts.ooklaserver.net",
                                              "ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net",
                                              "tyo.speedtest.contabo.net",
                                              "speedtest.ddps.jp.prod.hosts.ooklaserver.net",
                                              "bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net",
                                              "speedtest.kairun.jp.prod.hosts.ooklaserver.net",
                                              "ookla.blazzinghost.com.prod.hosts.ooklaserver.net",
                                              "ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net",
                                              "tyo.st.spacecore.pro.prod.hosts.ooklaserver.net",
                                              "speedtest1.peakair.in.prod.hosts.ooklaserver.net",
                                              "lg-tok.fdcservers.net"]
                case .globalSeoul: hosts = ["sel-kor-ping.vultr.com",
                                              "server-67564.prod.hosts.ooklaserver.net",
                                              "speedtest.moack.co.kr"]
                case .globalSingapore: hosts = ["sgp-ping.vultr.com",
                                              "speedtest.sin1.sg.leaseweb.net",
                                              "speedtest.singnet.com.sg.prod.hosts.ooklaserver.net",
                                              "m1speedtest1.m1net.com.sg",
                                              "speedtest.myrepublic.com.sg",
                                              "speedtest10.vqbn.com.prod.hosts.ooklaserver.net",
                                              "speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net",
                                              "sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net",
                                              "speedtest-sg1.simba.sg",
                                              "speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net",
                                              "speedtest.singnet.com.sg",
                                              "speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net",
                                              "speedsin.phoenixnap.com.prod.hosts.ooklaserver.net",
                                              "speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net",
                                              "speedtest2.telin.sg.prod.hosts.ooklaserver.net",
                                              "sin.speedtest.contabo.net",
                                              "speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net",
                                              "speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net",
                                              "speedtest.sptel.com.prod.hosts.ooklaserver.net",
                                              "speedtest-sin.melbicom.net",
                                              "sg.cloudhost.asia",
                                              "sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net",
                                              "sgn-nperf.verizon.net.prod.hosts.ooklaserver.net",
                                              "speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net",
                                              "speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net",
                                              "sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net",
                                              "speedtest-sg.cbn.id",
                                              "speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net",
                                              "bassoon-sg-1.violin.co.th",
                                              "speedtest-sg.cni.net.id",
                                              "speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net",
                                              "speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net",
                                              "sg.st.spacecore.pro.prod.hosts.ooklaserver.net",
                                              "sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net",
                                              "speedtest.singapore.linode.com"]
                case .globalSydney: hosts = ["syd-au-ping.vultr.com",
                                              "speedtest.syd12.au.leaseweb.net",
                                              "syd1.speedtest.telstra.net",
                                              "mel1.speedtest.telstra.net",
                                              "brs1.speedtest.telstra.net",
                                              "per1.speedtest.telstra.net",
                                              "speedtest-sydney.optusnet.com.au"]
                case .globalLosAngeles: hosts = ["lax-ca-us-ping.vultr.com",
                                              "speedtest.lax12.us.leaseweb.net",
                                              "seattle.speedtest.centurylink.net",
                                              "speedtest.sjc.sonic.net",
                                              "denver.speedtest.centurylink.net",
                                              "speedtest.iad.fdcservers.net",
                                              "speedtest03.bluestreamfiber.net.prod.hosts.ooklaserver.net"]
                case .globalHongKong: hosts = ["speedtest.hkg12.hk.leaseweb.net",
                                              "suntechspeedtest.com.prod.hosts.ooklaserver.net",
                                              "csl.hkspeedtest.com.prod.hosts.ooklaserver.net",
                                              "lg-hkg.fdcservers.net",
                                              "speedtest.hk.chinamobile.com",
                                              "speedtest.three.com.hk",
                                              "kami.smartone.com.prod.hosts.ooklaserver.net",
                                              "ookla-speedtest-central.hgconair.hgc.com.hk",
                                              "speedtestbb.hk.chinamobile.com",
                                              "1010.hkspeedtest.com.prod.hosts.ooklaserver.net",
                                              "hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net",
                                              "hk-hkg12.speed.misaka.one",
                                              "hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net",
                                              "hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net",
                                              "hkt.hkspeedtest.com.prod.hosts.ooklaserver.net",
                                              "sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net",
                                              "speedtest1c.hkix.net.prod.hosts.ooklaserver.net",
                                              "speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net",
                                              "hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net",
                                              "speedtest21.hkbn.net.prod.hosts.ooklaserver.net",
                                              "speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net",
                                              "speedtest-hkg.retn.net.prod.hosts.ooklaserver.net",
                                              "speedtest.rfchost.net.prod.hosts.ooklaserver.net",
                                              "hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net",
                                              "hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net",
                                              "hk01.bigball.top.prod.hosts.ooklaserver.net",
                                              "hk.ap.speedtest.i3d.net"]
                case .globalMacau: hosts = ["speedtest1.chinatelecom.com.mo",
                                              "speedtest2.mtel.mo"]
                case .globalTaiwan: hosts = ["lg.tw.psychz.net",
                                              "tpv3-1.speedtest.idv.tw",
                                              "tp1.chtm.hinet.net",
                                              "spt1.seed.net.tw",
                                              "speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net",
                                              "ks-speedtest.homeplus.net.tw",
                                              "sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "custom.tbcnet.net.tw.prod.hosts.ooklaserver.net",
                                              "sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net",
                                              "speedtest.taifo.com.tw.prod.hosts.ooklaserver.net",
                                              "fetzl1.seed.net.tw.prod.hosts.ooklaserver.net",
                                              "ntp1.chtm.hinet.net",
                                              "hc1.chtm.hinet.net",
                                              "ty1.chtm.hinet.net",
                                              "tc1.chtm.hinet.net",
                                              "kh1.chtm.hinet.net",
                                              "klv3-1.speedtest.idv.tw",
                                              "dlv3-1.speedtest.idv.tw",
                                              "ttv3-1.speedtest.idv.tw",
                                              "tn1.chtm.hinet.net",
                                              "ch1.chtm.hinet.net",
                                              "tn-speedtest.homeplus.net.tw",
                                              "ntp-speedtest.homeplus.net.tw",
                                              "sky-speedtest.homeplus.net.tw",
                                              "ty-speedtest.homeplus.net.tw",
                                              "kl-speedtest.homeplus.net.tw",
                                              "gd-speedtest.homeplus.net.tw",
                                              "gh-speedtest.homeplus.net.tw",
                                              "sc-speedtest.homeplus.net.tw",
                                              "wd-speedtest.homeplus.net.tw",
                                              "speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net",
                                              "speedtest.sercomm.com",
                                              "speed.powerconnect.net.br",
                                              "speedtest.imcloud.tw.prod.hosts.ooklaserver.net",
                                              "speedtestookla.hya.tw.prod.hosts.ooklaserver.net",
                                              "seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net",
                                              "seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net",
                                              "speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net",
                                              "sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "speedtest.host.com.tw.prod.hosts.ooklaserver.net",
                                              "speedtest.twds.com.tw.prod.hosts.ooklaserver.net",
                                              "speedtest.netviatelecom.com.br",
                                              "speedtest.tinp.net.tw",
                                              "sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net",
                                              "ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net",
                                              "tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net",
                                              "tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net",
                                              "tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net",
                                              "txg-speedtest.infinirc.com",
                                              "teste.unifibranet.com.br",
                                              "speedtest.lazco.dev",
                                              "speedtest-tpe.retn.net.prod.hosts.ooklaserver.net",
                                              "fetsz1.seed.net.tw.prod.hosts.ooklaserver.net",
                                              "fetyl1.seed.net.tw",
                                              "fetnt1.seed.net.tw",
                                              "tpe01.speedtest.rfchost.com"]
                case .globalCanada: hosts = ["tor-ca-ping.vultr.com",
                                              "speedtest.mtl2.ca.leaseweb.net",
                                              "toronto.speedtest.telus.com.prod.hosts.ooklaserver.net",
                                              "vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net",
                                              "calgary.speedtest.telus.com.prod.hosts.ooklaserver.net",
                                              "stottawa.rogers.com"]
                case .globalGermany: hosts = ["fsn1-speed.hetzner.com",
                                              "speedtest.fra1.de.leaseweb.net",
                                              "speedtest.internetx.com.prod.hosts.ooklaserver.net",
                                              "hmb-tc.wsqm.telekom-dienste.de",
                                              "speedtest.58243.as.prod.hosts.ooklaserver.net"]
                case .globalNetherlands: hosts = ["ams-nl-ping.vultr.com", "speedtest.ams1.nl.leaseweb.net",
                                              "ams.speedtest.flavius.cloud.prod.hosts.ooklaserver.net",
                                              "speedtest.ams.t-mobile.nl.prod.hosts.ooklaserver.net",
                                              "speedtest.dfn.nl"]
                case .globalSweden: hosts = ["sto-se-ping.vultr.com",
                                              "sto-gul-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net",
                                              "gbg-shg-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net",
                                              "mmo-spv-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net"]
                case .globalIndia: hosts = ["bom-in-ping.vultr.com", "blr-in-ping.vultr.com",
                                              "speedtest.logonbroadband.in.prod.hosts.ooklaserver.net",
                                              "speedtest.worldphone.in",
                                              "speedtest.tnc.vodafoneidea.com"]
                case .globalIsrael: hosts = ["tlv-il-ping.vultr.com",
                                              "fibertest.bezeq.co.il",
                                              "speed1.live-mobile.net.prod.hosts.ooklaserver.net",
                                              "speedtest-hfa.hotnet.net.il.prod.hosts.ooklaserver.net"]
                case .globalFinland: hosts = ["hel1-speed.hetzner.com",
                                              "hel.speedtest.flavius.cloud.prod.hosts.ooklaserver.net",
                                              "speedtest2.saunalahti.fi.prod.hosts.ooklaserver.net",
                                              "speedtest-tampere.lounea.fi.prod.hosts.ooklaserver.net"]
                case .globalPoland: hosts = ["waw-pl-ping.vultr.com",
                                              "war-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net",
                                              "kra-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net",
                                              "gda-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net"]
                case .globalItaly: hosts = ["mxp-it-ping.vultr.com",
                                              "speedtest.unidata.it.prod.hosts.ooklaserver.net",
                                              "speedtest1.top-ix.org.prod.hosts.ooklaserver.net"]
                case .globalTurkey: hosts = ["lg.turkvps.cloud",
                                              "speedtest.turk.net",
                                              "speedtest.vodafone.com.tr.prod.hosts.ooklaserver.net",
                                              "speedtest3.vodafone.com.tr.prod.hosts.ooklaserver.net"]
                case .globalSpain: hosts = ["mad-es-ping.vultr.com",
                                              "testvelocidadmad.orange.es",
                                              "testvelocidadbar.orange.es",
                                              "speedtest-valencia.fibextelecom.net.prod.hosts.ooklaserver.net"]
                case .globalUK: hosts = ["lon-gb-ping.vultr.com", "speedtest.lon1.uk.leaseweb.net",
                                              "speedman.hyperoptic.com",
                                              "ookla.nwip.io.prod.hosts.ooklaserver.net",
                                              "speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net"]
                case .globalPakistan: hosts = ["arslantel.online.prod.hosts.ooklaserver.net"]
                default: hosts = ["speed.cloudflare.com"]
                }
            }
            var bestHost = hosts[0]
            var best = Double.greatestFiniteMagnitude
            // 先每条探一次筛出最快的三十条，再探两次确认，开始更快又准
            let firstProbed = await withTaskGroup(of: (String, Double).self) { group in
                for host in hosts {
                    group.addTask {
                        let ms = await self.tcpPing(host: host, timeout: 1.2)
                        return (host, ms ?? Double.greatestFiniteMagnitude)
                    }
                }
                var results: [(String, Double)] = []
                for await r in group { results.append(r) }
                return results
            }
            if gen != runGeneration { return }
            let topHosts = firstProbed.filter { $0.1 < .greatestFiniteMagnitude }
                .sorted { $0.1 < $1.1 }.prefix(30).map { $0.0 }
            let confirmed = await withTaskGroup(of: (String, Double).self) { group in
                for host in topHosts {
                    group.addTask {
                        var total = 0.0
                        var ok = 0
                        for _ in 0..<2 {
                            if let ms = await self.tcpPing(host: host, timeout: 1.2) {
                                total += ms
                                ok += 1
                            }
                        }
                        if ok == 0 { return (host, Double.greatestFiniteMagnitude) }
                        return (host, total / Double(ok) + Double(2 - ok) * 100)
                    }
                }
                var results: [(String, Double)] = []
                for await r in group { results.append(r) }
                return results
            }
            let confirmedDict = Dictionary(confirmed, uniquingKeysWith: { first, _ in first })
            let probed = firstProbed.map { (host, ms) in (host, confirmedDict[host] ?? ms) }
            if gen != runGeneration { return }
            for (host, ms) in probed where ms < best {
                best = ms
                bestHost = host
            }
            // 延迟专用节点：单独选最快的测延迟，不和下载上传同一节点
            var bestPort: UInt16? = nil
            let latencyNodes: [String] = node.isChina ? ["219.141.150.166:65499", "119.250.10.100:443", "eos-beijing-1.cmecloud.cn:443", "124.74.52.254:65499", "153.37.154.66:443", "eos-shanghai-1.cmecloud.cn:443", "61.144.6.18:65499", "218.107.8.18:65499", "eos-guangzhou-1.cmecloud.cn:443", "182.151.203.2:65499", "119.6.195.146:65499", "218.203.250.10:65499", "58.49.169.102:65499", "210.51.215.58:65499", "120.202.250.121:65499", "219.150.86.250:65499", "61.136.26.162:65499", "111.31.13.134:65499", "222.181.15.28:65499", "113.204.250.254:65499", "218.201.1.249:65499", "222.223.188.18:65499", "61.240.159.62:65499", "111.11.26.126:65499", "1.71.188.242:65499", "221.204.5.246:65499", "183.203.217.254:65499", "123.178.211.250:65499", "116.113.69.194:65499", "111.56.17.194:65499", "59.44.39.110:65499", "218.60.58.34:65499", "211.137.3.218:65499", "175.30.87.57:65499", "221.9.126.14:65499", "111.26.16.67:65499", "112.100.116.86:65499", "1.62.182.214:65499", "218.203.2.162:65499", "218.2.122.246:65499", "58.240.44.42:65499", "183.207.81.142:65499", "122.224.131.202:65499", "61.241.69.126:65499", "39.172.212.2:65499", "60.168.111.2:65499", "58.242.193.30:65499", "120.210.91.18:65499", "61.154.8.38:65499", "58.22.104.28:65499", "112.50.250.58:65499", "111.74.181.70:65499", "171.34.10.46:65499", "183.216.16.146:65499", "222.175.118.202:65499", "119.164.225.30:65499", "120.192.83.146:65499", "171.8.150.138:65499", "61.52.252.214:65499", "211.142.193.117:65499", "222.247.30.246:65499", "110.53.162.203:65499", "111.8.9.149:65499", "113.12.69.218:65499", "221.7.135.254:65499", "111.12.79.250:65499", "202.100.215.94:65499", "113.59.34.113:65499", "221.182.128.198:65499", "202.101.65.38:65499", "221.13.22.18:65499", "211.139.1.6:65499", "61.138.214.74:65499", "221.213.40.106:65499", "211.139.28.246:65499", "124.31.210.30:65499", "116.172.244.166:65499", "221.179.228.29:65499", "124.114.230.2:65499", "113.200.71.206:65499", "120.192.243.190:65499", "61.178.53.70:65499", "60.13.41.246:65499", "117.157.96.118:65499", "220.167.161.213:65499", "221.207.62.186:65499", "111.12.209.82:65499", "222.75.162.202:65499", "42.63.1.254:65499", "211.138.62.126:65499", "222.83.20.90:65499", "60.13.133.150:65499", "117.191.14.118:65499", "219.142.114.9:443", "218.105.48.1:443", "111.31.13.134:65499", "58.32.4.1:443", "210.13.66.238:8080", "183.207.81.142:65499", "ipv4.can-9929.endpoint.nxtrace.org:80", "183.235.59.38:65499"] : ["219.141.150.166:65499", "119.250.10.100:443", "eos-beijing-1.cmecloud.cn:443", "124.74.52.254:65499", "153.37.154.66:443", "eos-shanghai-1.cmecloud.cn:443", "61.144.6.18:65499", "218.107.8.18:65499", "eos-guangzhou-1.cmecloud.cn:443", "182.151.203.2:65499", "119.6.195.146:65499", "218.203.250.10:65499", "58.49.169.102:65499", "210.51.215.58:65499", "120.202.250.121:65499", "219.150.86.250:65499", "61.136.26.162:65499", "111.31.13.134:65499", "222.181.15.28:65499", "113.204.250.254:65499", "218.201.1.249:65499", "222.223.188.18:65499", "61.240.159.62:65499", "111.11.26.126:65499", "1.71.188.242:65499", "221.204.5.246:65499", "183.203.217.254:65499", "123.178.211.250:65499", "116.113.69.194:65499", "111.56.17.194:65499", "59.44.39.110:65499", "218.60.58.34:65499", "211.137.3.218:65499", "175.30.87.57:65499", "221.9.126.14:65499", "111.26.16.67:65499", "112.100.116.86:65499", "1.62.182.214:65499", "218.203.2.162:65499", "218.2.122.246:65499", "58.240.44.42:65499", "183.207.81.142:65499", "122.224.131.202:65499", "61.241.69.126:65499", "39.172.212.2:65499", "60.168.111.2:65499", "58.242.193.30:65499", "120.210.91.18:65499", "61.154.8.38:65499", "58.22.104.28:65499", "112.50.250.58:65499", "111.74.181.70:65499", "171.34.10.46:65499", "183.216.16.146:65499", "222.175.118.202:65499", "119.164.225.30:65499", "120.192.83.146:65499", "171.8.150.138:65499", "61.52.252.214:65499", "211.142.193.117:65499", "222.247.30.246:65499", "110.53.162.203:65499", "111.8.9.149:65499", "113.12.69.218:65499", "221.7.135.254:65499", "111.12.79.250:65499", "202.100.215.94:65499", "113.59.34.113:65499", "221.182.128.198:65499", "202.101.65.38:65499", "221.13.22.18:65499", "211.139.1.6:65499", "61.138.214.74:65499", "221.213.40.106:65499", "211.139.28.246:65499", "124.31.210.30:65499", "116.172.244.166:65499", "221.179.228.29:65499", "124.114.230.2:65499", "113.200.71.206:65499", "120.192.243.190:65499", "61.178.53.70:65499", "60.13.41.246:65499", "117.157.96.118:65499", "220.167.161.213:65499", "221.207.62.186:65499", "111.12.209.82:65499", "222.75.162.202:65499", "42.63.1.254:65499", "211.138.62.126:65499", "222.83.20.90:65499", "60.13.133.150:65499", "117.191.14.118:65499", "219.142.114.9:443", "218.105.48.1:443", "111.31.13.134:65499", "58.32.4.1:443", "210.13.66.238:8080", "183.207.81.142:65499", "ipv4.can-9929.endpoint.nxtrace.org:80", "183.235.59.38:65499", "s3.ap-east-1.amazonaws.com:443", "s3.ap-east-2.amazonaws.com:443", "s3.ap-northeast-1.amazonaws.com:443", "s3.ap-northeast-3.amazonaws.com:443", "s3.ap-northeast-2.amazonaws.com:443", "s3.ap-southeast-1.amazonaws.com:443", "in-maa-1.linodeobjects.com:443", "s3.ap-southeast-2.amazonaws.com:443", "hil-speed.hetzner.com:443", "s3.us-west-1.amazonaws.com:443", "us-sea-1.linodeobjects.com:443", "us-east-1.linodeobjects.com:443", "s3.us-east-1.amazonaws.com:443", "s3.eu-central-1.amazonaws.com:443", "nl-ams-1.linodeobjects.com:443", "s3.eu-west-2.amazonaws.com:443", "br-gru-1.linodeobjects.com:443"]
            let latencyProbed = await withTaskGroup(of: (String, UInt16, Double).self) { group in
                for entry in latencyNodes {
                    group.addTask {
                        let parts = entry.split(separator: ":")
                        guard parts.count == 2, let port = UInt16(parts[1]) else { return (entry, 0, Double.greatestFiniteMagnitude) }
                        let ms = await self.tcpPing(host: String(parts[0]), port: port, timeout: 1.2)
                        return (String(parts[0]), port, ms ?? Double.greatestFiniteMagnitude)
                    }
                }
                var results: [(String, UInt16, Double)] = []
                for await r in group { results.append(r) }
                return results
            }
            if gen != runGeneration { return }
            let latTop: [(String, UInt16, Double)] = Array(latencyProbed.filter { $0.2 < Double.greatestFiniteMagnitude }.sorted { $0.2 < $1.2 }.prefix(20))
            let latConfirmed = await withTaskGroup(of: (String, UInt16, Double).self) { group in
                for (host, port, _) in latTop {
                    group.addTask {
                        var total = 0.0
                        var ok = 0
                        for _ in 0..<5 {
                            if let ms = await self.tcpPing(host: host, port: port, timeout: 1.2) { total += ms; ok += 1 }
                        }
                        return (host, port, ok > 0 ? total / Double(ok) + Double(5 - ok) * 100 : Double.greatestFiniteMagnitude)
                    }
                }
                var results: [(String, UInt16, Double)] = []
                for await r in group { results.append(r) }
                return results
            }
            if gen != runGeneration { return }
            for (host, port, ms) in latConfirmed where ms < best {
                best = ms
                bestHost = host
                bestPort = port
            }
            // 全球自动：近处多国线路一起探测，下载用最快六条，上传用最快本地线加 Cloudflare
            if node == .cloudflare {
                let routeURL: [String: String] = [
                    "speedtest1.chinatelecom.com.mo": "https://speedtest1.chinatelecom.com.mo:8080/download?size=8000000",
                    "speedtest2.mtel.mo": "https://speedtest2.mtel.mo:8080/download?size=8000000",
                    "speedtest.sz.gd.shunshiidc.com": "https://speedtest.sz.gd.shunshiidc.com:8080/download?size=8000000",
                    "speedtest.eastcom.site": "https://speedtest.eastcom.site:8080/download?size=8000000",
                    "speedtest2.niutk.com": "https://speedtest2.niutk.com:8080/download?size=8000000",
                    "speedtest.cnscn96655.com": "https://speedtest.cnscn96655.com:8080/download?size=8000000",
                    "upload1.testspeed.cdn16.com": "https://upload1.testspeed.cdn16.com:8080/download?size=8000000",
                    "unicomspeedtest.com": "https://unicomspeedtest.com:8080/download?size=8000000",
                    "hin-sanya1.netcute.com": "https://hin-sanya1.netcute.com:8080/download?size=8000000",
                    "tjrate.tjtele.com": "https://tjrate.tjtele.com:8080/download?size=8000000",
                    "speed.bajianjun.com": "https://speed.bajianjun.com:8080/download?size=8000000",
                    "iptv.tsinghua.edu.cn": "http://iptv.tsinghua.edu.cn/st/garbage.php",
                    "wsus.sjtu.edu.cn": "http://wsus.sjtu.edu.cn/speedtest/backend/garbage.php",
                    "test6.ustc.edu.cn": "https://test6.ustc.edu.cn/backend/garbage.php",
                    "speed.neu.edu.cn": "http://speed.neu.edu.cn/fastgarbage.php",
                    "speed.neu6.edu.cn": "http://speed.neu6.edu.cn/fastgarbage.php",
                    "www.lib.whu.edu.cn": "https://www.lib.whu.edu.cn/speedtest/backend/garbage.php",
                    "222.28.94.249": "http://222.28.94.249/backend/garbage",
                    "xnfz.seu.edu.cn": "https://xnfz.seu.edu.cn/speed/garbage.php",
                    "speedtest.shu.edu.cn": "https://speedtest.shu.edu.cn/backend/garbage.php",
                    "speedtest6.shu.edu.cn": "https://speedtest6.shu.edu.cn/backend/garbage.php",
                    "speedtest.zju.edu.cn": "http://speedtest.zju.edu.cn/garbage.php",
                    "hk.ap.speedtest.i3d.net": "https://hk.ap.speedtest.i3d.net:8080/download?size=8000000",
                    "fetyl1.seed.net.tw": "https://fetyl1.seed.net.tw:8080/download?size=8000000",
                    "fetnt1.seed.net.tw": "https://fetnt1.seed.net.tw:8080/download?size=8000000",
                    "tpe01.speedtest.rfchost.com": "https://tpe01.speedtest.rfchost.com:8080/download?size=8000000",
                    "lg-tok.fdcservers.net": "https://lg-tok.fdcservers.net:8080/download?size=8000000",
                    "speedtest.moack.co.kr": "https://speedtest.moack.co.kr:8080/download?size=8000000",
                    "speedtest.singapore.linode.com": "https://speedtest.singapore.linode.com:8080/download?size=8000000",
                    "suntechspeedtest.com.prod.hosts.ooklaserver.net": "https://suntechspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "csl.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://csl.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "lg-hkg.fdcservers.net": "https://lg-hkg.fdcservers.net:8080/download?size=8000000",
                    "speedtest.hk.chinamobile.com": "https://speedtest.hk.chinamobile.com:8080/download?size=8000000",
                    "speedtest.three.com.hk": "https://speedtest.three.com.hk:8080/download?size=8000000",
                    "kami.smartone.com.prod.hosts.ooklaserver.net": "https://kami.smartone.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ookla-speedtest-central.hgconair.hgc.com.hk": "https://ookla-speedtest-central.hgconair.hgc.com.hk:8080/download?size=8000000",
                    "speedtestbb.hk.chinamobile.com": "https://speedtestbb.hk.chinamobile.com:8080/download?size=8000000",
                    "1010.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://1010.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net": "https://hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hk-hkg12.speed.misaka.one": "https://hk-hkg12.speed.misaka.one:8080/download?size=8000000",
                    "hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net": "https://hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net": "https://hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hkt.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://hkt.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1c.hkix.net.prod.hosts.ooklaserver.net": "https://speedtest1c.hkix.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net": "https://speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net": "https://hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest21.hkbn.net.prod.hosts.ooklaserver.net": "https://speedtest21.hkbn.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net": "https://speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-hkg.retn.net.prod.hosts.ooklaserver.net": "https://speedtest-hkg.retn.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.rfchost.net.prod.hosts.ooklaserver.net": "https://speedtest.rfchost.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net": "https://hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hk01.bigball.top.prod.hosts.ooklaserver.net": "https://hk01.bigball.top.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sp3.atcc-gns.net.prod.hosts.ooklaserver.net": "https://sp3.atcc-gns.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.softether.co.jp.prod.hosts.ooklaserver.net": "https://speedtest.softether.co.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net": "https://speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net": "https://kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speed.coe.ad.jp.prod.hosts.ooklaserver.net": "https://speed.coe.ad.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net": "https://speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "kochi1.denbroadband.in": "https://kochi1.denbroadband.in:8080/download?size=8000000",
                    "speedtest.hnd.fdcservers.net": "https://speedtest.hnd.fdcservers.net:8080/download?size=8000000",
                    "sp7.atcc-gns.net.prod.hosts.ooklaserver.net": "https://sp7.atcc-gns.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "jp-nperf.verizon.net.prod.hosts.ooklaserver.net": "https://jp-nperf.verizon.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net": "https://ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tyo.speedtest.contabo.net": "https://tyo.speedtest.contabo.net:8080/download?size=8000000",
                    "speedtest.ddps.jp.prod.hosts.ooklaserver.net": "https://speedtest.ddps.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net": "https://bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.kairun.jp.prod.hosts.ooklaserver.net": "https://speedtest.kairun.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ookla.blazzinghost.com.prod.hosts.ooklaserver.net": "https://ookla.blazzinghost.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tyo.st.spacecore.pro.prod.hosts.ooklaserver.net": "https://tyo.st.spacecore.pro.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1.peakair.in.prod.hosts.ooklaserver.net": "https://speedtest1.peakair.in.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net": "https://sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-sg1.simba.sg": "https://speedtest-sg1.simba.sg:8080/download?size=8000000",
                    "speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net": "https://speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.singnet.com.sg": "https://speedtest.singnet.com.sg:8080/download?size=8000000",
                    "speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net": "https://speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedsin.phoenixnap.com.prod.hosts.ooklaserver.net": "https://speedsin.phoenixnap.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net": "https://speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest2.telin.sg.prod.hosts.ooklaserver.net": "https://speedtest2.telin.sg.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sin.speedtest.contabo.net": "https://sin.speedtest.contabo.net:8080/download?size=8000000",
                    "speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net": "https://speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net": "https://speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.sptel.com.prod.hosts.ooklaserver.net": "https://speedtest.sptel.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-sin.melbicom.net": "https://speedtest-sin.melbicom.net:8080/download?size=8000000",
                    "sg.cloudhost.asia": "https://sg.cloudhost.asia:8080/download?size=8000000",
                    "sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net": "https://sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sgn-nperf.verizon.net.prod.hosts.ooklaserver.net": "https://sgn-nperf.verizon.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net": "https://speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net": "https://speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net": "https://sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-sg.cbn.id": "https://speedtest-sg.cbn.id:8080/download?size=8000000",
                    "speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "bassoon-sg-1.violin.co.th": "https://bassoon-sg-1.violin.co.th:8080/download?size=8000000",
                    "speedtest-sg.cni.net.id": "https://speedtest-sg.cni.net.id:8080/download?size=8000000",
                    "speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net": "https://speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net": "https://speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sg.st.spacecore.pro.prod.hosts.ooklaserver.net": "https://sg.st.spacecore.pro.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net": "https://speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ks-speedtest.homeplus.net.tw": "https://ks-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "custom.tbcnet.net.tw.prod.hosts.ooklaserver.net": "https://custom.tbcnet.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net": "https://sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.taifo.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.taifo.com.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "fetzl1.seed.net.tw.prod.hosts.ooklaserver.net": "https://fetzl1.seed.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ntp1.chtm.hinet.net": "https://ntp1.chtm.hinet.net:8080/download?size=8000000",
                    "hc1.chtm.hinet.net": "https://hc1.chtm.hinet.net:8080/download?size=8000000",
                    "ty1.chtm.hinet.net": "https://ty1.chtm.hinet.net:8080/download?size=8000000",
                    "tc1.chtm.hinet.net": "https://tc1.chtm.hinet.net:8080/download?size=8000000",
                    "kh1.chtm.hinet.net": "https://kh1.chtm.hinet.net:8080/download?size=8000000",
                    "klv3-1.speedtest.idv.tw": "https://klv3-1.speedtest.idv.tw:8080/download?size=8000000",
                    "dlv3-1.speedtest.idv.tw": "https://dlv3-1.speedtest.idv.tw:8080/download?size=8000000",
                    "ttv3-1.speedtest.idv.tw": "https://ttv3-1.speedtest.idv.tw:8080/download?size=8000000",
                    "tn1.chtm.hinet.net": "https://tn1.chtm.hinet.net:8080/download?size=8000000",
                    "ch1.chtm.hinet.net": "https://ch1.chtm.hinet.net:8080/download?size=8000000",
                    "tn-speedtest.homeplus.net.tw": "https://tn-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "ntp-speedtest.homeplus.net.tw": "https://ntp-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "sky-speedtest.homeplus.net.tw": "https://sky-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "ty-speedtest.homeplus.net.tw": "https://ty-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "kl-speedtest.homeplus.net.tw": "https://kl-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "gd-speedtest.homeplus.net.tw": "https://gd-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "gh-speedtest.homeplus.net.tw": "https://gh-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "sc-speedtest.homeplus.net.tw": "https://sc-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "wd-speedtest.homeplus.net.tw": "https://wd-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net": "https://speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.sercomm.com": "https://speedtest.sercomm.com:8080/download?size=8000000",
                    "speed.powerconnect.net.br": "https://speed.powerconnect.net.br:8080/download?size=8000000",
                    "speedtest.imcloud.tw.prod.hosts.ooklaserver.net": "https://speedtest.imcloud.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtestookla.hya.tw.prod.hosts.ooklaserver.net": "https://speedtestookla.hya.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net": "https://seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net": "https://seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net": "https://speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.host.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.host.com.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.twds.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.twds.com.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.netviatelecom.com.br": "https://speedtest.netviatelecom.com.br:8080/download?size=8000000",
                    "speedtest.tinp.net.tw": "https://speedtest.tinp.net.tw:8080/download?size=8000000",
                    "sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net": "https://ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net": "https://tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net": "https://tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net": "https://tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "txg-speedtest.infinirc.com": "https://txg-speedtest.infinirc.com:8080/download?size=8000000",
                    "teste.unifibranet.com.br": "https://teste.unifibranet.com.br:8080/download?size=8000000",
                    "speedtest.lazco.dev": "https://speedtest.lazco.dev:8080/download?size=8000000",
                    "speedtest-tpe.retn.net.prod.hosts.ooklaserver.net": "https://speedtest-tpe.retn.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "fetsz1.seed.net.tw.prod.hosts.ooklaserver.net": "https://fetsz1.seed.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speed.cloudflare.com": "https://speed.cloudflare.com/__down?bytes=8000000",
                    "hnd-jp-ping.vultr.com": "https://hnd-jp-ping.vultr.com/vultr.com.100MB.bin",
                    "sel-kor-ping.vultr.com": "https://sel-kor-ping.vultr.com/vultr.com.100MB.bin",
                    "sgp-ping.vultr.com": "https://sgp-ping.vultr.com/vultr.com.100MB.bin",
                    "syd-au-ping.vultr.com": "https://syd-au-ping.vultr.com/vultr.com.100MB.bin",
                    "lax-ca-us-ping.vultr.com": "https://lax-ca-us-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.hkg12.hk.leaseweb.net": "http://speedtest.hkg12.hk.leaseweb.net/100mb.bin",
                    "lg.tw.psychz.net": "https://lg.tw.psychz.net/200MB.test",
                    "tor-ca-ping.vultr.com": "https://tor-ca-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.tyo11.jp.leaseweb.net": "http://speedtest.tyo11.jp.leaseweb.net/100mb.bin",
                    "speedtest.sin1.sg.leaseweb.net": "http://speedtest.sin1.sg.leaseweb.net/100mb.bin",
                    "speedtest.syd12.au.leaseweb.net": "http://speedtest.syd12.au.leaseweb.net/100mb.bin",
                    "speedtest.lax12.us.leaseweb.net": "http://speedtest.lax12.us.leaseweb.net/100mb.bin",
                    "speedtest.mtl2.ca.leaseweb.net": "http://speedtest.mtl2.ca.leaseweb.net/100mb.bin",
                    "ookla.mbspeed.net": "https://ookla.mbspeed.net:8080/download?size=8000000",
                    "speed.udx.icscoe.jp": "https://speed.udx.icscoe.jp:8080/download?size=8000000",
                    "server-67564.prod.hosts.ooklaserver.net": "https://server-67564.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.singnet.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.singnet.com.sg.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "m1speedtest1.m1net.com.sg": "https://m1speedtest1.m1net.com.sg:8080/download?size=8000000",
                    "tpv3-1.speedtest.idv.tw": "https://tpv3-1.speedtest.idv.tw:8080/download?size=8000000",
                    "tp1.chtm.hinet.net": "https://tp1.chtm.hinet.net:8080/download?size=8000000",
                    "spt1.seed.net.tw": "https://spt1.seed.net.tw:8080/download?size=8000000",
                    "syd1.speedtest.telstra.net": "https://syd1.speedtest.telstra.net:8080/download?size=8000000",
                    "seattle.speedtest.centurylink.net": "https://seattle.speedtest.centurylink.net:8080/download?size=8000000",
                    "speedtest.sjc.sonic.net": "https://speedtest.sjc.sonic.net:8080/download?size=8000000",
                    "vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "toronto.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://toronto.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "lon-gb-ping.vultr.com": "https://lon-gb-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.lon1.uk.leaseweb.net": "http://speedtest.lon1.uk.leaseweb.net/100mb.bin",
                    "speedman.hyperoptic.com": "https://speedman.hyperoptic.com:8080/download?size=8000000",
                    "ookla.nwip.io.prod.hosts.ooklaserver.net": "https://ookla.nwip.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net": "https://speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "arslantel.online.prod.hosts.ooklaserver.net": "https://arslantel.online.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mad-es-ping.vultr.com": "https://mad-es-ping.vultr.com/vultr.com.100MB.bin",
                    "csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net": "https://csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.jsqiuying.com": "https://speedtest.jsqiuying.com:8080/download?size=8000000",
                    "speedtest.139play.com.prod.hosts.ooklaserver.net": "https://speedtest.139play.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "node-112-45-112-83.speedtest.cn": "https://node-112-45-112-83.speedtest.cn:8080/download?size=8000000",
                    "speedtest1.sc.chinamobile.com": "https://speedtest1.sc.chinamobile.com:8080/download?size=8000000",
                    "node-183-213-92-194.speedtest.cn": "https://node-183-213-92-194.speedtest.cn:8080/download?size=8000000",
                    "node-183-213-92-198.speedtest.cn": "https://node-183-213-92-198.speedtest.cn:8080/download?size=8000000",
                    "node-36-250-1-90.speedtest.cn": "https://node-36-250-1-90.speedtest.cn:8080/download?size=8000000",
                    "node-124-160-78-98.speedtest.cn": "https://node-124-160-78-98.speedtest.cn:8080/download?size=8000000",
                    "node-124-93-198-18.speedtest.cn": "https://node-124-93-198-18.speedtest.cn:8080/download?size=8000000",
                    "node-218-26-162-114.speedtest.cn": "https://node-218-26-162-114.speedtest.cn:8080/download?size=8000000",
                    "cuscspeed.169ol.com.prod.hosts.ooklaserver.net": "https://cuscspeed.169ol.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "node-221-10-136-162.speedtest.cn": "https://node-221-10-136-162.speedtest.cn:8080/download?size=8000000",
                    "5g.shunicomtest.com.prod.hosts.ooklaserver.net": "https://5g.shunicomtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "beijing.unicomtest.com": "https://beijing.unicomtest.com:8080/download?size=8000000",
                    "node-218-25-6-190.speedtest.cn": "https://node-218-25-6-190.speedtest.cn:8080/download?size=8000000",
                    "server-24447.prod.hosts.ooklaserver.net": "https://server-24447.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mobile.shunicomtest.com.prod.hosts.ooklaserver.net": "https://mobile.shunicomtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net": "https://5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net": "https://4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net": "https://cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net": "https://cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "node-59-175-206-86.speedtest.cn": "https://node-59-175-206-86.speedtest.cn:8080/download?size=8000000",
                    "vipspeedtest8.wuhan.net.cn": "https://vipspeedtest8.wuhan.net.cn:8080/download?size=8000000",
                    "node-219-150-218-123.speedtest.cn": "https://node-219-150-218-123.speedtest.cn:8080/download?size=8000000",
                    "node-125-76-88-10.speedtest.cn": "https://node-125-76-88-10.speedtest.cn:8080/download?size=8000000",
                    "node-58-49-35-34.speedtest.cn": "https://node-58-49-35-34.speedtest.cn:8080/download?size=8000000",
                    "speedtest1.online.sh.cn": "https://speedtest1.online.sh.cn:8080/download?size=8000000",
                    "node-117-91-186-195.speedtest.cn": "https://node-117-91-186-195.speedtest.cn:8080/download?size=8000000",
                    "speedtest.dukekunshan.edu.cn": "https://speedtest.dukekunshan.edu.cn:8080/download?size=8000000",
                    "5gtest.shangdu.com": "https://5gtest.shangdu.com:8080/download?size=8000000",
                    "test.ustc.edu.cn": "https://test.ustc.edu.cn:8080/download?size=8000000",
                    "test.nju.edu.cn": "https://test.nju.edu.cn:8080/download?size=8000000",
                    "speed.nuaa.edu.cn": "https://speed.nuaa.edu.cn:8080/download?size=8000000",
                    "dev.tongji.edu.cn": "https://dev.tongji.edu.cn:8080/download?size=8000000",
                    "speedtest.wasu.cn.prod.hosts.ooklaserver.net": "https://speedtest.wasu.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1.sc.189.cn.prod.hosts.ooklaserver.net": "http://speedtest1.sc.189.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mycuspeed.169ol.com": "http://mycuspeed.169ol.com:8080/download?size=8000000",
                    "hntelecom5g.cn": "http://hntelecom5g.cn:8080/download?size=8000000",
                    "beijing.unicomtest.com.prod.hosts.ooklaserver.net": "http://beijing.unicomtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "36.250.1.90": "http://36.250.1.90:8080/download?size=8000000",
                    "speedtest.jsqiuying.com.prod.hosts.ooklaserver.net": "http://speedtest.jsqiuying.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mycuspeed.169ol.com.prod.hosts.ooklaserver.net": "http://mycuspeed.169ol.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "node-111-42-93-106.speedtest.cn": "https://node-111-42-93-106.speedtest.cn:8080/download?size=8000000",
                    "node-111-42-93-105.speedtest.cn": "https://node-111-42-93-105.speedtest.cn:8080/download?size=8000000",
                    "speedtest1.cqccn.com.prod.hosts.ooklaserver.net": "https://speedtest1.cqccn.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net": "https://speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net": "https://speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net": "https://speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "www2.unicomtest.com": "https://www2.unicomtest.com:8080/download?size=8000000",
                    "bj3.unicomtest.com": "https://bj3.unicomtest.com:8080/download?size=8000000",
                    "speedtest1.tj.chinamobile.com": "https://speedtest1.tj.chinamobile.com:8080/download?size=8000000",
                    "speedtest3.online.tj.cn": "https://speedtest3.online.tj.cn:8080/download?size=8000000",
                    "speedtest1.he.chinamobile.com": "https://speedtest1.he.chinamobile.com:8080/download?size=8000000",
                    "5g.unicomjnwy.com": "https://5g.unicomjnwy.com:8080/download?size=8000000",
                    "speedtest2.sd.huawei.com": "https://speedtest2.sd.huawei.com:8080/download?size=8000000",
                    "testsx.njgean.com": "https://testsx.njgean.com:8080/download?size=8000000",
                    "nmgspeedtest1.ffcs.cn": "https://nmgspeedtest1.ffcs.cn:8080/download?size=8000000",
                    "speedtest4.nm.chinamobile.com": "https://speedtest4.nm.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.sd.huawei.com": "https://speedtest1.sd.huawei.com:8080/download?size=8000000",
                    "speedtest3.sd.huawei.com": "https://speedtest3.sd.huawei.com:8080/download?size=8000000",
                    "speedtest1.ah.chinamobile.com": "https://speedtest1.ah.chinamobile.com:8080/download?size=8000000",
                    "5ghenan.ha.chinamobile.com": "https://5ghenan.ha.chinamobile.com:8080/download?size=8000000",
                    "speedtest3.nm.chinamobile.com": "https://speedtest3.nm.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.ln.chinamobile.com": "https://speedtest1.ln.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.jlinfo.jl.cn": "https://speedtest1.jlinfo.jl.cn:8080/download?size=8000000",
                    "speedtest1.nx.chinamobile.com": "https://speedtest1.nx.chinamobile.com:8080/download?size=8000000",
                    "speedtest.nx.chinamobile.com": "https://speedtest.nx.chinamobile.com:8080/download?size=8000000",
                    "nxlt5g.icu": "https://nxlt5g.icu:8080/download?size=8000000",
                    "112.122.10.26": "https://112.122.10.26:8080/download?size=8000000",
                    "speedtest1.ah163.com": "https://speedtest1.ah163.com:8080/download?size=8000000",
                    "speedtest2.ah.chinamobile.com": "https://speedtest2.ah.chinamobile.com:8080/download?size=8000000",
                    "4glianyungang1.speedtest.jsinfo.net": "https://4glianyungang1.speedtest.jsinfo.net:8080/download?size=8000000",
                    "speedtest02.js165.com": "https://speedtest02.js165.com:8080/download?size=8000000",
                    "owa.eastcom-sw.com": "https://owa.eastcom-sw.com:8080/download?size=8000000",
                    "speedtest.zjmobile.com": "https://speedtest.zjmobile.com:8080/download?size=8000000",
                    "5gnanjing.speedtest.jsinfo.net": "https://5gnanjing.speedtest.jsinfo.net:8080/download?size=8000000",
                    "speedtest1.sn.chinamobile.com": "https://speedtest1.sn.chinamobile.com:8080/download?size=8000000",
                    "xatest.wo-xa.com": "https://xatest.wo-xa.com:8080/download?size=8000000",
                    "speedtest.one-punch.win": "https://speedtest.one-punch.win:8080/download?size=8000000",
                    "changzhou.bestlink.com.cn": "https://changzhou.bestlink.com.cn:8080/download?size=8000000",
                    "cmnet-speed.com": "https://cmnet-speed.com:8080/download?size=8000000",
                    "speedtest-dku.oit.duke.edu": "https://speedtest-dku.oit.duke.edu:8080/download?size=8000000",
                    "5gtest.hl.chinamobile.com": "https://5gtest.hl.chinamobile.com:8080/download?size=8000000",
                    "113.57.249.2": "https://113.57.249.2:8080/download?size=8000000",
                    "vipspeedtest1.wuhan.net.cn": "https://vipspeedtest1.wuhan.net.cn:8080/download?size=8000000",
                    "speedtest.shunicomtest.com": "https://speedtest.shunicomtest.com:8080/download?size=8000000",
                    "cmshqzst.com": "https://cmshqzst.com:8080/download?size=8000000",
                    "speedtest4.sh.chinamobile.com": "https://speedtest4.sh.chinamobile.com:8080/download?size=8000000",
                    "ltetest1.139site.com": "https://ltetest1.139site.com:8080/download?size=8000000",
                    "hz5gsp2.zj186.com": "https://hz5gsp2.zj186.com:8080/download?size=8000000",
                    "122.229.136.10": "https://122.229.136.10:8080/download?size=8000000",
                    "lanzhouunicom.com": "https://lanzhouunicom.com:8080/download?size=8000000",
                    "speedtest1.gs.chinamobile.com": "https://speedtest1.gs.chinamobile.com:8080/download?size=8000000",
                    "speedtest.bajianjun.com": "https://speedtest.bajianjun.com:8080/download?size=8000000",
                    "ltetest3.139site.com": "https://ltetest3.139site.com:8080/download?size=8000000",
                    "speedtest.nc.jx.chinamobile.com": "https://speedtest.nc.jx.chinamobile.com:8080/download?size=8000000",
                    "speedtest2.hn.chinamobile.com": "https://speedtest2.hn.chinamobile.com:8080/download?size=8000000",
                    "speedtest01.hn165.com": "https://speedtest01.hn165.com:8080/download?size=8000000",
                    "mygod998.vicp.net": "https://mygod998.vicp.net:8080/download?size=8000000",
                    "speedtest02.hn165.com": "https://speedtest02.hn165.com:8080/download?size=8000000",
                    "speedtest2.cq.chinamobile.com": "https://speedtest2.cq.chinamobile.com:8080/download?size=8000000",
                    "speedtest.cqwin.com": "https://speedtest.cqwin.com:8080/download?size=8000000",
                    "speed.cqtelecom.com.cn": "https://speed.cqtelecom.com.cn:8080/download?size=8000000",
                    "speedtest1.wangjia.net": "https://speedtest1.wangjia.net:8080/download?size=8000000",
                    "speedtest2.sc.chinamobile.com": "https://speedtest2.sc.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.sc.189.cn": "https://speedtest1.sc.189.cn:8080/download?size=8000000",
                    "upload1.testspeed.kaopuyun.com": "https://upload1.testspeed.kaopuyun.com:8080/download?size=8000000",
                    "speedtest1.fj.chinamobile.com": "https://speedtest1.fj.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.gz.chinamobile.com": "https://speedtest1.gz.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.gzuni.com": "https://speedtest1.gzuni.com:8080/download?size=8000000",
                    "speedtest1.gd.chinamobile.com": "https://speedtest1.gd.chinamobile.com:8080/download?size=8000000",
                    "www.gdspeedtest.com": "https://www.gdspeedtest.com:8080/download?size=8000000",
                    "speedtest.75510010.com": "https://speedtest.75510010.com:8080/download?size=8000000",
                    "speedtest3.gd.chinamobile.com": "https://speedtest3.gd.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.gx.chinamobile.com": "https://speedtest1.gx.chinamobile.com:8080/download?size=8000000",
                    "speed4.gxmenjin.com": "https://speed4.gxmenjin.com:8080/download?size=8000000",
                    "121.31.15.130": "https://121.31.15.130:8080/download?size=8000000",
                    "speedtest1.yncuc.net": "https://speedtest1.yncuc.net:8080/download?size=8000000",
                    "speedtest1.hi.chinamobile.com": "https://speedtest1.hi.chinamobile.com:8080/download?size=8000000",
                    "speedtest6.xj.chinamobile.com": "https://speedtest6.xj.chinamobile.com:8080/download?size=8000000",
                    "4g.xj169.com": "https://4g.xj169.com:8080/download?size=8000000",
                    "speedtest.open189.net": "https://speedtest.open189.net:8080/download?size=8000000",
                    "speedtest1.xz.chinamobile.com": "https://speedtest1.xz.chinamobile.com:8080/download?size=8000000",
                ]
                let routeUpload: [String: String] = [
                    "speedtest1.chinatelecom.com.mo": "https://speedtest1.chinatelecom.com.mo:8080/upload",
                    "speedtest2.mtel.mo": "https://speedtest2.mtel.mo:8080/upload",
                    "speedtest.sz.gd.shunshiidc.com": "https://speedtest.sz.gd.shunshiidc.com:8080/upload",
                    "speedtest.eastcom.site": "https://speedtest.eastcom.site:8080/upload",
                    "speedtest2.niutk.com": "https://speedtest2.niutk.com:8080/upload",
                    "speedtest.cnscn96655.com": "https://speedtest.cnscn96655.com:8080/upload",
                    "upload1.testspeed.cdn16.com": "https://upload1.testspeed.cdn16.com:8080/upload",
                    "unicomspeedtest.com": "https://unicomspeedtest.com:8080/upload",
                    "hin-sanya1.netcute.com": "https://hin-sanya1.netcute.com:8080/upload",
                    "tjrate.tjtele.com": "https://tjrate.tjtele.com:8080/upload",
                    "speed.bajianjun.com": "https://speed.bajianjun.com:8080/upload",
                    "iptv.tsinghua.edu.cn": "http://iptv.tsinghua.edu.cn/st/empty.php",
                    "wsus.sjtu.edu.cn": "http://wsus.sjtu.edu.cn/speedtest/backend/empty.php",
                    "test6.ustc.edu.cn": "https://test6.ustc.edu.cn/backend/empty.php",
                    "speed.neu.edu.cn": "http://speed.neu.edu.cn/empty.php",
                    "speed.neu6.edu.cn": "http://speed.neu6.edu.cn/empty.php",
                    "www.lib.whu.edu.cn": "https://www.lib.whu.edu.cn/speedtest/backend/empty.php",
                    "222.28.94.249": "http://222.28.94.249/backend/empty",
                    "xnfz.seu.edu.cn": "https://xnfz.seu.edu.cn/speed/empty.php",
                    "speedtest.shu.edu.cn": "https://speedtest.shu.edu.cn/backend/empty.php",
                    "speedtest6.shu.edu.cn": "https://speedtest6.shu.edu.cn/backend/empty.php",
                    "speedtest.zju.edu.cn": "http://speedtest.zju.edu.cn/empty.php",
                    "hk.ap.speedtest.i3d.net": "https://hk.ap.speedtest.i3d.net:8080/upload",
                    "fetyl1.seed.net.tw": "https://fetyl1.seed.net.tw:8080/upload",
                    "fetnt1.seed.net.tw": "https://fetnt1.seed.net.tw:8080/upload",
                    "tpe01.speedtest.rfchost.com": "https://tpe01.speedtest.rfchost.com:8080/upload",
                    "lg-tok.fdcservers.net": "https://lg-tok.fdcservers.net:8080/upload",
                    "speedtest.moack.co.kr": "https://speedtest.moack.co.kr:8080/upload",
                    "speedtest.singapore.linode.com": "https://speedtest.singapore.linode.com:8080/upload",
                    "suntechspeedtest.com.prod.hosts.ooklaserver.net": "https://suntechspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "csl.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://csl.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "lg-hkg.fdcservers.net": "https://lg-hkg.fdcservers.net:8080/upload",
                    "speedtest.hk.chinamobile.com": "https://speedtest.hk.chinamobile.com:8080/upload",
                    "speedtest.three.com.hk": "https://speedtest.three.com.hk:8080/upload",
                    "kami.smartone.com.prod.hosts.ooklaserver.net": "https://kami.smartone.com.prod.hosts.ooklaserver.net:8080/upload",
                    "ookla-speedtest-central.hgconair.hgc.com.hk": "https://ookla-speedtest-central.hgconair.hgc.com.hk:8080/upload",
                    "speedtestbb.hk.chinamobile.com": "https://speedtestbb.hk.chinamobile.com:8080/upload",
                    "1010.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://1010.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net": "https://hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net:8080/upload",
                    "hk-hkg12.speed.misaka.one": "https://hk-hkg12.speed.misaka.one:8080/upload",
                    "hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net": "https://hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net:8080/upload",
                    "hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net": "https://hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net:8080/upload",
                    "hkt.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://hkt.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1c.hkix.net.prod.hosts.ooklaserver.net": "https://speedtest1c.hkix.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net": "https://speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net:8080/upload",
                    "hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net": "https://hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest21.hkbn.net.prod.hosts.ooklaserver.net": "https://speedtest21.hkbn.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net": "https://speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-hkg.retn.net.prod.hosts.ooklaserver.net": "https://speedtest-hkg.retn.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.rfchost.net.prod.hosts.ooklaserver.net": "https://speedtest.rfchost.net.prod.hosts.ooklaserver.net:8080/upload",
                    "hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/upload",
                    "hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net": "https://hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net:8080/upload",
                    "hk01.bigball.top.prod.hosts.ooklaserver.net": "https://hk01.bigball.top.prod.hosts.ooklaserver.net:8080/upload",
                    "sp3.atcc-gns.net.prod.hosts.ooklaserver.net": "https://sp3.atcc-gns.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.softether.co.jp.prod.hosts.ooklaserver.net": "https://speedtest.softether.co.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net": "https://speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net:8080/upload",
                    "kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net": "https://kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speed.coe.ad.jp.prod.hosts.ooklaserver.net": "https://speed.coe.ad.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net": "https://speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "kochi1.denbroadband.in": "https://kochi1.denbroadband.in:8080/upload",
                    "speedtest.hnd.fdcservers.net": "https://speedtest.hnd.fdcservers.net:8080/upload",
                    "sp7.atcc-gns.net.prod.hosts.ooklaserver.net": "https://sp7.atcc-gns.net.prod.hosts.ooklaserver.net:8080/upload",
                    "jp-nperf.verizon.net.prod.hosts.ooklaserver.net": "https://jp-nperf.verizon.net.prod.hosts.ooklaserver.net:8080/upload",
                    "ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net": "https://ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net:8080/upload",
                    "tyo.speedtest.contabo.net": "https://tyo.speedtest.contabo.net:8080/upload",
                    "speedtest.ddps.jp.prod.hosts.ooklaserver.net": "https://speedtest.ddps.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net": "https://bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.kairun.jp.prod.hosts.ooklaserver.net": "https://speedtest.kairun.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "ookla.blazzinghost.com.prod.hosts.ooklaserver.net": "https://ookla.blazzinghost.com.prod.hosts.ooklaserver.net:8080/upload",
                    "ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/upload",
                    "tyo.st.spacecore.pro.prod.hosts.ooklaserver.net": "https://tyo.st.spacecore.pro.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1.peakair.in.prod.hosts.ooklaserver.net": "https://speedtest1.peakair.in.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net:8080/upload",
                    "sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net": "https://sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-sg1.simba.sg": "https://speedtest-sg1.simba.sg:8080/upload",
                    "speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net": "https://speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.singnet.com.sg": "https://speedtest.singnet.com.sg:8080/upload",
                    "speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net": "https://speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net:8080/upload",
                    "speedsin.phoenixnap.com.prod.hosts.ooklaserver.net": "https://speedsin.phoenixnap.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net": "https://speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest2.telin.sg.prod.hosts.ooklaserver.net": "https://speedtest2.telin.sg.prod.hosts.ooklaserver.net:8080/upload",
                    "sin.speedtest.contabo.net": "https://sin.speedtest.contabo.net:8080/upload",
                    "speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net": "https://speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net": "https://speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.sptel.com.prod.hosts.ooklaserver.net": "https://speedtest.sptel.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-sin.melbicom.net": "https://speedtest-sin.melbicom.net:8080/upload",
                    "sg.cloudhost.asia": "https://sg.cloudhost.asia:8080/upload",
                    "sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net": "https://sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net:8080/upload",
                    "sgn-nperf.verizon.net.prod.hosts.ooklaserver.net": "https://sgn-nperf.verizon.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net": "https://speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net": "https://speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net:8080/upload",
                    "sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net": "https://sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-sg.cbn.id": "https://speedtest-sg.cbn.id:8080/upload",
                    "speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net:8080/upload",
                    "bassoon-sg-1.violin.co.th": "https://bassoon-sg-1.violin.co.th:8080/upload",
                    "speedtest-sg.cni.net.id": "https://speedtest-sg.cni.net.id:8080/upload",
                    "speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net": "https://speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net": "https://speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net:8080/upload",
                    "sg.st.spacecore.pro.prod.hosts.ooklaserver.net": "https://sg.st.spacecore.pro.prod.hosts.ooklaserver.net:8080/upload",
                    "sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net": "https://speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "ks-speedtest.homeplus.net.tw": "https://ks-speedtest.homeplus.net.tw:8080/upload",
                    "sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "custom.tbcnet.net.tw.prod.hosts.ooklaserver.net": "https://custom.tbcnet.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net": "https://sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.taifo.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.taifo.com.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "fetzl1.seed.net.tw.prod.hosts.ooklaserver.net": "https://fetzl1.seed.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "ntp1.chtm.hinet.net": "https://ntp1.chtm.hinet.net:8080/upload",
                    "hc1.chtm.hinet.net": "https://hc1.chtm.hinet.net:8080/upload",
                    "ty1.chtm.hinet.net": "https://ty1.chtm.hinet.net:8080/upload",
                    "tc1.chtm.hinet.net": "https://tc1.chtm.hinet.net:8080/upload",
                    "kh1.chtm.hinet.net": "https://kh1.chtm.hinet.net:8080/upload",
                    "klv3-1.speedtest.idv.tw": "https://klv3-1.speedtest.idv.tw:8080/upload",
                    "dlv3-1.speedtest.idv.tw": "https://dlv3-1.speedtest.idv.tw:8080/upload",
                    "ttv3-1.speedtest.idv.tw": "https://ttv3-1.speedtest.idv.tw:8080/upload",
                    "tn1.chtm.hinet.net": "https://tn1.chtm.hinet.net:8080/upload",
                    "ch1.chtm.hinet.net": "https://ch1.chtm.hinet.net:8080/upload",
                    "tn-speedtest.homeplus.net.tw": "https://tn-speedtest.homeplus.net.tw:8080/upload",
                    "ntp-speedtest.homeplus.net.tw": "https://ntp-speedtest.homeplus.net.tw:8080/upload",
                    "sky-speedtest.homeplus.net.tw": "https://sky-speedtest.homeplus.net.tw:8080/upload",
                    "ty-speedtest.homeplus.net.tw": "https://ty-speedtest.homeplus.net.tw:8080/upload",
                    "kl-speedtest.homeplus.net.tw": "https://kl-speedtest.homeplus.net.tw:8080/upload",
                    "gd-speedtest.homeplus.net.tw": "https://gd-speedtest.homeplus.net.tw:8080/upload",
                    "gh-speedtest.homeplus.net.tw": "https://gh-speedtest.homeplus.net.tw:8080/upload",
                    "sc-speedtest.homeplus.net.tw": "https://sc-speedtest.homeplus.net.tw:8080/upload",
                    "wd-speedtest.homeplus.net.tw": "https://wd-speedtest.homeplus.net.tw:8080/upload",
                    "speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net": "https://speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.sercomm.com": "https://speedtest.sercomm.com:8080/upload",
                    "speed.powerconnect.net.br": "https://speed.powerconnect.net.br:8080/upload",
                    "speedtest.imcloud.tw.prod.hosts.ooklaserver.net": "https://speedtest.imcloud.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtestookla.hya.tw.prod.hosts.ooklaserver.net": "https://speedtestookla.hya.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net": "https://seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net": "https://seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net": "https://speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net:8080/upload",
                    "sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.host.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.host.com.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.twds.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.twds.com.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.netviatelecom.com.br": "https://speedtest.netviatelecom.com.br:8080/upload",
                    "speedtest.tinp.net.tw": "https://speedtest.tinp.net.tw:8080/upload",
                    "sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net": "https://ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net:8080/upload",
                    "tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net": "https://tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net": "https://tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net": "https://tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net:8080/upload",
                    "txg-speedtest.infinirc.com": "https://txg-speedtest.infinirc.com:8080/upload",
                    "teste.unifibranet.com.br": "https://teste.unifibranet.com.br:8080/upload",
                    "speedtest.lazco.dev": "https://speedtest.lazco.dev:8080/upload",
                    "speedtest-tpe.retn.net.prod.hosts.ooklaserver.net": "https://speedtest-tpe.retn.net.prod.hosts.ooklaserver.net:8080/upload",
                    "fetsz1.seed.net.tw.prod.hosts.ooklaserver.net": "https://fetsz1.seed.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "ookla.mbspeed.net": "https://ookla.mbspeed.net:8080/upload",
                    "speed.udx.icscoe.jp": "https://speed.udx.icscoe.jp:8080/upload",
                    "server-67564.prod.hosts.ooklaserver.net": "https://server-67564.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.singnet.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.singnet.com.sg.prod.hosts.ooklaserver.net:8080/upload",
                    "m1speedtest1.m1net.com.sg": "https://m1speedtest1.m1net.com.sg:8080/upload",
                    "tpv3-1.speedtest.idv.tw": "https://tpv3-1.speedtest.idv.tw:8080/upload",
                    "tp1.chtm.hinet.net": "https://tp1.chtm.hinet.net:8080/upload",
                    "spt1.seed.net.tw": "https://spt1.seed.net.tw:8080/upload",
                    "syd1.speedtest.telstra.net": "https://syd1.speedtest.telstra.net:8080/upload",
                    "seattle.speedtest.centurylink.net": "https://seattle.speedtest.centurylink.net:8080/upload",
                    "speedtest.sjc.sonic.net": "https://speedtest.sjc.sonic.net:8080/upload",
                    "vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/upload",
                    "toronto.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://toronto.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedman.hyperoptic.com": "https://speedman.hyperoptic.com:8080/upload",
                    "ookla.nwip.io.prod.hosts.ooklaserver.net": "https://ookla.nwip.io.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net": "https://speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net:8080/upload",
                    "arslantel.online.prod.hosts.ooklaserver.net": "https://arslantel.online.prod.hosts.ooklaserver.net:8080/upload",
                    "testvelocidadmad.orange.es": "https://testvelocidadmad.orange.es:8080/upload",
                    "csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net": "https://csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.jsqiuying.com": "https://speedtest.jsqiuying.com:8080/upload",
                    "speedtest.139play.com.prod.hosts.ooklaserver.net": "https://speedtest.139play.com.prod.hosts.ooklaserver.net:8080/upload",
                    "node-112-45-112-83.speedtest.cn": "https://node-112-45-112-83.speedtest.cn:8080/upload",
                    "speedtest1.sc.chinamobile.com": "https://speedtest1.sc.chinamobile.com:8080/upload",
                    "node-183-213-92-194.speedtest.cn": "https://node-183-213-92-194.speedtest.cn:8080/upload",
                    "node-183-213-92-198.speedtest.cn": "https://node-183-213-92-198.speedtest.cn:8080/upload",
                    "node-36-250-1-90.speedtest.cn": "https://node-36-250-1-90.speedtest.cn:8080/upload",
                    "node-124-160-78-98.speedtest.cn": "https://node-124-160-78-98.speedtest.cn:8080/upload",
                    "node-124-93-198-18.speedtest.cn": "https://node-124-93-198-18.speedtest.cn:8080/upload",
                    "node-218-26-162-114.speedtest.cn": "https://node-218-26-162-114.speedtest.cn:8080/upload",
                    "cuscspeed.169ol.com.prod.hosts.ooklaserver.net": "https://cuscspeed.169ol.com.prod.hosts.ooklaserver.net:8080/upload",
                    "node-221-10-136-162.speedtest.cn": "https://node-221-10-136-162.speedtest.cn:8080/upload",
                    "5g.shunicomtest.com.prod.hosts.ooklaserver.net": "https://5g.shunicomtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "beijing.unicomtest.com": "https://beijing.unicomtest.com:8080/upload",
                    "node-218-25-6-190.speedtest.cn": "https://node-218-25-6-190.speedtest.cn:8080/upload",
                    "server-24447.prod.hosts.ooklaserver.net": "https://server-24447.prod.hosts.ooklaserver.net:8080/upload",
                    "mobile.shunicomtest.com.prod.hosts.ooklaserver.net": "https://mobile.shunicomtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net": "https://5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/upload",
                    "4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net": "https://4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/upload",
                    "cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net": "https://cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net": "https://cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "node-59-175-206-86.speedtest.cn": "https://node-59-175-206-86.speedtest.cn:8080/upload",
                    "vipspeedtest8.wuhan.net.cn": "https://vipspeedtest8.wuhan.net.cn:8080/upload",
                    "node-219-150-218-123.speedtest.cn": "https://node-219-150-218-123.speedtest.cn:8080/upload",
                    "node-125-76-88-10.speedtest.cn": "https://node-125-76-88-10.speedtest.cn:8080/upload",
                    "node-58-49-35-34.speedtest.cn": "https://node-58-49-35-34.speedtest.cn:8080/upload",
                    "speedtest1.online.sh.cn": "https://speedtest1.online.sh.cn:8080/upload",
                    "node-117-91-186-195.speedtest.cn": "https://node-117-91-186-195.speedtest.cn:8080/upload",
                    "speedtest.dukekunshan.edu.cn": "https://speedtest.dukekunshan.edu.cn:8080/upload",
                    "5gtest.shangdu.com": "https://5gtest.shangdu.com:8080/upload",
                    "test.ustc.edu.cn": "https://test.ustc.edu.cn:8080/upload",
                    "test.nju.edu.cn": "https://test.nju.edu.cn:8080/upload",
                    "speed.nuaa.edu.cn": "https://speed.nuaa.edu.cn:8080/upload",
                    "dev.tongji.edu.cn": "https://dev.tongji.edu.cn:8080/upload",
                    "speedtest.wasu.cn.prod.hosts.ooklaserver.net": "https://speedtest.wasu.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1.sc.189.cn.prod.hosts.ooklaserver.net": "http://speedtest1.sc.189.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "mycuspeed.169ol.com": "http://mycuspeed.169ol.com:8080/upload",
                    "hntelecom5g.cn": "http://hntelecom5g.cn:8080/upload",
                    "beijing.unicomtest.com.prod.hosts.ooklaserver.net": "http://beijing.unicomtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "36.250.1.90": "http://36.250.1.90:8080/upload",
                    "speedtest.jsqiuying.com.prod.hosts.ooklaserver.net": "http://speedtest.jsqiuying.com.prod.hosts.ooklaserver.net:8080/upload",
                    "mycuspeed.169ol.com.prod.hosts.ooklaserver.net": "http://mycuspeed.169ol.com.prod.hosts.ooklaserver.net:8080/upload",
                    "node-111-42-93-106.speedtest.cn": "https://node-111-42-93-106.speedtest.cn:8080/upload",
                    "node-111-42-93-105.speedtest.cn": "https://node-111-42-93-105.speedtest.cn:8080/upload",
                    "speedtest1.cqccn.com.prod.hosts.ooklaserver.net": "https://speedtest1.cqccn.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net": "https://speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net": "https://speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net": "https://speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "www2.unicomtest.com": "https://www2.unicomtest.com:8080/upload",
                    "bj3.unicomtest.com": "https://bj3.unicomtest.com:8080/upload",
                    "speedtest1.tj.chinamobile.com": "https://speedtest1.tj.chinamobile.com:8080/upload",
                    "speedtest3.online.tj.cn": "https://speedtest3.online.tj.cn:8080/upload",
                    "speedtest1.he.chinamobile.com": "https://speedtest1.he.chinamobile.com:8080/upload",
                    "5g.unicomjnwy.com": "https://5g.unicomjnwy.com:8080/upload",
                    "speedtest2.sd.huawei.com": "https://speedtest2.sd.huawei.com:8080/upload",
                    "testsx.njgean.com": "https://testsx.njgean.com:8080/upload",
                    "nmgspeedtest1.ffcs.cn": "https://nmgspeedtest1.ffcs.cn:8080/upload",
                    "speedtest4.nm.chinamobile.com": "https://speedtest4.nm.chinamobile.com:8080/upload",
                    "speedtest1.sd.huawei.com": "https://speedtest1.sd.huawei.com:8080/upload",
                    "speedtest3.sd.huawei.com": "https://speedtest3.sd.huawei.com:8080/upload",
                    "speedtest1.ah.chinamobile.com": "https://speedtest1.ah.chinamobile.com:8080/upload",
                    "5ghenan.ha.chinamobile.com": "https://5ghenan.ha.chinamobile.com:8080/upload",
                    "speedtest3.nm.chinamobile.com": "https://speedtest3.nm.chinamobile.com:8080/upload",
                    "speedtest1.ln.chinamobile.com": "https://speedtest1.ln.chinamobile.com:8080/upload",
                    "speedtest1.jlinfo.jl.cn": "https://speedtest1.jlinfo.jl.cn:8080/upload",
                    "speedtest1.nx.chinamobile.com": "https://speedtest1.nx.chinamobile.com:8080/upload",
                    "speedtest.nx.chinamobile.com": "https://speedtest.nx.chinamobile.com:8080/upload",
                    "nxlt5g.icu": "https://nxlt5g.icu:8080/upload",
                    "112.122.10.26": "https://112.122.10.26:8080/upload",
                    "speedtest1.ah163.com": "https://speedtest1.ah163.com:8080/upload",
                    "speedtest2.ah.chinamobile.com": "https://speedtest2.ah.chinamobile.com:8080/upload",
                    "4glianyungang1.speedtest.jsinfo.net": "https://4glianyungang1.speedtest.jsinfo.net:8080/upload",
                    "speedtest02.js165.com": "https://speedtest02.js165.com:8080/upload",
                    "owa.eastcom-sw.com": "https://owa.eastcom-sw.com:8080/upload",
                    "speedtest.zjmobile.com": "https://speedtest.zjmobile.com:8080/upload",
                    "5gnanjing.speedtest.jsinfo.net": "https://5gnanjing.speedtest.jsinfo.net:8080/upload",
                    "speedtest1.sn.chinamobile.com": "https://speedtest1.sn.chinamobile.com:8080/upload",
                    "xatest.wo-xa.com": "https://xatest.wo-xa.com:8080/upload",
                    "speedtest.one-punch.win": "https://speedtest.one-punch.win:8080/upload",
                    "changzhou.bestlink.com.cn": "https://changzhou.bestlink.com.cn:8080/upload",
                    "cmnet-speed.com": "https://cmnet-speed.com:8080/upload",
                    "speedtest-dku.oit.duke.edu": "https://speedtest-dku.oit.duke.edu:8080/upload",
                    "5gtest.hl.chinamobile.com": "https://5gtest.hl.chinamobile.com:8080/upload",
                    "113.57.249.2": "https://113.57.249.2:8080/upload",
                    "vipspeedtest1.wuhan.net.cn": "https://vipspeedtest1.wuhan.net.cn:8080/upload",
                    "speedtest.shunicomtest.com": "https://speedtest.shunicomtest.com:8080/upload",
                    "cmshqzst.com": "https://cmshqzst.com:8080/upload",
                    "speedtest4.sh.chinamobile.com": "https://speedtest4.sh.chinamobile.com:8080/upload",
                    "ltetest1.139site.com": "https://ltetest1.139site.com:8080/upload",
                    "hz5gsp2.zj186.com": "https://hz5gsp2.zj186.com:8080/upload",
                    "122.229.136.10": "https://122.229.136.10:8080/upload",
                    "lanzhouunicom.com": "https://lanzhouunicom.com:8080/upload",
                    "speedtest1.gs.chinamobile.com": "https://speedtest1.gs.chinamobile.com:8080/upload",
                    "speedtest.bajianjun.com": "https://speedtest.bajianjun.com:8080/upload",
                    "ltetest3.139site.com": "https://ltetest3.139site.com:8080/upload",
                    "speedtest.nc.jx.chinamobile.com": "https://speedtest.nc.jx.chinamobile.com:8080/upload",
                    "speedtest2.hn.chinamobile.com": "https://speedtest2.hn.chinamobile.com:8080/upload",
                    "speedtest01.hn165.com": "https://speedtest01.hn165.com:8080/upload",
                    "mygod998.vicp.net": "https://mygod998.vicp.net:8080/upload",
                    "speedtest02.hn165.com": "https://speedtest02.hn165.com:8080/upload",
                    "speedtest2.cq.chinamobile.com": "https://speedtest2.cq.chinamobile.com:8080/upload",
                    "speedtest.cqwin.com": "https://speedtest.cqwin.com:8080/upload",
                    "speed.cqtelecom.com.cn": "https://speed.cqtelecom.com.cn:8080/upload",
                    "speedtest1.wangjia.net": "https://speedtest1.wangjia.net:8080/upload",
                    "speedtest2.sc.chinamobile.com": "https://speedtest2.sc.chinamobile.com:8080/upload",
                    "speedtest1.sc.189.cn": "https://speedtest1.sc.189.cn:8080/upload",
                    "upload1.testspeed.kaopuyun.com": "https://upload1.testspeed.kaopuyun.com:8080/upload",
                    "speedtest1.fj.chinamobile.com": "https://speedtest1.fj.chinamobile.com:8080/upload",
                    "speedtest1.gz.chinamobile.com": "https://speedtest1.gz.chinamobile.com:8080/upload",
                    "speedtest1.gzuni.com": "https://speedtest1.gzuni.com:8080/upload",
                    "speedtest1.gd.chinamobile.com": "https://speedtest1.gd.chinamobile.com:8080/upload",
                    "www.gdspeedtest.com": "https://www.gdspeedtest.com:8080/upload",
                    "speedtest.75510010.com": "https://speedtest.75510010.com:8080/upload",
                    "speedtest3.gd.chinamobile.com": "https://speedtest3.gd.chinamobile.com:8080/upload",
                    "speedtest1.gx.chinamobile.com": "https://speedtest1.gx.chinamobile.com:8080/upload",
                    "speed4.gxmenjin.com": "https://speed4.gxmenjin.com:8080/upload",
                    "121.31.15.130": "https://121.31.15.130:8080/upload",
                    "speedtest1.yncuc.net": "https://speedtest1.yncuc.net:8080/upload",
                    "speedtest1.hi.chinamobile.com": "https://speedtest1.hi.chinamobile.com:8080/upload",
                    "speedtest6.xj.chinamobile.com": "https://speedtest6.xj.chinamobile.com:8080/upload",
                    "4g.xj169.com": "https://4g.xj169.com:8080/upload",
                    "speedtest.open189.net": "https://speedtest.open189.net:8080/upload",
                    "speedtest1.xz.chinamobile.com": "https://speedtest1.xz.chinamobile.com:8080/upload",
                ]
                let ranked = probed
                    .filter { $0.1 < .greatestFiniteMagnitude }
                    .sorted { $0.1 < $1.1 }
                autoDownloadURLs = ranked.prefix(12).compactMap { routeURL[$0.0] }
                let cfUp = "https://speed.cloudflare.com/__up"
                autoUploadURLs = [cfUp, cfUp] + ranked.prefix(12).compactMap { routeUpload[$0.0] }
            }
            // 日本节点：下载、上传都按延迟从快到慢排，最快的分到更多连接
            if node == .globalHongKong || node == .globalMacau || node == .globalTaiwan || node == .globalTokyo || node == .globalSeoul || node == .globalSingapore || node == .globalSydney || node == .globalLosAngeles || node == .globalCanada || node == .globalGermany || node == .globalNetherlands || node == .globalSweden || node == .globalIndia || node == .globalIsrael || node == .globalFinland || node == .globalPoland || node == .globalItaly || node == .globalTurkey || node == .globalSpain || node == .globalUK || node == .globalPakistan {
                let jpDownload: [String: String] = [
                    "hk.ap.speedtest.i3d.net": "https://hk.ap.speedtest.i3d.net:8080/download?size=8000000",
                    "fetyl1.seed.net.tw": "https://fetyl1.seed.net.tw:8080/download?size=8000000",
                    "fetnt1.seed.net.tw": "https://fetnt1.seed.net.tw:8080/download?size=8000000",
                    "tpe01.speedtest.rfchost.com": "https://tpe01.speedtest.rfchost.com:8080/download?size=8000000",
                    "lg-tok.fdcservers.net": "https://lg-tok.fdcservers.net:8080/download?size=8000000",
                    "speedtest.moack.co.kr": "https://speedtest.moack.co.kr:8080/download?size=8000000",
                    "speedtest.singapore.linode.com": "https://speedtest.singapore.linode.com:8080/download?size=8000000",
                    "speedtest1.chinatelecom.com.mo": "https://speedtest1.chinatelecom.com.mo:8080/download?size=8000000",
                    "speedtest2.mtel.mo": "https://speedtest2.mtel.mo:8080/download?size=8000000",
                    "suntechspeedtest.com.prod.hosts.ooklaserver.net": "https://suntechspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "csl.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://csl.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "lg-hkg.fdcservers.net": "https://lg-hkg.fdcservers.net:8080/download?size=8000000",
                    "speedtest.hk.chinamobile.com": "https://speedtest.hk.chinamobile.com:8080/download?size=8000000",
                    "speedtest.three.com.hk": "https://speedtest.three.com.hk:8080/download?size=8000000",
                    "kami.smartone.com.prod.hosts.ooklaserver.net": "https://kami.smartone.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ookla-speedtest-central.hgconair.hgc.com.hk": "https://ookla-speedtest-central.hgconair.hgc.com.hk:8080/download?size=8000000",
                    "speedtestbb.hk.chinamobile.com": "https://speedtestbb.hk.chinamobile.com:8080/download?size=8000000",
                    "1010.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://1010.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net": "https://hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hk-hkg12.speed.misaka.one": "https://hk-hkg12.speed.misaka.one:8080/download?size=8000000",
                    "hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net": "https://hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net": "https://hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hkt.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://hkt.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1c.hkix.net.prod.hosts.ooklaserver.net": "https://speedtest1c.hkix.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net": "https://speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net": "https://hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest21.hkbn.net.prod.hosts.ooklaserver.net": "https://speedtest21.hkbn.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net": "https://speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-hkg.retn.net.prod.hosts.ooklaserver.net": "https://speedtest-hkg.retn.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.rfchost.net.prod.hosts.ooklaserver.net": "https://speedtest.rfchost.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net": "https://hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hk01.bigball.top.prod.hosts.ooklaserver.net": "https://hk01.bigball.top.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sp3.atcc-gns.net.prod.hosts.ooklaserver.net": "https://sp3.atcc-gns.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.softether.co.jp.prod.hosts.ooklaserver.net": "https://speedtest.softether.co.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net": "https://speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net": "https://kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speed.coe.ad.jp.prod.hosts.ooklaserver.net": "https://speed.coe.ad.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net": "https://speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "kochi1.denbroadband.in": "https://kochi1.denbroadband.in:8080/download?size=8000000",
                    "speedtest.hnd.fdcservers.net": "https://speedtest.hnd.fdcservers.net:8080/download?size=8000000",
                    "sp7.atcc-gns.net.prod.hosts.ooklaserver.net": "https://sp7.atcc-gns.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "jp-nperf.verizon.net.prod.hosts.ooklaserver.net": "https://jp-nperf.verizon.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net": "https://ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tyo.speedtest.contabo.net": "https://tyo.speedtest.contabo.net:8080/download?size=8000000",
                    "speedtest.ddps.jp.prod.hosts.ooklaserver.net": "https://speedtest.ddps.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net": "https://bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.kairun.jp.prod.hosts.ooklaserver.net": "https://speedtest.kairun.jp.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ookla.blazzinghost.com.prod.hosts.ooklaserver.net": "https://ookla.blazzinghost.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tyo.st.spacecore.pro.prod.hosts.ooklaserver.net": "https://tyo.st.spacecore.pro.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1.peakair.in.prod.hosts.ooklaserver.net": "https://speedtest1.peakair.in.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net": "https://sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-sg1.simba.sg": "https://speedtest-sg1.simba.sg:8080/download?size=8000000",
                    "speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net": "https://speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.singnet.com.sg": "https://speedtest.singnet.com.sg:8080/download?size=8000000",
                    "speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net": "https://speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedsin.phoenixnap.com.prod.hosts.ooklaserver.net": "https://speedsin.phoenixnap.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net": "https://speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest2.telin.sg.prod.hosts.ooklaserver.net": "https://speedtest2.telin.sg.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sin.speedtest.contabo.net": "https://sin.speedtest.contabo.net:8080/download?size=8000000",
                    "speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net": "https://speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net": "https://speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.sptel.com.prod.hosts.ooklaserver.net": "https://speedtest.sptel.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-sin.melbicom.net": "https://speedtest-sin.melbicom.net:8080/download?size=8000000",
                    "sg.cloudhost.asia": "https://sg.cloudhost.asia:8080/download?size=8000000",
                    "sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net": "https://sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sgn-nperf.verizon.net.prod.hosts.ooklaserver.net": "https://sgn-nperf.verizon.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net": "https://speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net": "https://speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net": "https://sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-sg.cbn.id": "https://speedtest-sg.cbn.id:8080/download?size=8000000",
                    "speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "bassoon-sg-1.violin.co.th": "https://bassoon-sg-1.violin.co.th:8080/download?size=8000000",
                    "speedtest-sg.cni.net.id": "https://speedtest-sg.cni.net.id:8080/download?size=8000000",
                    "speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net": "https://speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net": "https://speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sg.st.spacecore.pro.prod.hosts.ooklaserver.net": "https://sg.st.spacecore.pro.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net": "https://speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ks-speedtest.homeplus.net.tw": "https://ks-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "custom.tbcnet.net.tw.prod.hosts.ooklaserver.net": "https://custom.tbcnet.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net": "https://sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.taifo.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.taifo.com.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "fetzl1.seed.net.tw.prod.hosts.ooklaserver.net": "https://fetzl1.seed.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ntp1.chtm.hinet.net": "https://ntp1.chtm.hinet.net:8080/download?size=8000000",
                    "hc1.chtm.hinet.net": "https://hc1.chtm.hinet.net:8080/download?size=8000000",
                    "ty1.chtm.hinet.net": "https://ty1.chtm.hinet.net:8080/download?size=8000000",
                    "tc1.chtm.hinet.net": "https://tc1.chtm.hinet.net:8080/download?size=8000000",
                    "kh1.chtm.hinet.net": "https://kh1.chtm.hinet.net:8080/download?size=8000000",
                    "klv3-1.speedtest.idv.tw": "https://klv3-1.speedtest.idv.tw:8080/download?size=8000000",
                    "dlv3-1.speedtest.idv.tw": "https://dlv3-1.speedtest.idv.tw:8080/download?size=8000000",
                    "ttv3-1.speedtest.idv.tw": "https://ttv3-1.speedtest.idv.tw:8080/download?size=8000000",
                    "tn1.chtm.hinet.net": "https://tn1.chtm.hinet.net:8080/download?size=8000000",
                    "ch1.chtm.hinet.net": "https://ch1.chtm.hinet.net:8080/download?size=8000000",
                    "tn-speedtest.homeplus.net.tw": "https://tn-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "ntp-speedtest.homeplus.net.tw": "https://ntp-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "sky-speedtest.homeplus.net.tw": "https://sky-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "ty-speedtest.homeplus.net.tw": "https://ty-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "kl-speedtest.homeplus.net.tw": "https://kl-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "gd-speedtest.homeplus.net.tw": "https://gd-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "gh-speedtest.homeplus.net.tw": "https://gh-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "sc-speedtest.homeplus.net.tw": "https://sc-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "wd-speedtest.homeplus.net.tw": "https://wd-speedtest.homeplus.net.tw:8080/download?size=8000000",
                    "speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net": "https://speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.sercomm.com": "https://speedtest.sercomm.com:8080/download?size=8000000",
                    "speed.powerconnect.net.br": "https://speed.powerconnect.net.br:8080/download?size=8000000",
                    "speedtest.imcloud.tw.prod.hosts.ooklaserver.net": "https://speedtest.imcloud.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtestookla.hya.tw.prod.hosts.ooklaserver.net": "https://speedtestookla.hya.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net": "https://seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net": "https://seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net": "https://speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.host.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.host.com.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.twds.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.twds.com.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.netviatelecom.com.br": "https://speedtest.netviatelecom.com.br:8080/download?size=8000000",
                    "speedtest.tinp.net.tw": "https://speedtest.tinp.net.tw:8080/download?size=8000000",
                    "sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net": "https://ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net": "https://tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net": "https://tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net": "https://tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "txg-speedtest.infinirc.com": "https://txg-speedtest.infinirc.com:8080/download?size=8000000",
                    "teste.unifibranet.com.br": "https://teste.unifibranet.com.br:8080/download?size=8000000",
                    "speedtest.lazco.dev": "https://speedtest.lazco.dev:8080/download?size=8000000",
                    "speedtest-tpe.retn.net.prod.hosts.ooklaserver.net": "https://speedtest-tpe.retn.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "fetsz1.seed.net.tw.prod.hosts.ooklaserver.net": "https://fetsz1.seed.net.tw.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.hkg12.hk.leaseweb.net": "http://speedtest.hkg12.hk.leaseweb.net/100mb.bin",
                    "lg.tw.psychz.net": "https://lg.tw.psychz.net/200MB.test",
                    "tpv3-1.speedtest.idv.tw": "https://tpv3-1.speedtest.idv.tw:8080/download?size=8000000",
                    "tp1.chtm.hinet.net": "https://tp1.chtm.hinet.net:8080/download?size=8000000",
                    "spt1.seed.net.tw": "https://spt1.seed.net.tw:8080/download?size=8000000",
                    "lon-gb-ping.vultr.com": "https://lon-gb-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.lon1.uk.leaseweb.net": "http://speedtest.lon1.uk.leaseweb.net/100mb.bin",
                    "speedman.hyperoptic.com": "https://speedman.hyperoptic.com:8080/download?size=8000000",
                    "ookla.nwip.io.prod.hosts.ooklaserver.net": "https://ookla.nwip.io.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net": "https://speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mad-es-ping.vultr.com": "https://mad-es-ping.vultr.com/vultr.com.100MB.bin",
                    "testvelocidadmad.orange.es": "https://testvelocidadmad.orange.es:8080/download?size=8000000",
                    "testvelocidadbar.orange.es": "https://testvelocidadbar.orange.es:8080/download?size=8000000",
                    "speedtest-valencia.fibextelecom.net.prod.hosts.ooklaserver.net": "https://speedtest-valencia.fibextelecom.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "lg.turkvps.cloud": "https://lg.turkvps.cloud/100MB.bin",
                    "speedtest.turk.net": "https://speedtest.turk.net:8080/download?size=8000000",
                    "speedtest.vodafone.com.tr.prod.hosts.ooklaserver.net": "https://speedtest.vodafone.com.tr.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest3.vodafone.com.tr.prod.hosts.ooklaserver.net": "https://speedtest3.vodafone.com.tr.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mxp-it-ping.vultr.com": "https://mxp-it-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.unidata.it.prod.hosts.ooklaserver.net": "https://speedtest.unidata.it.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1.top-ix.org.prod.hosts.ooklaserver.net": "https://speedtest1.top-ix.org.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "waw-pl-ping.vultr.com": "https://waw-pl-ping.vultr.com/vultr.com.100MB.bin",
                    "war-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net": "https://war-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "kra-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net": "https://kra-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "gda-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net": "https://gda-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hel1-speed.hetzner.com": "https://hel1-speed.hetzner.com/100MB.bin",
                    "hel.speedtest.flavius.cloud.prod.hosts.ooklaserver.net": "https://hel.speedtest.flavius.cloud.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest2.saunalahti.fi.prod.hosts.ooklaserver.net": "https://speedtest2.saunalahti.fi.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-tampere.lounea.fi.prod.hosts.ooklaserver.net": "https://speedtest-tampere.lounea.fi.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tlv-il-ping.vultr.com": "https://tlv-il-ping.vultr.com/vultr.com.100MB.bin",
                    "fibertest.bezeq.co.il": "https://fibertest.bezeq.co.il:8080/download?size=8000000",
                    "speed1.live-mobile.net.prod.hosts.ooklaserver.net": "https://speed1.live-mobile.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest-hfa.hotnet.net.il.prod.hosts.ooklaserver.net": "https://speedtest-hfa.hotnet.net.il.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "bom-in-ping.vultr.com": "https://bom-in-ping.vultr.com/vultr.com.100MB.bin",
                    "blr-in-ping.vultr.com": "https://blr-in-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.logonbroadband.in.prod.hosts.ooklaserver.net": "https://speedtest.logonbroadband.in.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.worldphone.in": "https://speedtest.worldphone.in:8080/download?size=8000000",
                    "speedtest.tnc.vodafoneidea.com": "https://speedtest.tnc.vodafoneidea.com:8080/download?size=8000000",
                    "sto-se-ping.vultr.com": "https://sto-se-ping.vultr.com/vultr.com.100MB.bin",
                    "sto-gul-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net": "https://sto-gul-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "gbg-shg-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net": "https://gbg-shg-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mmo-spv-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net": "https://mmo-spv-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "ams-nl-ping.vultr.com": "https://ams-nl-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.ams1.nl.leaseweb.net": "http://speedtest.ams1.nl.leaseweb.net/100mb.bin",
                    "ams.speedtest.flavius.cloud.prod.hosts.ooklaserver.net": "https://ams.speedtest.flavius.cloud.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.ams.t-mobile.nl.prod.hosts.ooklaserver.net": "https://speedtest.ams.t-mobile.nl.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.dfn.nl": "https://speedtest.dfn.nl:8080/download?size=8000000",
                    "fsn1-speed.hetzner.com": "https://fsn1-speed.hetzner.com/100MB.bin",
                    "speedtest.fra1.de.leaseweb.net": "http://speedtest.fra1.de.leaseweb.net/100mb.bin",
                    "speedtest.internetx.com.prod.hosts.ooklaserver.net": "https://speedtest.internetx.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hmb-tc.wsqm.telekom-dienste.de": "https://hmb-tc.wsqm.telekom-dienste.de:8080/download?size=8000000",
                    "speedtest.58243.as.prod.hosts.ooklaserver.net": "https://speedtest.58243.as.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "tor-ca-ping.vultr.com": "https://tor-ca-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.mtl2.ca.leaseweb.net": "http://speedtest.mtl2.ca.leaseweb.net/100mb.bin",
                    "toronto.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://toronto.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "calgary.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://calgary.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "stottawa.rogers.com": "https://stottawa.rogers.com:8080/download?size=8000000",
                    "lax-ca-us-ping.vultr.com": "https://lax-ca-us-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.lax12.us.leaseweb.net": "http://speedtest.lax12.us.leaseweb.net/100mb.bin",
                    "seattle.speedtest.centurylink.net": "https://seattle.speedtest.centurylink.net:8080/download?size=8000000",
                    "speedtest.sjc.sonic.net": "https://speedtest.sjc.sonic.net:8080/download?size=8000000",
                    "denver.speedtest.centurylink.net": "https://denver.speedtest.centurylink.net:8080/download?size=8000000",
                    "speedtest.iad.fdcservers.net": "https://speedtest.iad.fdcservers.net:8080/download?size=8000000",
                    "speedtest03.bluestreamfiber.net.prod.hosts.ooklaserver.net": "https://speedtest03.bluestreamfiber.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "syd-au-ping.vultr.com": "https://syd-au-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.syd12.au.leaseweb.net": "http://speedtest.syd12.au.leaseweb.net/100mb.bin",
                    "syd1.speedtest.telstra.net": "https://syd1.speedtest.telstra.net:8080/download?size=8000000",
                    "mel1.speedtest.telstra.net": "https://mel1.speedtest.telstra.net:8080/download?size=8000000",
                    "brs1.speedtest.telstra.net": "https://brs1.speedtest.telstra.net:8080/download?size=8000000",
                    "per1.speedtest.telstra.net": "https://per1.speedtest.telstra.net:8080/download?size=8000000",
                    "speedtest-sydney.optusnet.com.au": "https://speedtest-sydney.optusnet.com.au:8080/download?size=8000000",
                    "sgp-ping.vultr.com": "https://sgp-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.sin1.sg.leaseweb.net": "http://speedtest.sin1.sg.leaseweb.net/100mb.bin",
                    "speedtest.singnet.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.singnet.com.sg.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "m1speedtest1.m1net.com.sg": "https://m1speedtest1.m1net.com.sg:8080/download?size=8000000",
                    "speedtest.myrepublic.com.sg": "https://speedtest.myrepublic.com.sg:8080/download?size=8000000",
                    "speedtest10.vqbn.com.prod.hosts.ooklaserver.net": "https://speedtest10.vqbn.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "sel-kor-ping.vultr.com": "https://sel-kor-ping.vultr.com/vultr.com.100MB.bin",
                    "server-67564.prod.hosts.ooklaserver.net": "https://server-67564.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "hnd-jp-ping.vultr.com": "https://hnd-jp-ping.vultr.com/vultr.com.100MB.bin",
                    "speedtest.tyo11.jp.leaseweb.net": "http://speedtest.tyo11.jp.leaseweb.net/100mb.bin",
                    "ookla.mbspeed.net": "https://ookla.mbspeed.net:8080/download?size=8000000",
                    "ookla2.mbspeed.net": "https://ookla2.mbspeed.net:8080/download?size=8000000",
                    "speed.udx.icscoe.jp": "https://speed.udx.icscoe.jp:8080/download?size=8000000",
                ]
                let jpUpload: [String: String] = [
                    "hk.ap.speedtest.i3d.net": "https://hk.ap.speedtest.i3d.net:8080/upload",
                    "fetyl1.seed.net.tw": "https://fetyl1.seed.net.tw:8080/upload",
                    "fetnt1.seed.net.tw": "https://fetnt1.seed.net.tw:8080/upload",
                    "tpe01.speedtest.rfchost.com": "https://tpe01.speedtest.rfchost.com:8080/upload",
                    "lg-tok.fdcservers.net": "https://lg-tok.fdcservers.net:8080/upload",
                    "speedtest.moack.co.kr": "https://speedtest.moack.co.kr:8080/upload",
                    "speedtest.singapore.linode.com": "https://speedtest.singapore.linode.com:8080/upload",
                    "speedtest1.chinatelecom.com.mo": "https://speedtest1.chinatelecom.com.mo:8080/upload",
                    "speedtest2.mtel.mo": "https://speedtest2.mtel.mo:8080/upload",
                    "suntechspeedtest.com.prod.hosts.ooklaserver.net": "https://suntechspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "csl.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://csl.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "lg-hkg.fdcservers.net": "https://lg-hkg.fdcservers.net:8080/upload",
                    "speedtest.hk.chinamobile.com": "https://speedtest.hk.chinamobile.com:8080/upload",
                    "speedtest.three.com.hk": "https://speedtest.three.com.hk:8080/upload",
                    "kami.smartone.com.prod.hosts.ooklaserver.net": "https://kami.smartone.com.prod.hosts.ooklaserver.net:8080/upload",
                    "ookla-speedtest-central.hgconair.hgc.com.hk": "https://ookla-speedtest-central.hgconair.hgc.com.hk:8080/upload",
                    "speedtestbb.hk.chinamobile.com": "https://speedtestbb.hk.chinamobile.com:8080/upload",
                    "1010.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://1010.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net": "https://hkthspeedtest02.telstraglobal.net.prod.hosts.ooklaserver.net:8080/upload",
                    "hk-hkg12.speed.misaka.one": "https://hk-hkg12.speed.misaka.one:8080/upload",
                    "hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net": "https://hkgspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net:8080/upload",
                    "hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net": "https://hoshiyomi.ratatoskr.org.prod.hosts.ooklaserver.net:8080/upload",
                    "hkt.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://hkt.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net": "https://sunmobile.hkspeedtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1c.hkix.net.prod.hosts.ooklaserver.net": "https://speedtest1c.hkix.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net": "https://speedtest.hk210.hkg.cn.ctcsci.com.prod.hosts.ooklaserver.net:8080/upload",
                    "hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net": "https://hkspeedtest.netvigator.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest21.hkbn.net.prod.hosts.ooklaserver.net": "https://speedtest21.hkbn.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net": "https://speedtesthkg.fpt.vn.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-hkg.retn.net.prod.hosts.ooklaserver.net": "https://speedtest-hkg.retn.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.rfchost.net.prod.hosts.ooklaserver.net": "https://speedtest.rfchost.net.prod.hosts.ooklaserver.net:8080/upload",
                    "hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://hk-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/upload",
                    "hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net": "https://hkg.02.speedtest.kansuiun.com.prod.hosts.ooklaserver.net:8080/upload",
                    "hk01.bigball.top.prod.hosts.ooklaserver.net": "https://hk01.bigball.top.prod.hosts.ooklaserver.net:8080/upload",
                    "sp3.atcc-gns.net.prod.hosts.ooklaserver.net": "https://sp3.atcc-gns.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.softether.co.jp.prod.hosts.ooklaserver.net": "https://speedtest.softether.co.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net": "https://speedtest.kingsbroadband.net.prod.hosts.ooklaserver.net:8080/upload",
                    "kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net": "https://kochooklaspeed1.jioconnect.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speed.coe.ad.jp.prod.hosts.ooklaserver.net": "https://speed.coe.ad.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net": "https://speedtest-xg-oki.glbb.ne.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "kochi1.denbroadband.in": "https://kochi1.denbroadband.in:8080/upload",
                    "speedtest.hnd.fdcservers.net": "https://speedtest.hnd.fdcservers.net:8080/upload",
                    "sp7.atcc-gns.net.prod.hosts.ooklaserver.net": "https://sp7.atcc-gns.net.prod.hosts.ooklaserver.net:8080/upload",
                    "jp-nperf.verizon.net.prod.hosts.ooklaserver.net": "https://jp-nperf.verizon.net.prod.hosts.ooklaserver.net:8080/upload",
                    "ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net": "https://ty8.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net:8080/upload",
                    "tyo.speedtest.contabo.net": "https://tyo.speedtest.contabo.net:8080/upload",
                    "speedtest.ddps.jp.prod.hosts.ooklaserver.net": "https://speedtest.ddps.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net": "https://bsnlooklaekm.mywire.org.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.kairun.jp.prod.hosts.ooklaserver.net": "https://speedtest.kairun.jp.prod.hosts.ooklaserver.net:8080/upload",
                    "ookla.blazzinghost.com.prod.hosts.ooklaserver.net": "https://ookla.blazzinghost.com.prod.hosts.ooklaserver.net:8080/upload",
                    "ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://ty-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/upload",
                    "tyo.st.spacecore.pro.prod.hosts.ooklaserver.net": "https://tyo.st.spacecore.pro.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1.peakair.in.prod.hosts.ooklaserver.net": "https://speedtest1.peakair.in.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.myrepublic.com.sg.prod.hosts.ooklaserver.net:8080/upload",
                    "sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net": "https://sg-speedtest.fast.net.id.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-sg1.simba.sg": "https://speedtest-sg1.simba.sg:8080/upload",
                    "speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net": "https://speedtest1.indosatooredoo.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.singnet.com.sg": "https://speedtest.singnet.com.sg:8080/upload",
                    "speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net": "https://speedtest-sg.iconpln.net.id.prod.hosts.ooklaserver.net:8080/upload",
                    "speedsin.phoenixnap.com.prod.hosts.ooklaserver.net": "https://speedsin.phoenixnap.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net": "https://speedtest2.pacificinternet.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest2.telin.sg.prod.hosts.ooklaserver.net": "https://speedtest2.telin.sg.prod.hosts.ooklaserver.net:8080/upload",
                    "sin.speedtest.contabo.net": "https://sin.speedtest.contabo.net:8080/upload",
                    "speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net": "https://speedtest-eqx-sg1.ixtelecom.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net": "https://speedtest-intl.xl.co.id.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.sptel.com.prod.hosts.ooklaserver.net": "https://speedtest.sptel.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-sin.melbicom.net": "https://speedtest-sin.melbicom.net:8080/upload",
                    "sg.cloudhost.asia": "https://sg.cloudhost.asia:8080/upload",
                    "sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net": "https://sig-speedtest.moratelindo.io.prod.hosts.ooklaserver.net:8080/upload",
                    "sgn-nperf.verizon.net.prod.hosts.ooklaserver.net": "https://sgn-nperf.verizon.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net": "https://speedtest.singapore.globalxtreme.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net": "https://speedtest-sg.napinfo.co.id.prod.hosts.ooklaserver.net:8080/upload",
                    "sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net": "https://sgpspeedtest.cmctelecom.vn.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-sg.cbn.id": "https://speedtest-sg.cbn.id:8080/upload",
                    "speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.axclusive.com.sg.prod.hosts.ooklaserver.net:8080/upload",
                    "bassoon-sg-1.violin.co.th": "https://bassoon-sg-1.violin.co.th:8080/upload",
                    "speedtest-sg.cni.net.id": "https://speedtest-sg.cni.net.id:8080/upload",
                    "speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net": "https://speedtest.sin.atharva.co.id.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net": "https://speedtestsgp.fpt.vn.prod.hosts.ooklaserver.net:8080/upload",
                    "sg.st.spacecore.pro.prod.hosts.ooklaserver.net": "https://sg.st.spacecore.pro.prod.hosts.ooklaserver.net:8080/upload",
                    "sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net": "https://sg-bgp-speedtest.nearoute.io.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net": "https://speedtest1.taipeinet.com.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "ks-speedtest.homeplus.net.tw": "https://ks-speedtest.homeplus.net.tw:8080/upload",
                    "sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptty1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttp1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spthc1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttc2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spthl1.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptch2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://spttn2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptkh2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "custom.tbcnet.net.tw.prod.hosts.ooklaserver.net": "https://custom.tbcnet.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net": "https://sb-speedtest-1.twmbroadband.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.taifo.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.taifo.com.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "fetzl1.seed.net.tw.prod.hosts.ooklaserver.net": "https://fetzl1.seed.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "ntp1.chtm.hinet.net": "https://ntp1.chtm.hinet.net:8080/upload",
                    "hc1.chtm.hinet.net": "https://hc1.chtm.hinet.net:8080/upload",
                    "ty1.chtm.hinet.net": "https://ty1.chtm.hinet.net:8080/upload",
                    "tc1.chtm.hinet.net": "https://tc1.chtm.hinet.net:8080/upload",
                    "kh1.chtm.hinet.net": "https://kh1.chtm.hinet.net:8080/upload",
                    "klv3-1.speedtest.idv.tw": "https://klv3-1.speedtest.idv.tw:8080/upload",
                    "dlv3-1.speedtest.idv.tw": "https://dlv3-1.speedtest.idv.tw:8080/upload",
                    "ttv3-1.speedtest.idv.tw": "https://ttv3-1.speedtest.idv.tw:8080/upload",
                    "tn1.chtm.hinet.net": "https://tn1.chtm.hinet.net:8080/upload",
                    "ch1.chtm.hinet.net": "https://ch1.chtm.hinet.net:8080/upload",
                    "tn-speedtest.homeplus.net.tw": "https://tn-speedtest.homeplus.net.tw:8080/upload",
                    "ntp-speedtest.homeplus.net.tw": "https://ntp-speedtest.homeplus.net.tw:8080/upload",
                    "sky-speedtest.homeplus.net.tw": "https://sky-speedtest.homeplus.net.tw:8080/upload",
                    "ty-speedtest.homeplus.net.tw": "https://ty-speedtest.homeplus.net.tw:8080/upload",
                    "kl-speedtest.homeplus.net.tw": "https://kl-speedtest.homeplus.net.tw:8080/upload",
                    "gd-speedtest.homeplus.net.tw": "https://gd-speedtest.homeplus.net.tw:8080/upload",
                    "gh-speedtest.homeplus.net.tw": "https://gh-speedtest.homeplus.net.tw:8080/upload",
                    "sc-speedtest.homeplus.net.tw": "https://sc-speedtest.homeplus.net.tw:8080/upload",
                    "wd-speedtest.homeplus.net.tw": "https://wd-speedtest.homeplus.net.tw:8080/upload",
                    "speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net": "https://speedtest.plugfibra.com.br.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.sercomm.com": "https://speedtest.sercomm.com:8080/upload",
                    "speed.powerconnect.net.br": "https://speed.powerconnect.net.br:8080/upload",
                    "speedtest.imcloud.tw.prod.hosts.ooklaserver.net": "https://speedtest.imcloud.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtestookla.hya.tw.prod.hosts.ooklaserver.net": "https://speedtestookla.hya.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net": "https://seednet-ty1.seed.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net": "https://seednet-tc1.seed.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net": "https://speedtest.bocarojasa.com.ar.prod.hosts.ooklaserver.net:8080/upload",
                    "sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptcy2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.host.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.host.com.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.twds.com.tw.prod.hosts.ooklaserver.net": "https://speedtest.twds.com.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.netviatelecom.com.br": "https://speedtest.netviatelecom.com.br:8080/upload",
                    "speedtest.tinp.net.tw": "https://speedtest.tinp.net.tw:8080/upload",
                    "sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net": "https://sptdl2.taiwanmobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net": "https://ookla-speedtest.starverse.network.prod.hosts.ooklaserver.net:8080/upload",
                    "tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net": "https://tpe.speedtest.pni.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net": "https://tcg.speedtest.pni.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net": "https://tpe.speedtest.gslnetworks.com.prod.hosts.ooklaserver.net:8080/upload",
                    "txg-speedtest.infinirc.com": "https://txg-speedtest.infinirc.com:8080/upload",
                    "teste.unifibranet.com.br": "https://teste.unifibranet.com.br:8080/upload",
                    "speedtest.lazco.dev": "https://speedtest.lazco.dev:8080/upload",
                    "speedtest-tpe.retn.net.prod.hosts.ooklaserver.net": "https://speedtest-tpe.retn.net.prod.hosts.ooklaserver.net:8080/upload",
                    "fetsz1.seed.net.tw.prod.hosts.ooklaserver.net": "https://fetsz1.seed.net.tw.prod.hosts.ooklaserver.net:8080/upload",
                    "tpv3-1.speedtest.idv.tw": "https://tpv3-1.speedtest.idv.tw:8080/upload",
                    "tp1.chtm.hinet.net": "https://tp1.chtm.hinet.net:8080/upload",
                    "spt1.seed.net.tw": "https://spt1.seed.net.tw:8080/upload",
                    "speedman.hyperoptic.com": "https://speedman.hyperoptic.com:8080/upload",
                    "ookla.nwip.io.prod.hosts.ooklaserver.net": "https://ookla.nwip.io.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net": "https://speedtest-1.edinburgh.network.as212655.net.prod.hosts.ooklaserver.net:8080/upload",
                    "testvelocidadmad.orange.es": "https://testvelocidadmad.orange.es:8080/upload",
                    "testvelocidadbar.orange.es": "https://testvelocidadbar.orange.es:8080/upload",
                    "speedtest-valencia.fibextelecom.net.prod.hosts.ooklaserver.net": "https://speedtest-valencia.fibextelecom.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.turk.net": "https://speedtest.turk.net:8080/upload",
                    "speedtest.vodafone.com.tr.prod.hosts.ooklaserver.net": "https://speedtest.vodafone.com.tr.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest3.vodafone.com.tr.prod.hosts.ooklaserver.net": "https://speedtest3.vodafone.com.tr.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.unidata.it.prod.hosts.ooklaserver.net": "https://speedtest.unidata.it.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1.top-ix.org.prod.hosts.ooklaserver.net": "https://speedtest1.top-ix.org.prod.hosts.ooklaserver.net:8080/upload",
                    "war-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net": "https://war-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/upload",
                    "kra-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net": "https://kra-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/upload",
                    "gda-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net": "https://gda-o1.speedtest.orange.pl.prod.hosts.ooklaserver.net:8080/upload",
                    "hel.speedtest.flavius.cloud.prod.hosts.ooklaserver.net": "https://hel.speedtest.flavius.cloud.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest2.saunalahti.fi.prod.hosts.ooklaserver.net": "https://speedtest2.saunalahti.fi.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-tampere.lounea.fi.prod.hosts.ooklaserver.net": "https://speedtest-tampere.lounea.fi.prod.hosts.ooklaserver.net:8080/upload",
                    "fibertest.bezeq.co.il": "https://fibertest.bezeq.co.il:8080/upload",
                    "speed1.live-mobile.net.prod.hosts.ooklaserver.net": "https://speed1.live-mobile.net.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest-hfa.hotnet.net.il.prod.hosts.ooklaserver.net": "https://speedtest-hfa.hotnet.net.il.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.logonbroadband.in.prod.hosts.ooklaserver.net": "https://speedtest.logonbroadband.in.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.worldphone.in": "https://speedtest.worldphone.in:8080/upload",
                    "speedtest.tnc.vodafoneidea.com": "https://speedtest.tnc.vodafoneidea.com:8080/upload",
                    "sto-gul-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net": "https://sto-gul-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/upload",
                    "gbg-shg-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net": "https://gbg-shg-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/upload",
                    "mmo-spv-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net": "https://mmo-spv-speedtest1.bahnhof.net.prod.hosts.ooklaserver.net:8080/upload",
                    "ams.speedtest.flavius.cloud.prod.hosts.ooklaserver.net": "https://ams.speedtest.flavius.cloud.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.ams.t-mobile.nl.prod.hosts.ooklaserver.net": "https://speedtest.ams.t-mobile.nl.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.dfn.nl": "https://speedtest.dfn.nl:8080/upload",
                    "speedtest.internetx.com.prod.hosts.ooklaserver.net": "https://speedtest.internetx.com.prod.hosts.ooklaserver.net:8080/upload",
                    "hmb-tc.wsqm.telekom-dienste.de": "https://hmb-tc.wsqm.telekom-dienste.de:8080/upload",
                    "speedtest.58243.as.prod.hosts.ooklaserver.net": "https://speedtest.58243.as.prod.hosts.ooklaserver.net:8080/upload",
                    "toronto.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://toronto.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/upload",
                    "vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://vancouver.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/upload",
                    "calgary.speedtest.telus.com.prod.hosts.ooklaserver.net": "https://calgary.speedtest.telus.com.prod.hosts.ooklaserver.net:8080/upload",
                    "stottawa.rogers.com": "https://stottawa.rogers.com:8080/upload",
                    "seattle.speedtest.centurylink.net": "https://seattle.speedtest.centurylink.net:8080/upload",
                    "speedtest.sjc.sonic.net": "https://speedtest.sjc.sonic.net:8080/upload",
                    "denver.speedtest.centurylink.net": "https://denver.speedtest.centurylink.net:8080/upload",
                    "speedtest.iad.fdcservers.net": "https://speedtest.iad.fdcservers.net:8080/upload",
                    "speedtest03.bluestreamfiber.net.prod.hosts.ooklaserver.net": "https://speedtest03.bluestreamfiber.net.prod.hosts.ooklaserver.net:8080/upload",
                    "syd1.speedtest.telstra.net": "https://syd1.speedtest.telstra.net:8080/upload",
                    "mel1.speedtest.telstra.net": "https://mel1.speedtest.telstra.net:8080/upload",
                    "brs1.speedtest.telstra.net": "https://brs1.speedtest.telstra.net:8080/upload",
                    "per1.speedtest.telstra.net": "https://per1.speedtest.telstra.net:8080/upload",
                    "speedtest-sydney.optusnet.com.au": "https://speedtest-sydney.optusnet.com.au:8080/upload",
                    "speedtest.singnet.com.sg.prod.hosts.ooklaserver.net": "https://speedtest.singnet.com.sg.prod.hosts.ooklaserver.net:8080/upload",
                    "m1speedtest1.m1net.com.sg": "https://m1speedtest1.m1net.com.sg:8080/upload",
                    "speedtest.myrepublic.com.sg": "https://speedtest.myrepublic.com.sg:8080/upload",
                    "speedtest10.vqbn.com.prod.hosts.ooklaserver.net": "https://speedtest10.vqbn.com.prod.hosts.ooklaserver.net:8080/upload",
                    "server-67564.prod.hosts.ooklaserver.net": "https://server-67564.prod.hosts.ooklaserver.net:8080/upload",
                    "ookla.mbspeed.net": "https://ookla.mbspeed.net:8080/upload",
                    "ookla2.mbspeed.net": "https://ookla2.mbspeed.net:8080/upload",
                    "speed.udx.icscoe.jp": "https://speed.udx.icscoe.jp:8080/upload",
                ]
                let sorted = probed
                    .filter { $0.1 < .greatestFiniteMagnitude }
                    .sorted { $0.1 < $1.1 }
                autoDownloadURLs = sorted.compactMap { jpDownload[$0.0] }
                autoUploadURLs = ["https://speed.cloudflare.com/__up"]
                    + sorted.compactMap { jpUpload[$0.0] }
            }
            // 国内模式：下载、上传都按延迟从快到慢排，最快的分到更多连接
            if node.isChina {
                let mirrorURL: [String: String] = [
                    "tjrate.tjtele.com": "https://tjrate.tjtele.com:8080/download?size=8000000",
                    "speed.bajianjun.com": "https://speed.bajianjun.com:8080/download?size=8000000",
                    "speedtest.sz.gd.shunshiidc.com": "https://speedtest.sz.gd.shunshiidc.com:8080/download?size=8000000",
                    "speedtest.eastcom.site": "https://speedtest.eastcom.site:8080/download?size=8000000",
                    "speedtest2.niutk.com": "https://speedtest2.niutk.com:8080/download?size=8000000",
                    "speedtest.cnscn96655.com": "https://speedtest.cnscn96655.com:8080/download?size=8000000",
                    "upload1.testspeed.cdn16.com": "https://upload1.testspeed.cdn16.com:8080/download?size=8000000",
                    "unicomspeedtest.com": "https://unicomspeedtest.com:8080/download?size=8000000",
                    "hin-sanya1.netcute.com": "https://hin-sanya1.netcute.com:8080/download?size=8000000",
                    "222.28.94.249": "http://222.28.94.249/backend/garbage",
                    "xnfz.seu.edu.cn": "https://xnfz.seu.edu.cn/speed/garbage.php",
                    "speedtest.shu.edu.cn": "https://speedtest.shu.edu.cn/backend/garbage.php",
                    "speedtest6.shu.edu.cn": "https://speedtest6.shu.edu.cn/backend/garbage.php",
                    "speedtest.zju.edu.cn": "http://speedtest.zju.edu.cn/garbage.php",
                    "www.lib.whu.edu.cn": "https://www.lib.whu.edu.cn/speedtest/backend/garbage.php",
                    "iptv.tsinghua.edu.cn": "http://iptv.tsinghua.edu.cn/st/garbage.php",
                    "wsus.sjtu.edu.cn": "http://wsus.sjtu.edu.cn/speedtest/backend/garbage.php",
                    "test6.ustc.edu.cn": "https://test6.ustc.edu.cn/backend/garbage.php",
                    "speed.neu.edu.cn": "http://speed.neu.edu.cn/fastgarbage.php",
                    "speed.neu6.edu.cn": "http://speed.neu6.edu.cn/fastgarbage.php",
                    "mirrors.huaweicloud.com": "https://mirrors.huaweicloud.com/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
                    "mirrors.aliyun.com": "https://mirrors.aliyun.com/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
                    "mirrors.tuna.tsinghua.edu.cn": "https://mirrors.tuna.tsinghua.edu.cn/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
                    "mirror.nju.edu.cn": "https://mirror.nju.edu.cn/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
                    "mirrors.zju.edu.cn": "https://mirrors.zju.edu.cn/ubuntu-releases/24.04/ubuntu-24.04.5.1-desktop-amd64.iso",
                    "csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net": "https://csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.jsqiuying.com": "https://speedtest.jsqiuying.com:8080/download?size=8000000",
                    "speedtest.139play.com.prod.hosts.ooklaserver.net": "https://speedtest.139play.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "node-112-45-112-83.speedtest.cn": "https://node-112-45-112-83.speedtest.cn:51090/download?size=8000000",
                    "speedtest1.sc.chinamobile.com": "https://speedtest1.sc.chinamobile.com:8080/download?size=8000000",
                    "node-183-213-92-194.speedtest.cn": "https://node-183-213-92-194.speedtest.cn:51090/download?size=8000000",
                    "node-183-213-92-198.speedtest.cn": "https://node-183-213-92-198.speedtest.cn:51090/download?size=8000000",
                    "node-36-250-1-90.speedtest.cn": "https://node-36-250-1-90.speedtest.cn:51090/download?size=8000000",
                    "node-124-160-78-98.speedtest.cn": "https://node-124-160-78-98.speedtest.cn:51090/download?size=8000000",
                    "node-124-93-198-18.speedtest.cn": "https://node-124-93-198-18.speedtest.cn:51090/download?size=8000000",
                    "node-218-26-162-114.speedtest.cn": "https://node-218-26-162-114.speedtest.cn:51090/download?size=8000000",
                    "cuscspeed.169ol.com.prod.hosts.ooklaserver.net": "https://cuscspeed.169ol.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "node-221-10-136-162.speedtest.cn": "https://node-221-10-136-162.speedtest.cn:51090/download?size=8000000",
                    "5g.shunicomtest.com.prod.hosts.ooklaserver.net": "https://5g.shunicomtest.com.prod.hosts.ooklaserver.net:8088/download?size=8000000",
                    "beijing.unicomtest.com": "https://beijing.unicomtest.com:8080/download?size=8000000",
                    "node-218-25-6-190.speedtest.cn": "https://node-218-25-6-190.speedtest.cn:51090/download?size=8000000",
                    "server-24447.prod.hosts.ooklaserver.net": "https://server-24447.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mobile.shunicomtest.com.prod.hosts.ooklaserver.net": "https://mobile.shunicomtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net": "https://5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net": "https://4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net": "https://cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net": "https://cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "node-59-175-206-86.speedtest.cn": "https://node-59-175-206-86.speedtest.cn:51090/download?size=8000000",
                    "vipspeedtest8.wuhan.net.cn": "https://vipspeedtest8.wuhan.net.cn:8080/download?size=8000000",
                    "node-219-150-218-123.speedtest.cn": "https://node-219-150-218-123.speedtest.cn:51090/download?size=8000000",
                    "node-125-76-88-10.speedtest.cn": "https://node-125-76-88-10.speedtest.cn:51090/download?size=8000000",
                    "node-58-49-35-34.speedtest.cn": "https://node-58-49-35-34.speedtest.cn:51090/download?size=8000000",
                    "speedtest1.online.sh.cn": "https://speedtest1.online.sh.cn:8080/download?size=8000000",
                    "node-117-91-186-195.speedtest.cn": "https://node-117-91-186-195.speedtest.cn:51090/download?size=8000000",
                    "speedtest.dukekunshan.edu.cn": "https://speedtest.dukekunshan.edu.cn:8080/download?size=8000000",
                    "speedtest.wasu.cn.prod.hosts.ooklaserver.net": "https://speedtest.wasu.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1.sc.189.cn.prod.hosts.ooklaserver.net": "http://speedtest1.sc.189.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mycuspeed.169ol.com": "http://mycuspeed.169ol.com:8080/download?size=8000000",
                    "hntelecom5g.cn": "http://hntelecom5g.cn:8080/download?size=8000000",
                    "beijing.unicomtest.com.prod.hosts.ooklaserver.net": "http://beijing.unicomtest.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "36.250.1.90": "http://36.250.1.90:8080/download?size=8000000",
                    "speedtest.jsqiuying.com.prod.hosts.ooklaserver.net": "http://speedtest.jsqiuying.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "mycuspeed.169ol.com.prod.hosts.ooklaserver.net": "http://mycuspeed.169ol.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "node-111-42-93-106.speedtest.cn": "https://node-111-42-93-106.speedtest.cn:51090/download?size=8000000",
                    "node-111-42-93-105.speedtest.cn": "https://node-111-42-93-105.speedtest.cn:51090/download?size=8000000",
                    "speedtest1.cqccn.com.prod.hosts.ooklaserver.net": "https://speedtest1.cqccn.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net": "https://speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net": "https://speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net": "https://speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net:8080/download?size=8000000",
                    "www2.unicomtest.com": "https://www2.unicomtest.com:8080/download?size=8000000",
                    "bj3.unicomtest.com": "https://bj3.unicomtest.com:8080/download?size=8000000",
                    "speedtest1.tj.chinamobile.com": "https://speedtest1.tj.chinamobile.com:8080/download?size=8000000",
                    "speedtest3.online.tj.cn": "https://speedtest3.online.tj.cn:8080/download?size=8000000",
                    "speedtest1.he.chinamobile.com": "https://speedtest1.he.chinamobile.com:8080/download?size=8000000",
                    "5g.unicomjnwy.com": "https://5g.unicomjnwy.com:8080/download?size=8000000",
                    "speedtest2.sd.huawei.com": "https://speedtest2.sd.huawei.com:8080/download?size=8000000",
                    "testsx.njgean.com": "https://testsx.njgean.com:8080/download?size=8000000",
                    "nmgspeedtest1.ffcs.cn": "https://nmgspeedtest1.ffcs.cn:8080/download?size=8000000",
                    "speedtest4.nm.chinamobile.com": "https://speedtest4.nm.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.sd.huawei.com": "https://speedtest1.sd.huawei.com:8080/download?size=8000000",
                    "speedtest3.sd.huawei.com": "https://speedtest3.sd.huawei.com:8080/download?size=8000000",
                    "speedtest1.ah.chinamobile.com": "https://speedtest1.ah.chinamobile.com:8080/download?size=8000000",
                    "5ghenan.ha.chinamobile.com": "https://5ghenan.ha.chinamobile.com:8080/download?size=8000000",
                    "speedtest3.nm.chinamobile.com": "https://speedtest3.nm.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.ln.chinamobile.com": "https://speedtest1.ln.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.jlinfo.jl.cn": "https://speedtest1.jlinfo.jl.cn:8080/download?size=8000000",
                    "speedtest1.nx.chinamobile.com": "https://speedtest1.nx.chinamobile.com:8080/download?size=8000000",
                    "speedtest.nx.chinamobile.com": "https://speedtest.nx.chinamobile.com:8080/download?size=8000000",
                    "nxlt5g.icu": "https://nxlt5g.icu:8080/download?size=8000000",
                    "112.122.10.26": "https://112.122.10.26:8080/download?size=8000000",
                    "speedtest1.ah163.com": "https://speedtest1.ah163.com:8080/download?size=8000000",
                    "speedtest2.ah.chinamobile.com": "https://speedtest2.ah.chinamobile.com:8080/download?size=8000000",
                    "4glianyungang1.speedtest.jsinfo.net": "https://4glianyungang1.speedtest.jsinfo.net:8080/download?size=8000000",
                    "speedtest02.js165.com": "https://speedtest02.js165.com:8080/download?size=8000000",
                    "owa.eastcom-sw.com": "https://owa.eastcom-sw.com:8080/download?size=8000000",
                    "speedtest.zjmobile.com": "https://speedtest.zjmobile.com:8080/download?size=8000000",
                    "5gnanjing.speedtest.jsinfo.net": "https://5gnanjing.speedtest.jsinfo.net:8080/download?size=8000000",
                    "speedtest1.sn.chinamobile.com": "https://speedtest1.sn.chinamobile.com:8080/download?size=8000000",
                    "xatest.wo-xa.com": "https://xatest.wo-xa.com:8080/download?size=8000000",
                    "speedtest.one-punch.win": "https://speedtest.one-punch.win:8080/download?size=8000000",
                    "changzhou.bestlink.com.cn": "https://changzhou.bestlink.com.cn:8080/download?size=8000000",
                    "cmnet-speed.com": "https://cmnet-speed.com:8080/download?size=8000000",
                    "speedtest-dku.oit.duke.edu": "https://speedtest-dku.oit.duke.edu:8080/download?size=8000000",
                    "5gtest.hl.chinamobile.com": "https://5gtest.hl.chinamobile.com:8080/download?size=8000000",
                    "113.57.249.2": "https://113.57.249.2:8080/download?size=8000000",
                    "vipspeedtest1.wuhan.net.cn": "https://vipspeedtest1.wuhan.net.cn:8080/download?size=8000000",
                    "speedtest.shunicomtest.com": "https://speedtest.shunicomtest.com:8080/download?size=8000000",
                    "cmshqzst.com": "https://cmshqzst.com:8080/download?size=8000000",
                    "speedtest4.sh.chinamobile.com": "https://speedtest4.sh.chinamobile.com:8080/download?size=8000000",
                    "ltetest1.139site.com": "https://ltetest1.139site.com:8080/download?size=8000000",
                    "hz5gsp2.zj186.com": "https://hz5gsp2.zj186.com:8080/download?size=8000000",
                    "122.229.136.10": "https://122.229.136.10:8080/download?size=8000000",
                    "lanzhouunicom.com": "https://lanzhouunicom.com:8080/download?size=8000000",
                    "speedtest1.gs.chinamobile.com": "https://speedtest1.gs.chinamobile.com:8080/download?size=8000000",
                    "speedtest.bajianjun.com": "https://speedtest.bajianjun.com:8080/download?size=8000000",
                    "ltetest3.139site.com": "https://ltetest3.139site.com:8080/download?size=8000000",
                    "speedtest.nc.jx.chinamobile.com": "https://speedtest.nc.jx.chinamobile.com:8080/download?size=8000000",
                    "speedtest2.hn.chinamobile.com": "https://speedtest2.hn.chinamobile.com:8080/download?size=8000000",
                    "speedtest01.hn165.com": "https://speedtest01.hn165.com:8080/download?size=8000000",
                    "mygod998.vicp.net": "https://mygod998.vicp.net:8080/download?size=8000000",
                    "speedtest02.hn165.com": "https://speedtest02.hn165.com:8080/download?size=8000000",
                    "speedtest2.cq.chinamobile.com": "https://speedtest2.cq.chinamobile.com:8080/download?size=8000000",
                    "speedtest.cqwin.com": "https://speedtest.cqwin.com:8080/download?size=8000000",
                    "speed.cqtelecom.com.cn": "https://speed.cqtelecom.com.cn:8080/download?size=8000000",
                    "speedtest1.wangjia.net": "https://speedtest1.wangjia.net:8080/download?size=8000000",
                    "speedtest2.sc.chinamobile.com": "https://speedtest2.sc.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.sc.189.cn": "https://speedtest1.sc.189.cn:8080/download?size=8000000",
                    "upload1.testspeed.kaopuyun.com": "https://upload1.testspeed.kaopuyun.com:8080/download?size=8000000",
                    "speedtest1.fj.chinamobile.com": "https://speedtest1.fj.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.gz.chinamobile.com": "https://speedtest1.gz.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.gzuni.com": "https://speedtest1.gzuni.com:8080/download?size=8000000",
                    "speedtest1.gd.chinamobile.com": "https://speedtest1.gd.chinamobile.com:8080/download?size=8000000",
                    "www.gdspeedtest.com": "https://www.gdspeedtest.com:8080/download?size=8000000",
                    "speedtest.75510010.com": "https://speedtest.75510010.com:8080/download?size=8000000",
                    "speedtest3.gd.chinamobile.com": "https://speedtest3.gd.chinamobile.com:8080/download?size=8000000",
                    "speedtest1.gx.chinamobile.com": "https://speedtest1.gx.chinamobile.com:8080/download?size=8000000",
                    "speed4.gxmenjin.com": "https://speed4.gxmenjin.com:8080/download?size=8000000",
                    "121.31.15.130": "https://121.31.15.130:8080/download?size=8000000",
                    "speedtest1.yncuc.net": "https://speedtest1.yncuc.net:8080/download?size=8000000",
                    "speedtest1.hi.chinamobile.com": "https://speedtest1.hi.chinamobile.com:8080/download?size=8000000",
                    "speedtest6.xj.chinamobile.com": "https://speedtest6.xj.chinamobile.com:8080/download?size=8000000",
                    "4g.xj169.com": "https://4g.xj169.com:8080/download?size=8000000",
                    "speedtest.open189.net": "https://speedtest.open189.net:8080/download?size=8000000",
                    "speedtest1.xz.chinamobile.com": "https://speedtest1.xz.chinamobile.com:8080/download?size=8000000",
                ]
                let uploadURL: [String: String] = [
                    "tjrate.tjtele.com": "https://tjrate.tjtele.com:8080/upload",
                    "speed.bajianjun.com": "https://speed.bajianjun.com:8080/upload",
                    "speedtest.sz.gd.shunshiidc.com": "https://speedtest.sz.gd.shunshiidc.com:8080/upload",
                    "speedtest.eastcom.site": "https://speedtest.eastcom.site:8080/upload",
                    "speedtest2.niutk.com": "https://speedtest2.niutk.com:8080/upload",
                    "speedtest.cnscn96655.com": "https://speedtest.cnscn96655.com:8080/upload",
                    "upload1.testspeed.cdn16.com": "https://upload1.testspeed.cdn16.com:8080/upload",
                    "unicomspeedtest.com": "https://unicomspeedtest.com:8080/upload",
                    "hin-sanya1.netcute.com": "https://hin-sanya1.netcute.com:8080/upload",
                    "222.28.94.249": "http://222.28.94.249/backend/empty",
                    "xnfz.seu.edu.cn": "https://xnfz.seu.edu.cn/speed/empty.php",
                    "speedtest.shu.edu.cn": "https://speedtest.shu.edu.cn/backend/empty.php",
                    "speedtest6.shu.edu.cn": "https://speedtest6.shu.edu.cn/backend/empty.php",
                    "speedtest.zju.edu.cn": "http://speedtest.zju.edu.cn/empty.php",
                    "www.lib.whu.edu.cn": "https://www.lib.whu.edu.cn/speedtest/backend/empty.php",
                    "iptv.tsinghua.edu.cn": "http://iptv.tsinghua.edu.cn/st/empty.php",
                    "wsus.sjtu.edu.cn": "http://wsus.sjtu.edu.cn/speedtest/backend/empty.php",
                    "test6.ustc.edu.cn": "https://test6.ustc.edu.cn/backend/empty.php",
                    "speed.neu.edu.cn": "http://speed.neu.edu.cn/empty.php",
                    "speed.neu6.edu.cn": "http://speed.neu6.edu.cn/empty.php",
                    "csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net": "https://csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.jsqiuying.com": "https://speedtest.jsqiuying.com:8080/upload",
                    "speedtest.139play.com.prod.hosts.ooklaserver.net": "https://speedtest.139play.com.prod.hosts.ooklaserver.net:8080/upload",
                    "node-112-45-112-83.speedtest.cn": "https://node-112-45-112-83.speedtest.cn:51090/upload",
                    "speedtest1.sc.chinamobile.com": "https://speedtest1.sc.chinamobile.com:8080/upload",
                    "node-183-213-92-194.speedtest.cn": "https://node-183-213-92-194.speedtest.cn:51090/upload",
                    "node-183-213-92-198.speedtest.cn": "https://node-183-213-92-198.speedtest.cn:51090/upload",
                    "node-36-250-1-90.speedtest.cn": "https://node-36-250-1-90.speedtest.cn:51090/upload",
                    "node-124-160-78-98.speedtest.cn": "https://node-124-160-78-98.speedtest.cn:51090/upload",
                    "node-124-93-198-18.speedtest.cn": "https://node-124-93-198-18.speedtest.cn:51090/upload",
                    "node-218-26-162-114.speedtest.cn": "https://node-218-26-162-114.speedtest.cn:51090/upload",
                    "cuscspeed.169ol.com.prod.hosts.ooklaserver.net": "https://cuscspeed.169ol.com.prod.hosts.ooklaserver.net:8080/upload",
                    "node-221-10-136-162.speedtest.cn": "https://node-221-10-136-162.speedtest.cn:51090/upload",
                    "5g.shunicomtest.com.prod.hosts.ooklaserver.net": "https://5g.shunicomtest.com.prod.hosts.ooklaserver.net:8088/upload",
                    "beijing.unicomtest.com": "https://beijing.unicomtest.com:8080/upload",
                    "node-218-25-6-190.speedtest.cn": "https://node-218-25-6-190.speedtest.cn:51090/upload",
                    "server-24447.prod.hosts.ooklaserver.net": "https://server-24447.prod.hosts.ooklaserver.net:8080/upload",
                    "mobile.shunicomtest.com.prod.hosts.ooklaserver.net": "https://mobile.shunicomtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net": "https://5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/upload",
                    "4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net": "https://4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080/upload",
                    "cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net": "https://cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net": "https://cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "node-59-175-206-86.speedtest.cn": "https://node-59-175-206-86.speedtest.cn:51090/upload",
                    "vipspeedtest8.wuhan.net.cn": "https://vipspeedtest8.wuhan.net.cn:8080/upload",
                    "node-219-150-218-123.speedtest.cn": "https://node-219-150-218-123.speedtest.cn:51090/upload",
                    "node-125-76-88-10.speedtest.cn": "https://node-125-76-88-10.speedtest.cn:51090/upload",
                    "node-58-49-35-34.speedtest.cn": "https://node-58-49-35-34.speedtest.cn:51090/upload",
                    "speedtest1.online.sh.cn": "https://speedtest1.online.sh.cn:8080/upload",
                    "node-117-91-186-195.speedtest.cn": "https://node-117-91-186-195.speedtest.cn:51090/upload",
                    "speedtest.dukekunshan.edu.cn": "https://speedtest.dukekunshan.edu.cn:8080/upload",
                    "5gtest.shangdu.com": "http://5gtest.shangdu.com:8080/upload",
                    "speedtest.wasu.cn.prod.hosts.ooklaserver.net": "https://speedtest.wasu.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1.sc.189.cn.prod.hosts.ooklaserver.net": "http://speedtest1.sc.189.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "mycuspeed.169ol.com": "http://mycuspeed.169ol.com:8080/upload",
                    "hntelecom5g.cn": "http://hntelecom5g.cn:8080/upload",
                    "beijing.unicomtest.com.prod.hosts.ooklaserver.net": "http://beijing.unicomtest.com.prod.hosts.ooklaserver.net:8080/upload",
                    "36.250.1.90": "http://36.250.1.90:8080/upload",
                    "speedtest.jsqiuying.com.prod.hosts.ooklaserver.net": "http://speedtest.jsqiuying.com.prod.hosts.ooklaserver.net:8080/upload",
                    "mycuspeed.169ol.com.prod.hosts.ooklaserver.net": "http://mycuspeed.169ol.com.prod.hosts.ooklaserver.net:8080/upload",
                    "node-111-42-93-106.speedtest.cn": "https://node-111-42-93-106.speedtest.cn:51090/upload",
                    "node-111-42-93-105.speedtest.cn": "https://node-111-42-93-105.speedtest.cn:51090/upload",
                    "speedtest1.cqccn.com.prod.hosts.ooklaserver.net": "https://speedtest1.cqccn.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net": "https://speedtest1.dpdfsd.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net": "https://speedtest2.dpdfsd.com.prod.hosts.ooklaserver.net:8080/upload",
                    "speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net": "https://speedtest.bmcc.com.cn.prod.hosts.ooklaserver.net:8080/upload",
                    "www2.unicomtest.com": "https://www2.unicomtest.com:8080/upload",
                    "bj3.unicomtest.com": "https://bj3.unicomtest.com:8080/upload",
                    "speedtest1.tj.chinamobile.com": "https://speedtest1.tj.chinamobile.com:8080/upload",
                    "speedtest3.online.tj.cn": "https://speedtest3.online.tj.cn:8080/upload",
                    "speedtest1.he.chinamobile.com": "https://speedtest1.he.chinamobile.com:8080/upload",
                    "5g.unicomjnwy.com": "https://5g.unicomjnwy.com:8080/upload",
                    "speedtest2.sd.huawei.com": "https://speedtest2.sd.huawei.com:8080/upload",
                    "testsx.njgean.com": "https://testsx.njgean.com:8080/upload",
                    "nmgspeedtest1.ffcs.cn": "https://nmgspeedtest1.ffcs.cn:8080/upload",
                    "speedtest4.nm.chinamobile.com": "https://speedtest4.nm.chinamobile.com:8080/upload",
                    "speedtest1.sd.huawei.com": "https://speedtest1.sd.huawei.com:8080/upload",
                    "speedtest3.sd.huawei.com": "https://speedtest3.sd.huawei.com:8080/upload",
                    "speedtest1.ah.chinamobile.com": "https://speedtest1.ah.chinamobile.com:8080/upload",
                    "5ghenan.ha.chinamobile.com": "https://5ghenan.ha.chinamobile.com:8080/upload",
                    "speedtest3.nm.chinamobile.com": "https://speedtest3.nm.chinamobile.com:8080/upload",
                    "speedtest1.ln.chinamobile.com": "https://speedtest1.ln.chinamobile.com:8080/upload",
                    "speedtest1.jlinfo.jl.cn": "https://speedtest1.jlinfo.jl.cn:8080/upload",
                    "speedtest1.nx.chinamobile.com": "https://speedtest1.nx.chinamobile.com:8080/upload",
                    "speedtest.nx.chinamobile.com": "https://speedtest.nx.chinamobile.com:8080/upload",
                    "nxlt5g.icu": "https://nxlt5g.icu:8080/upload",
                    "112.122.10.26": "https://112.122.10.26:8080/upload",
                    "speedtest1.ah163.com": "https://speedtest1.ah163.com:8080/upload",
                    "speedtest2.ah.chinamobile.com": "https://speedtest2.ah.chinamobile.com:8080/upload",
                    "4glianyungang1.speedtest.jsinfo.net": "https://4glianyungang1.speedtest.jsinfo.net:8080/upload",
                    "speedtest02.js165.com": "https://speedtest02.js165.com:8080/upload",
                    "owa.eastcom-sw.com": "https://owa.eastcom-sw.com:8080/upload",
                    "speedtest.zjmobile.com": "https://speedtest.zjmobile.com:8080/upload",
                    "5gnanjing.speedtest.jsinfo.net": "https://5gnanjing.speedtest.jsinfo.net:8080/upload",
                    "speedtest1.sn.chinamobile.com": "https://speedtest1.sn.chinamobile.com:8080/upload",
                    "xatest.wo-xa.com": "https://xatest.wo-xa.com:8080/upload",
                    "speedtest.one-punch.win": "https://speedtest.one-punch.win:8080/upload",
                    "changzhou.bestlink.com.cn": "https://changzhou.bestlink.com.cn:8080/upload",
                    "cmnet-speed.com": "https://cmnet-speed.com:8080/upload",
                    "speedtest-dku.oit.duke.edu": "https://speedtest-dku.oit.duke.edu:8080/upload",
                    "5gtest.hl.chinamobile.com": "https://5gtest.hl.chinamobile.com:8080/upload",
                    "113.57.249.2": "https://113.57.249.2:8080/upload",
                    "vipspeedtest1.wuhan.net.cn": "https://vipspeedtest1.wuhan.net.cn:8080/upload",
                    "speedtest.shunicomtest.com": "https://speedtest.shunicomtest.com:8080/upload",
                    "cmshqzst.com": "https://cmshqzst.com:8080/upload",
                    "speedtest4.sh.chinamobile.com": "https://speedtest4.sh.chinamobile.com:8080/upload",
                    "ltetest1.139site.com": "https://ltetest1.139site.com:8080/upload",
                    "hz5gsp2.zj186.com": "https://hz5gsp2.zj186.com:8080/upload",
                    "122.229.136.10": "https://122.229.136.10:8080/upload",
                    "lanzhouunicom.com": "https://lanzhouunicom.com:8080/upload",
                    "speedtest1.gs.chinamobile.com": "https://speedtest1.gs.chinamobile.com:8080/upload",
                    "speedtest.bajianjun.com": "https://speedtest.bajianjun.com:8080/upload",
                    "ltetest3.139site.com": "https://ltetest3.139site.com:8080/upload",
                    "speedtest.nc.jx.chinamobile.com": "https://speedtest.nc.jx.chinamobile.com:8080/upload",
                    "speedtest2.hn.chinamobile.com": "https://speedtest2.hn.chinamobile.com:8080/upload",
                    "speedtest01.hn165.com": "https://speedtest01.hn165.com:8080/upload",
                    "mygod998.vicp.net": "https://mygod998.vicp.net:8080/upload",
                    "speedtest02.hn165.com": "https://speedtest02.hn165.com:8080/upload",
                    "speedtest2.cq.chinamobile.com": "https://speedtest2.cq.chinamobile.com:8080/upload",
                    "speedtest.cqwin.com": "https://speedtest.cqwin.com:8080/upload",
                    "speed.cqtelecom.com.cn": "https://speed.cqtelecom.com.cn:8080/upload",
                    "speedtest1.wangjia.net": "https://speedtest1.wangjia.net:8080/upload",
                    "speedtest2.sc.chinamobile.com": "https://speedtest2.sc.chinamobile.com:8080/upload",
                    "speedtest1.sc.189.cn": "https://speedtest1.sc.189.cn:8080/upload",
                    "upload1.testspeed.kaopuyun.com": "https://upload1.testspeed.kaopuyun.com:8080/upload",
                    "speedtest1.fj.chinamobile.com": "https://speedtest1.fj.chinamobile.com:8080/upload",
                    "speedtest1.gz.chinamobile.com": "https://speedtest1.gz.chinamobile.com:8080/upload",
                    "speedtest1.gzuni.com": "https://speedtest1.gzuni.com:8080/upload",
                    "speedtest1.gd.chinamobile.com": "https://speedtest1.gd.chinamobile.com:8080/upload",
                    "www.gdspeedtest.com": "https://www.gdspeedtest.com:8080/upload",
                    "speedtest.75510010.com": "https://speedtest.75510010.com:8080/upload",
                    "speedtest3.gd.chinamobile.com": "https://speedtest3.gd.chinamobile.com:8080/upload",
                    "speedtest1.gx.chinamobile.com": "https://speedtest1.gx.chinamobile.com:8080/upload",
                    "speed4.gxmenjin.com": "https://speed4.gxmenjin.com:8080/upload",
                    "121.31.15.130": "https://121.31.15.130:8080/upload",
                    "speedtest1.yncuc.net": "https://speedtest1.yncuc.net:8080/upload",
                    "speedtest1.hi.chinamobile.com": "https://speedtest1.hi.chinamobile.com:8080/upload",
                    "speedtest6.xj.chinamobile.com": "https://speedtest6.xj.chinamobile.com:8080/upload",
                    "4g.xj169.com": "https://4g.xj169.com:8080/upload",
                    "speedtest.open189.net": "https://speedtest.open189.net:8080/upload",
                    "speedtest1.xz.chinamobile.com": "https://speedtest1.xz.chinamobile.com:8080/upload",
                ]
                let sorted = probed
                    .filter { $0.1 < .greatestFiniteMagnitude }
                    .sorted { $0.1 < $1.1 }
                autoDownloadURLs = Array(sorted.compactMap { mirrorURL[$0.0] }.prefix(16))
                // 出口是国外 IP（开代理）时国内节点可能连不上，加 Cloudflare 兜底
                if node == .chinaAuto {
                    autoDownloadURLs += ["https://speed.cloudflare.com/__down?bytes=8000000",
                                         "https://speed.cloudflare.com/__down?bytes=8000000"]
                }
                let cf = "https://speed.cloudflare.com/__up"
                autoUploadURLs = [cf, cf, cf] + sorted.prefix(16).compactMap { uploadURL[$0.0] }
            }
            guard best < .greatestFiniteMagnitude else {
                throw URLError(.cannotConnectToHost)
            }
            var samples: [Double] = []
            var failures = 0
            let total = 50
            for i in 0..<total {
                if gen != runGeneration { return }
                var sample = await tcpPing(host: bestHost, port: bestPort)
                if sample == nil {
                    // 失败先重试一次，服务器限速误报不算丢包
                    try? await Task.sleep(nanoseconds: 100_000_000)
                    sample = await tcpPing(host: bestHost, port: bestPort)
                }
                if let ms = sample {
                    samples.append(ms)
                    ping = samples.reduce(0, +) / Double(samples.count)
                } else {
                    failures += 1
                    loss = Double(failures) / Double(total) * 100
                }
                progress = Double(i + 1) / Double(total)
                try? await Task.sleep(nanoseconds: 60_000_000)
            }
            guard samples.count >= 2 else { throw URLError(.cannotConnectToHost) }
            // 去掉最高和最低的 20%，偶发尖峰不拉高延迟
            ping = samples.reduce(0, +) / Double(samples.count)
            var diffs: [Double] = []
            for i in 1..<samples.count { diffs.append(abs(samples[i] - samples[i - 1])) }
            let sortedDiffs = diffs.sorted()
            jitter = sortedDiffs[sortedDiffs.count / 2]
            return
        }

        let config = URLSessionConfiguration.ephemeral
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.timeoutIntervalForRequest = 5
        let session = URLSession(configuration: config)
        defer { session.finishTasksAndInvalidate() }

        // 先在候选线路里挑响应最快的（国内四镜像选优），再正式采样
        var chosen = node.pingURL
        if node.pingCandidates.count > 1 {
            var best = Double.greatestFiniteMagnitude
            for cand in node.pingCandidates {
                guard let url = URL(string: cand) else { continue }
                var req = URLRequest(url: url)
                req.httpMethod = "HEAD"
                req.timeoutInterval = 3
                let t0 = CFAbsoluteTimeGetCurrent()
                if (try? await session.data(for: req)) != nil {
                    let ms = (CFAbsoluteTimeGetCurrent() - t0) * 1000
                    if ms < best { best = ms; chosen = cand }
                }
            }
        }

        var samples: [Double] = []
        var failures = 0
        let total = 51   // 第 1 次用于建立连接，不计入；其余 50 次统计丢包
        for i in 0..<total {
            // HEAD 请求不带随机参数，避免绕过 CDN 缓存回源拉高延迟
            let target = node.pingUsesHead
                ? chosen
                : "\(chosen)\(chosen.contains("?") ? "&" : "?")r=\(UUID().uuidString)"
            guard let url = URL(string: target) else { continue }
            var req = URLRequest(url: url)
            if node.pingUsesHead { req.httpMethod = "HEAD" }   // 文件型节点只测响应头
            let t0 = CFAbsoluteTimeGetCurrent()
            do {
                _ = try await session.data(for: req)
            } catch {
                if i == 0 { throw error }
                failures += 1
                loss = Double(failures) / Double(total - 1) * 100
                continue
            }
            let ms = (CFAbsoluteTimeGetCurrent() - t0) * 1000
            if i > 0 {
                samples.append(ms)
                ping = samples.reduce(0, +) / Double(samples.count)
            }
            progress = Double(i + 1) / Double(total)
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
        guard samples.count >= 2 else { throw URLError(.cannotConnectToHost) }

        var diffs: [Double] = []
        for i in 1..<samples.count { diffs.append(abs(samples[i] - samples[i - 1])) }
        jitter = diffs.reduce(0, +) / Double(diffs.count)
    }

    // 下载 / 上传吞吐量
    private func runThroughput(upload isUpload: Bool, gen: Int) async -> Double {
        let counter = ByteCounter()
        let config = URLSessionConfiguration.ephemeral
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.urlCache = nil
        config.timeoutIntervalForRequest = 15
        config.httpMaximumConnectionsPerHost = 32

        // 多个独立 Session = 多条 TCP 连接，避免 HTTP/2 单连接在高延迟下跑不满
        var sessions: [URLSession] = []
        if isUpload {
            let payload = Data(count: 1_000_000)
            let upURLs = ((node.isChina || node == .cloudflare || node == .globalHongKong || node == .globalMacau || node == .globalTaiwan || node == .globalTokyo || node == .globalSeoul || node == .globalSingapore || node == .globalSydney || node == .globalLosAngeles || node == .globalCanada || node == .globalGermany || node == .globalNetherlands || node == .globalSweden || node == .globalIndia || node == .globalIsrael || node == .globalFinland || node == .globalPoland || node == .globalItaly || node == .globalTurkey || node == .globalSpain || node == .globalUK || node == .globalPakistan) && !autoUploadURLs.isEmpty)
                ? autoUploadURLs : node.uploadURLs
            for i in 0..<max(15, upURLs.count * 2) {
                var req = URLRequest(url: URL(string: upURLs[i % upURLs.count])!)
                req.httpMethod = "POST"
                req.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
                let delegate = UploadDelegate(counter: counter, request: req, payload: payload)
                let s = URLSession(configuration: config, delegate: delegate, delegateQueue: nil)
                sessions.append(s); activeSessions.append(s)
                for _ in 0..<2 { s.uploadTask(with: req, from: payload).resume() }
            }
        } else {
            // 全球十四条线路并行 36 路；国内保持 20 路
            let sessionCount = node.isChina ? 12 : 18
            let urls = ((node == .cloudflare || node.isChina || node == .globalHongKong || node == .globalMacau || node == .globalTaiwan || node == .globalTokyo || node == .globalSeoul || node == .globalSingapore || node == .globalSydney || node == .globalLosAngeles || node == .globalCanada || node == .globalGermany || node == .globalNetherlands || node == .globalSweden || node == .globalIndia || node == .globalIsrael || node == .globalFinland || node == .globalPoland || node == .globalItaly || node == .globalTurkey || node == .globalSpain || node == .globalUK || node == .globalPakistan) && !autoDownloadURLs.isEmpty)
                ? autoDownloadURLs : node.downloadURLs
            let requests = urls.map { baseURL -> URLRequest in
                let sep = baseURL.contains("?") ? "&" : "?"
                // 包大小动态调节 1MB~25MB：先从 1MB 开始，随速度变大
                let startURL = baseURL.replacingOccurrences(of: "size=8000000", with: "size=1000000")
                    .replacingOccurrences(of: "bytes=8000000", with: "bytes=1000000")
                var req = URLRequest(url: URL(string: "\(startURL)\(sep)r=\(UUID().uuidString)")!)
                if !baseURL.contains("size=8000000") && !baseURL.contains("bytes=8000000") {
                    req.setValue("bytes=0-999999", forHTTPHeaderField: "Range")
                }
                return req
            }
            for i in 0..<sessionCount {
                let startIndex = i % requests.count
                let delegate = DownloadDelegate(counter: counter, requests: requests,
                                                startIndex: startIndex) { [weak self] in
                    guard let self else { return false }
                    return !self.stopped && self.runGeneration == gen
                }
                let s = URLSession(configuration: config, delegate: delegate, delegateQueue: nil)
                sessions.append(s); activeSessions.append(s)
                for _ in 0..<2 { s.dataTask(with: requests[startIndex]).resume() }
            }
        }

        let start = Date()
        var lastTime = start
        var lastBytes: Int64 = 0
        var smooth = 0.0
        var warmed = false
        var warmBytes: Int64 = 0
        var warmTime = start
        var samples: [Double] = []
        var smoothSamples: [Double] = []
        let warmup: TimeInterval = 2.5

        while Date().timeIntervalSince(start) < testDuration && !stopped && gen == runGeneration {
            try? await Task.sleep(nanoseconds: 100_000_000)
            let now = Date()
            let bytes = counter.total
            let dt = now.timeIntervalSince(lastTime)
            if dt > 0 {
                let inst = Double(bytes - lastBytes) * 8 / dt / 1_000_000
                smooth = smooth * 0.85 + inst * 0.15
                // 包大小随速度动态调节：慢时 1MB，快时最高 25MB
                counter.setPacketSize(Int(min(25.0, max(1.0, smooth / 40.0)) * 1_000_000))
                if !stopped && gen == runGeneration { liveSpeed = smooth }
                speedHistory.append(smooth)
                if warmed { samples.append(inst); smoothSamples.append(smooth) }
            }
            lastTime = now
            lastBytes = bytes

            let elapsed = now.timeIntervalSince(start)
            progress = min(1, elapsed / testDuration)
            if !warmed && elapsed >= warmup {
                warmed = true
                warmBytes = bytes
                warmTime = now
            }
        }

        let endBytes = counter.total
        let endTime = Date()
        counter.stop()
        sessions.forEach { $0.invalidateAndCancel() }
        activeSessions.removeAll { session in sessions.contains { $0 === session } }

        // 结果取最后显示值
        if smooth > 0 { return smooth }
        if smoothSamples.count >= 8 {
            let sorted = smoothSamples.sorted()
            let trim = sorted.count / 10
            let core = sorted.dropFirst(trim).dropLast(trim)
            return core.reduce(0, +) / Double(core.count)
        }
        if smooth > 0 { return smooth }
        if warmed, endTime.timeIntervalSince(warmTime) > 0.5 {
            return Double(endBytes - warmBytes) * 8 / endTime.timeIntervalSince(warmTime) / 1_000_000
        }
        return Double(endBytes) * 8 / max(0.1, endTime.timeIntervalSince(start)) / 1_000_000
    }

    // 历史记录
    func deleteResult(_ r: TestResult) {
        history.removeAll { $0.id == r.id }
        saveHistory()
    }

    func clearHistory() {
        history.removeAll()
        saveHistory()
    }

    private func saveHistory() {
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }

    private func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: historyKey),
              let items = try? JSONDecoder().decode([TestResult].self, from: data) else { return }
        history = items
    }
}

// MARK: - 网络信息（连接方式 / IP）

enum ConnectionType {
    case checking, none, wifi, cellular, wired, other

    var key: K {
        switch self {
        case .checking: return .connChecking
        case .none: return .connNone
        case .wifi: return .connWifi
        case .cellular: return .connCellular
        case .wired: return .connWired
        case .other: return .connOther
        }
    }
}

final class NetworkInfo: ObservableObject {
    @Published var connection: ConnectionType = .checking
    @Published var localIP = "—"
    @Published var subnetMask = "—"
    @Published var publicIP = "—"
    @Published var ipv6 = "—"
    @Published var region = "—"
    @Published var node = "—"
    @Published var cellularTech = "—"
    @Published var location = "—"
    @Published var countryCode = ""
    @Published var isp = "—"
    @Published var locationEn = "—"
    @Published var ispEn = "—"
    @Published var coordinates = "—"
    @Published var altitude = "—"
    @Published var wifiName = "—"
    @Published var place = "—"
    @Published var placeEn = "—"
    @Published var weather = "—"
    @Published var isRefreshing = false

    private let monitor = NWPathMonitor()
    private let locationManager = CLLocationManager()
    private var locationDelegate: LocationDelegate?

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                guard let self else { return }
                if path.status != .satisfied {
                    self.connection = .none
                    // 没网时不显示上次缓存的公网信息
                    self.publicIP = "—"
                    self.ipv6 = "—"
                    self.region = "—"
                    self.node = "—"
                    self.location = "—"
                    self.locationEn = "—"
                    self.isp = "—"
                    self.ispEn = "—"
                    self.countryCode = ""
                } else if path.usesInterfaceType(.wifi) {
                    self.connection = .wifi
                } else if path.usesInterfaceType(.cellular) {
                    self.connection = .cellular
                } else if path.usesInterfaceType(.wiredEthernet) {
                    self.connection = .wired
                } else {
                    self.connection = .other
                }
                self.localIP = Self.wifiIPAddress() ?? "—"
                self.subnetMask = Self.wifiSubnetMask() ?? "—"
                self.cellularTech = Self.currentCellularTech()
            }
        }
        monitor.start(queue: DispatchQueue(label: "net.monitor"))
        let delegate = LocationDelegate { [weak self] loc in
            DispatchQueue.main.async {
                self?.coordinates = String(format: "%.6f, %.6f", loc.coordinate.latitude, loc.coordinate.longitude)
                self?.altitude = String(format: "%.1f m", loc.altitude)
                self?.fetchPlaceAndWeather(loc)
            }
        }
        locationDelegate = delegate
        locationManager.delegate = delegate
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
        fetchWiFiName()
    }

    func fetchWiFiName() {}

    func fetchPlaceAndWeather(_ loc: CLLocation) {
        CLGeocoder().reverseGeocodeLocation(loc, preferredLocale: Locale(identifier: "zh_CN")) { [weak self] placemarks, _ in
            guard let pm = placemarks?.first else { return }
            let parts = [pm.administrativeArea, pm.locality, pm.subLocality, pm.thoroughfare]
                .compactMap { $0 }.filter { !$0.isEmpty }
            DispatchQueue.main.async {
                if !parts.isEmpty { self?.place = parts.joined(separator: " · ") }
            }
        }
        CLGeocoder().reverseGeocodeLocation(loc, preferredLocale: Locale(identifier: "en_US")) { [weak self] placemarks, _ in
            guard let pm = placemarks?.first else { return }
            let parts = [pm.administrativeArea, pm.locality, pm.subLocality, pm.thoroughfare]
                .compactMap { $0 }.filter { !$0.isEmpty }
            DispatchQueue.main.async {
                if !parts.isEmpty { self?.placeEn = parts.joined(separator: " · ") }
            }
        }
        let lat = loc.coordinate.latitude
        let lon = loc.coordinate.longitude
        Task {
            let url = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,weather_code"
            guard let data = await Self.fetchData(url, timeout: 5),
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let current = obj["current"] as? [String: Any],
                  let temp = current["temperature_2m"] as? Double else { return }
            let code = current["weather_code"] as? Int ?? -1
            let desc: String
            switch code {
            case 0: desc = "晴"
            case 1, 2: desc = "多云"
            case 3: desc = "阴"
            case 45, 48: desc = "雾"
            case 51, 53, 55, 56, 57: desc = "毛毛雨"
            case 61, 63, 65, 66, 67, 80, 81, 82: desc = "雨"
            case 71, 73, 75, 77, 85, 86: desc = "雪"
            case 95, 96, 99: desc = "雷雨"
            default: desc = "—"
            }
            await MainActor.run {
                self.weather = String(format: "%@ %.1f°C", desc, temp)
            }
        }
    }

    func refresh() {
        isRefreshing = true
        locationManager.requestLocation()
        fetchWiFiName()
        localIP = Self.wifiIPAddress() ?? "—"
        subnetMask = Self.wifiSubnetMask() ?? "—"
        cellularTech = Self.currentCellularTech()
        fetchPublicInfo()
    }

    // 蜂窝制式（5G / LTE / 3G / 2G）；iOS 不开放蜂窝信号强度，只能显示制式
    static func currentCellularTech() -> String {
        let info = CTTelephonyNetworkInfo()
        guard let techs = info.serviceCurrentRadioAccessTechnology,
              let tech = techs.values.first else { return "—" }
        switch tech {
        case CTRadioAccessTechnologyNR, CTRadioAccessTechnologyNRNSA:
            return "5G"
        case CTRadioAccessTechnologyLTE:
            return "LTE (4G)"
        case CTRadioAccessTechnologyWCDMA, CTRadioAccessTechnologyHSDPA,
             CTRadioAccessTechnologyHSUPA, CTRadioAccessTechnologyCDMAEVDORev0,
             CTRadioAccessTechnologyCDMAEVDORevA, CTRadioAccessTechnologyCDMAEVDORevB,
             CTRadioAccessTechnologyeHRPD:
            return "3G"
        case CTRadioAccessTechnologyGPRS, CTRadioAccessTechnologyEdge,
             CTRadioAccessTechnologyCDMA1x:
            return "2G"
        default:
            return "—"
        }
    }

    // 带超时的请求，避免某个接口卡住导致刷新按钮一直灰着
    static func fetchData(_ urlString: String, timeout: TimeInterval = 5) async -> Data? {
        guard let url = URL(string: urlString) else { return nil }
        var req = URLRequest(url: url)
        req.timeoutInterval = timeout
        req.cachePolicy = .reloadIgnoringLocalCacheData
        return try? await URLSession.shared.data(for: req).0
    }

    // 公网 IP：多路并行，谁先回来先显示，不等最慢的
    func fetchPublicInfo() {
        if connection == .none {
            publicIP = "—"; ipv6 = "—"; region = "—"; node = "—"
            location = "—"; locationEn = "—"; isp = "—"; ispEn = "—"; countryCode = ""
            isRefreshing = false
            return
        }
        // 先显示上次缓存，进软件立刻有数
        let d = UserDefaults.standard
        if publicIP == "—", let v = d.string(forKey: "cache.ip") { publicIP = v }
        if location == "—", let v = d.string(forKey: "cache.loc") { location = v }
        if isp == "—", let v = d.string(forKey: "cache.isp") { isp = v }
        if region == "—", let v = d.string(forKey: "cache.region") { region = v }
        if node == "—", let v = d.string(forKey: "cache.node") { node = v }
        if ipv6 == "—", let v = d.string(forKey: "cache.ipv6") { ipv6 = v }
        Task {
            if let data = await Self.fetchData("https://www.cloudflare.com/cdn-cgi/trace?t=\(Int(Date().timeIntervalSince1970))", timeout: 4),
               let text = String(data: data, encoding: .utf8) {
                var dict: [String: String] = [:]
                for line in text.split(separator: "\n") {
                    let kv = line.split(separator: "=", maxSplits: 1)
                    if kv.count == 2 { dict[String(kv[0])] = String(kv[1]) }
                }
                await MainActor.run {
                    if let ip = dict["ip"] { self.publicIP = ip; d.set(ip, forKey: "cache.ip") }
                    if let loc = dict["loc"] { self.region = loc; self.countryCode = loc; d.set(loc, forKey: "cache.region") }
                    if let colo = dict["colo"] { self.node = colo; d.set(colo, forKey: "cache.node") }
                    self.isRefreshing = false
                }
                if let ip = dict["ip"] { await self.fetchChinaLocation(ip) }
            }
        }
        Task {
            if let data = await Self.fetchData("https://ipinfo.io/json?t=\(Int(Date().timeIntervalSince1970))", timeout: 4),
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               obj["ip"] != nil {
                let ccName = (obj["country"] as? String).flatMap {
                    Locale(identifier: "zh_CN").localizedString(forRegionCode: $0)
                }
                let parts = [ccName, obj["region"] as? String, obj["city"] as? String]
                    .compactMap { $0 }.filter { !$0.isEmpty }
                var ispName: String? = nil
                if let org = obj["org"] as? String {
                    ispName = org.split(separator: " ", maxSplits: 1).last.map(String.init)
                }
                await MainActor.run {
                    if let ip = obj["ip"] as? String, ip.contains(".") {
                        self.publicIP = ip; d.set(ip, forKey: "cache.ip")
                    }
                    if self.countryCode.isEmpty, let cc = obj["country"] as? String {
                        self.countryCode = cc; self.region = cc
                    }
                    if !parts.isEmpty {
                        self.location = parts.joined(separator: " · ")
                        d.set(self.location, forKey: "cache.loc")
                    }
                    if let ispName { self.isp = ispName; d.set(ispName, forKey: "cache.isp") }
                    self.isRefreshing = false
                }
                if let ip = obj["ip"] as? String, ip.contains(".") {
                    await self.fetchChinaLocation(ip)
                }
            }
        }
        Task {
            if let data = await Self.fetchData("https://ipinfo.io/json", timeout: 4),
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               obj["ip"] != nil {
                let ccName = (obj["country"] as? String).flatMap {
                    Locale(identifier: "en_US").localizedString(forRegionCode: $0)
                }
                let parts = [ccName, obj["region"] as? String, obj["city"] as? String]
                    .compactMap { $0 }.filter { !$0.isEmpty }
                var ispName: String? = nil
                if let org = obj["org"] as? String {
                    ispName = org.split(separator: " ", maxSplits: 1).last.map(String.init)
                }
                await MainActor.run {
                    if !parts.isEmpty { self.locationEn = parts.joined(separator: " · ") }
                    if let ispName { self.ispEn = ispName }
                }
            }
        }
        Task {
            if let data = await Self.fetchData("https://api.ipify.org?format=json&t=\(Int(Date().timeIntervalSince1970))", timeout: 4),
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: String],
               let ip = obj["ip"] {
                await MainActor.run {
                    self.publicIP = ip; d.set(ip, forKey: "cache.ip")
                    self.isRefreshing = false
                }
            }
        }
        Task {
            if let data = await Self.fetchData("https://api6.ipify.org?format=json", timeout: 4),
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: String],
               let ip = obj["ip"], ip.contains(":") {
                await MainActor.run { self.ipv6 = ip; d.set(ip, forKey: "cache.ipv6") }
            }
        }
        Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            await MainActor.run { self.isRefreshing = false }
        }
    }

    // 主界面归属地用中国 ip2region 库（只覆盖中国 IP）
    func fetchChinaLocation(_ ip: String) async {
        if let off = await IPRegionOffline.lookup(ip), off.0 == "中国" {
            let parts = [off.0, off.1, off.2].filter { !$0.isEmpty && $0 != "0" }
            await MainActor.run {
                if !parts.isEmpty {
                    self.location = parts.joined(separator: " · ")
                    UserDefaults.standard.set(self.location, forKey: "cache.loc")
                }
                if !off.3.isEmpty && off.3 != "0" {
                    self.isp = off.3
                    UserDefaults.standard.set(off.3, forKey: "cache.isp")
                }
            }
            return
        }
        guard let data = await Self.fetchData("https://ip.eycit.com/api?ip=\(ip)", timeout: 4),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let dd = obj["data"] as? [String: Any],
              let country = dd["country"] as? String, country == "中国" else { return }
        let parts = [dd["country"], dd["province"], dd["city"]]
            .compactMap { $0 as? String }
            .filter { !$0.isEmpty && $0 != "0" }
        let ispName = dd["isp"] as? String
        await MainActor.run {
            if !parts.isEmpty {
                self.location = parts.joined(separator: " · ")
                UserDefaults.standard.set(self.location, forKey: "cache.loc")
            }
            if let ispName, !ispName.isEmpty, ispName != "0" {
                self.isp = ispName
                UserDefaults.standard.set(ispName, forKey: "cache.isp")
            }
        }
    }

    // 局域网 IP（en0 = Wi-Fi）
    static func wifiIPAddress() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }

        for ptr in sequence(first: first, next: { $0.pointee.ifa_next }) {
            guard let addr = ptr.pointee.ifa_addr,
                  addr.pointee.sa_family == UInt8(AF_INET),
                  String(cString: ptr.pointee.ifa_name) == "en0" else { continue }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            getnameinfo(addr, socklen_t(addr.pointee.sa_len), &host, socklen_t(host.count),
                        nil, 0, NI_NUMERICHOST)
            return String(cString: host)
        }
        return nil
    }

    // 子网掩码（en0 = Wi-Fi）
    static func wifiSubnetMask() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }

        for ptr in sequence(first: first, next: { $0.pointee.ifa_next }) {
            guard let addr = ptr.pointee.ifa_addr,
                  addr.pointee.sa_family == UInt8(AF_INET),
                  String(cString: ptr.pointee.ifa_name) == "en0",
                  let mask = ptr.pointee.ifa_netmask else { continue }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            getnameinfo(mask, socklen_t(mask.pointee.sa_len), &host, socklen_t(host.count),
                        nil, 0, NI_NUMERICHOST)
            return String(cString: host)
        }
        return nil
    }
}

final class LocationDelegate: NSObject, CLLocationManagerDelegate {
    let onUpdate: (CLLocation) -> Void
    init(onUpdate: @escaping (CLLocation) -> Void) { self.onUpdate = onUpdate }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        onUpdate(loc)
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }
}

// MARK: - 仪表盘
// rebuild 2.0.1 morning

struct NeedleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

func pingFraction(ms: Double) -> Double {
    let ticks: [Double] = [0, 5, 10, 20, 50, 100, 200, 500, 1000, 1500, 2000]
    if ms <= 0 { return 0 }
    for i in 1..<ticks.count {
        if ms <= ticks[i] {
            let t = (ms - ticks[i - 1]) / (ticks[i] - ticks[i - 1])
            return (Double(i - 1) + t) / Double(ticks.count - 1)
        }
    }
    return 1
}

func gaugeFraction(mbps: Double, mbPerSec: Bool) -> Double {
    let ticks: [Double] = mbPerSec ? [0, 1, 2, 3, 5, 10, 25, 50, 80, 120, 500, 1250]
                                   : [0, 5, 20, 100, 200, 500, 1000, 2000, 5000, 10000]
    let v = mbPerSec ? mbps / 8 : mbps
    if v <= 0 { return 0 }
    for i in 1..<ticks.count {
        if v <= ticks[i] {
            let t = (v - ticks[i - 1]) / (ticks[i] - ticks[i - 1])
            return (Double(i - 1) + t) / Double(ticks.count - 1)
        }
    }
    return 1
}

struct GaugeView: View {
    let value: Double
    let unit: String
    let fraction: Double
    let title: String
    let color: Color

    var tickLabels: [Int] {
        if unit == "ms" { return [0, 5, 10, 20, 50, 100, 200, 500, 1000, 1500, 2000] }
        return unit == "MB/s" ? [0, 1, 2, 3, 5, 10, 25, 50, 80, 120, 500, 1250]
                              : [0, 5, 20, 100, 200, 500, 1000, 2000, 5000, 10000]
    }

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: 0.75)
                .stroke(Color(red: 0.82, green: 0.88, blue: 0.97),
                        style: StrokeStyle(lineWidth: 24, lineCap: .round))
                .rotationEffect(.degrees(135))

            Circle()
                .trim(from: 0, to: 0.75 * max(0.003, min(1, fraction)))
                .stroke(
                    LinearGradient(colors: [color.opacity(0.5), color],
                                   startPoint: .leading, endPoint: .trailing),
                    style: StrokeStyle(lineWidth: 24, lineCap: .round)
                )
                .rotationEffect(.degrees(135))
                .animation(.easeOut(duration: 0.3), value: fraction)

            // 起点蓝点（白边）
            Circle()
                .fill(color)
                .frame(width: 26, height: 26)
                .overlay(Circle().stroke(Color.white, lineWidth: 5))
                .offset(x: 124 * sin((-135 + 270 * max(0, min(1, fraction))) * Double.pi / 180), y: -124 * cos((-135 + 270 * max(0, min(1, fraction))) * Double.pi / 180))
                .animation(.easeOut(duration: 0.3), value: fraction)

            // 刻度数字
            ForEach(tickLabels.indices, id: \.self) { idx in
                let tick = tickLabels[idx]
                let frac = Double(idx) / Double(tickLabels.count - 1)
                let angle = (-135 + 270 * frac) * Double.pi / 180
                Text(String(tick))
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(Color.secondary)
                    .offset(x: 92 * sin(angle), y: -92 * cos(angle))
            }

            // 指针
            NeedleShape()
                .fill(Color(red: 0.13, green: 0.15, blue: 0.22))
                .frame(width: 26, height: 190)
                .rotationEffect(.degrees(-135 + 270 * max(0, min(1, fraction))))
                .animation(.easeOut(duration: 0.3), value: fraction)
            Circle()
                .fill(Color(red: 0.13, green: 0.15, blue: 0.22))
                .frame(width: 30, height: 30)

            VStack(spacing: 2) {
                Text(formatSpeed(value))
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .monospacedDigit()
                Text(unit)
                    .font(.headline)
                    .foregroundColor(Color.secondary)
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.black)
                    .padding(.top, 4)
            }
            .offset(y: 88)
        }
        .frame(width: 250, height: 250)
    }
}

// 速度数字格式：大数值少小数，小数值（MB/s）多留一位
func formatSpeed(_ v: Double) -> String {
    if v >= 100 { return String(format: "%.0f", v) }
    if v >= 10 { return String(format: "%.1f", v) }
    return String(format: "%.2f", v)
}

// MARK: - 趋势图（自绘，兼容 iOS 15）

struct TrendChart: View {
    let download: [Double]
    let upload: [Double]
    let downloadLabel: String
    let uploadLabel: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let maxV = max(1, (download + upload).max() ?? 1) * 1.1
                ZStack {
                    ForEach(0..<4) { i in
                        Path { p in
                            let y = geo.size.height * CGFloat(i) / 3
                            p.move(to: CGPoint(x: 0, y: y))
                            p.addLine(to: CGPoint(x: geo.size.width, y: y))
                        }
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1.6)
                    }
                    line(download, size: geo.size, maxV: maxV, color: .blue)
                    line(upload, size: geo.size, maxV: maxV, color: Color(red: 0.0, green: 0.52, blue: 0.14))
                }
            }
            HStack(spacing: 16) {
                legend(downloadLabel, .blue)
                legend(uploadLabel, Color(red: 0.0, green: 0.52, blue: 0.14))
            }
            .font(.caption)
            .foregroundColor(Color.secondary)
        }
    }

    private func legend(_ text: String, _ color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text)
        }
    }

    private func line(_ values: [Double], size: CGSize, maxV: Double, color: Color) -> some View {
        Path { p in
            for (i, v) in values.enumerated() {
                let x = size.width * CGFloat(i) / CGFloat(max(1, values.count - 1))
                let y = size.height * (1 - CGFloat(v / maxV))
                if i == 0 {
                    p.move(to: CGPoint(x: x, y: y))
                } else {
                    p.addLine(to: CGPoint(x: x, y: y))
                }
            }
        }
        .stroke(color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
    }
}

// MARK: - 主界面


// MARK: - IP 归属地查询

struct FrostedSheetBackground: ViewModifier {
    var frosted: Bool = true
    func body(content: Content) -> some View {
        if frosted {
            // 查询页自带冰川蓝渐变底，磨砂卡片才透得出蓝色；
            // 只靠 ultraThinMaterial 时，底下主页是珍珠白，磨砂看起来就是纯白
            let glacier = LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0),
                                                  Color(red: 0.0, green: 0.28, blue: 0.85),
                                                  Color(red: 0.45, green: 0.70, blue: 1.0)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing)
            if #available(iOS 16.4, *) {
                content.presentationBackground(glacier)
            } else {
                content.background(Rectangle().fill(glacier).ignoresSafeArea())
            }
        } else {
            content.background(Color.white.ignoresSafeArea())
        }
    }
}

struct IPQueryView: View {
    @ObservedObject var lang: LanguageManager
    @Environment(\.dismiss) private var dismiss
    @State private var input: String
    @State private var querying = false
    @State private var failed = false
    @State private var result: [(String, String)] = []
    @State private var phoneInput = ""
    @State private var phoneQuerying = false
    @State private var phoneFailed = false
    @State private var phoneResult: [(String, String)] = []

    init(lang: LanguageManager, initialIP: String) {
        self.lang = lang
        _input = State(initialValue: initialIP)
    }

    private func t(_ k: K) -> String { lang.t(k) }

    var body: some View {
        NavigationView {
        ZStack {
            LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0), Color(red: 0.0, green: 0.28, blue: 0.85), Color(red: 0.45, green: 0.70, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(t(.ipSectionTitle)).font(.subheadline.bold()).foregroundColor(.black)
                    HStack {
                        TextField(t(.ipInputHint), text: $input)
                            .keyboardType(.numbersAndPunctuation)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .font(.system(.body, design: .monospaced))
                        Button { Task { await lookup() } } label: { Text(querying ? t(.querying) : t(.query)).foregroundColor(.black).font(.body.bold()) }
                        .disabled(querying || input.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding()
                    .liquidGlassWhite(corner: 16)
                    if failed {
                        Text(t(.queryFailed)).foregroundColor(.red)
                    }
                    if !result.isEmpty {
                        VStack(spacing: 12) {
                            ForEach(result.indices, id: \.self) { i in
                                HStack {
                                    Text(result[i].0).foregroundColor(Color.secondary)
                                    Spacer()
                                    Text(result[i].1)
                                        .multilineTextAlignment(.trailing)
                                        .textSelection(.enabled)
                                }
                            }
                        }
                        .padding()
                        .liquidGlassWhite(corner: 16)
                    }
                    Text(t(.phoneQueryTitle)).font(.subheadline.bold()).foregroundColor(.black)
                    HStack {
                        TextField(t(.phoneInputHint), text: $phoneInput)
                            .keyboardType(.phonePad)
                            .autocorrectionDisabled()
                            .font(.system(.body, design: .monospaced))
                        Button { Task { await lookupPhone() } } label: { Text(phoneQuerying ? t(.querying) : t(.query)).foregroundColor(.black).font(.body.bold()) }
                        .disabled(phoneQuerying || phoneInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding()
                    .liquidGlassWhite(corner: 16)
                    if phoneFailed {
                        Text(t(.phoneFailed)).foregroundColor(.red)
                    }
                    if !phoneResult.isEmpty {
                        VStack(spacing: 12) {
                            ForEach(phoneResult.indices, id: \.self) { i in
                                HStack {
                                    Text(phoneResult[i].0).foregroundColor(Color.secondary)
                                    Spacer()
                                    Text(phoneResult[i].1)
                                        .multilineTextAlignment(.trailing)
                                        .textSelection(.enabled)
                                }
                            }
                        }
                        .padding()
                        .liquidGlassWhite(corner: 16)
                    }
                }
                .padding()
            }
            .onAppear {
                Task { await Self.loadPhoneData() }
                Task { await IPRegionOffline.load() }
                if !input.isEmpty && result.isEmpty {
                    Task { await lookup() }
                }
            }
        }
        .navigationTitle(t(.ipQueryTitle))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(t(.done)) { dismiss() } } }
        }
        }
        .modifier(FrostedSheetBackground())
    }

    private func lookup() async {
        let ip = input.trimmingCharacters(in: .whitespaces)
        guard !ip.isEmpty,
              let encoded = ip.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://ipinfo.io/\(encoded)/json") else { return }
        querying = true
        failed = false
        defer { querying = false }
        // ip2region 离线库优先，断网也能查；国内结果直接用，国外走在线补 ASN
        if lang.lang == .zh, let off = await IPRegionOffline.lookup(ip), off.0 == "中国" {
            var rows: [(String, String)] = [("IP", ip)]
            let parts = [off.0, off.1, off.2].filter { !$0.isEmpty && $0 != "0" }
            rows.append((t(.ipLocation), parts.joined(separator: " · ")))
            if !off.3.isEmpty && off.3 != "0" {
                rows.append((t(.isp), off.3))
            }
            result = rows
            return
        }
        // 中国 ip2region 库优先，国内 IP 更准
        if lang.lang == .zh, let cnURL = URL(string: "https://ip.eycit.com/api?ip=\(encoded)"),
           let (cnData, _) = try? await URLSession.shared.data(from: cnURL),
           let cnObj = try? JSONSerialization.jsonObject(with: cnData) as? [String: Any],
           let d = cnObj["data"] as? [String: Any],
           let country = d["country"] as? String, !country.isEmpty {
            var rows: [(String, String)] = [("IP", ip)]
            let parts = [d["country"], d["province"], d["city"]]
                .compactMap { $0 as? String }
                .filter { !$0.isEmpty && $0 != "0" }
            rows.append((t(.ipLocation), parts.joined(separator: " · ")))
            if let isp = d["isp"] as? String, !isp.isEmpty, isp != "0" {
                rows.append((t(.isp), isp))
            } else if let (wData, _) = try? await URLSession.shared.data(from: url),
                      let wObj = try? JSONSerialization.jsonObject(with: wData) as? [String: Any],
                      let org = wObj["org"] as? String {
                let seg = org.split(separator: " ", maxSplits: 1)
                if seg.count == 2 {
                    rows.append((t(.isp), String(seg[1])))
                    rows.append((t(.asn), String(seg[0])))
                } else {
                    rows.append((t(.isp), org))
                }
            }
            result = rows
            return
        }
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              obj["ip"] != nil else {
            // 在线查不到时用离线库兜底
            if let off = await IPRegionOffline.lookup(ip) {
                var rows: [(String, String)] = [("IP", ip)]
                let parts = [off.0, off.1, off.2].filter { !$0.isEmpty && $0 != "0" }
                rows.append((t(.ipLocation), parts.joined(separator: " · ")))
                if !off.3.isEmpty && off.3 != "0" {
                    rows.append((t(.isp), off.3))
                }
                result = rows
                return
            }
            failed = true
            result = []
            return
        }
        var rows: [(String, String)] = []
        if let v = obj["ip"] as? String { rows.append(("IP", v)) }
        let ccName = (obj["country"] as? String).flatMap {
            Locale(identifier: lang.lang == .zh ? "zh_CN" : "en_US").localizedString(forRegionCode: $0)
        }
        let parts = [ccName, obj["region"] as? String, obj["city"] as? String]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        if !parts.isEmpty { rows.append((t(.ipLocation), parts.joined(separator: " · "))) }
        if let org = obj["org"] as? String {
            let seg = org.split(separator: " ", maxSplits: 1)
            if seg.count == 2 {
                rows.append((t(.isp), String(seg[1])))
                rows.append((t(.asn), String(seg[0])))
            } else {
                rows.append((t(.isp), org))
            }
        }
        result = rows
    }

    // 手机归属地查询
    private func lookupPhone() async {
        let number = phoneInput.trimmingCharacters(in: .whitespaces)
        // 去掉空格、连字符等分隔符；+86 / 0086 的国内号码走国内查询，能显示省市和运营商
        let cleaned = number.filter { $0.isNumber || $0 == "+" }
        var domesticNumber: String? = nil
        if cleaned.hasPrefix("+86") {
            domesticNumber = String(cleaned.dropFirst(3))
        } else if cleaned.hasPrefix("0086") {
            domesticNumber = String(cleaned.dropFirst(4))
        } else if !cleaned.hasPrefix("+") && !cleaned.hasPrefix("00") {
            domesticNumber = cleaned
        }
        // 国际号码：带 + 区号时识别国家
        if domesticNumber == nil && (cleaned.hasPrefix("+") || cleaned.hasPrefix("00")) {
            let digits = number.filter { $0.isNumber }
            let body = number.hasPrefix("00") ? String(digits.dropFirst(2)) : digits
            let codes: [(String, String, String)] = [
                ("852", "中国香港", "Hong Kong"), ("853", "中国澳门", "Macau"),
                ("886", "中国台湾", "Taiwan"), ("86", "中国", "China"),
                ("1", "美国 / 加拿大", "USA / Canada"), ("44", "英国", "United Kingdom"),
                ("81", "日本", "Japan"), ("82", "韩国", "South Korea"),
                ("65", "新加坡", "Singapore"), ("60", "马来西亚", "Malaysia"),
                ("66", "泰国", "Thailand"), ("84", "越南", "Vietnam"),
                ("63", "菲律宾", "Philippines"), ("62", "印度尼西亚", "Indonesia"),
                ("91", "印度", "India"), ("61", "澳大利亚", "Australia"),
                ("64", "新西兰", "New Zealand"), ("49", "德国", "Germany"),
                ("33", "法国", "France"), ("39", "意大利", "Italy"),
                ("34", "西班牙", "Spain"), ("31", "荷兰", "Netherlands"),
                ("41", "瑞士", "Switzerland"), ("46", "瑞典", "Sweden"),
                ("7", "俄罗斯", "Russia"), ("971", "阿联酋", "UAE"),
                ("966", "沙特阿拉伯", "Saudi Arabia"), ("90", "土耳其", "Turkey"),
                ("55", "巴西", "Brazil"), ("52", "墨西哥", "Mexico"),
            ]
            // 美国号码库：查城市和运营商
            if body.hasPrefix("1"), body.count == 11,
               let usURL = URL(string: "https://usacallerlookup.com/wp-json/ucl/v1/number/\(String(body.dropFirst()))"),
               let (usData, _) = try? await URLSession.shared.data(from: usURL),
               let usObj = try? JSONSerialization.jsonObject(with: usData) as? [String: Any],
               let loc = usObj["location"] as? [String: Any] {
                var rows: [(String, String)] = [(t(.phoneNumber), number)]
                let parts = [loc["city"], loc["state"]]
                    .compactMap { $0 as? String }.filter { !$0.isEmpty }
                if !parts.isEmpty { rows.append((t(.phoneLocation), "美国 · " + parts.joined(separator: " · "))) }
                if let carrier = loc["carrier"] as? String, !carrier.isEmpty {
                    rows.append((t(.isp), carrier))
                }
                if rows.count > 1 {
                    phoneFailed = false
                    phoneResult = rows
                    return
                }
            }
            if let hit = codes.sorted(by: { $0.0.count > $1.0.count })
                .first(where: { body.hasPrefix($0.0) }) {
                phoneFailed = false
                phoneResult = [(t(.phoneNumber), number),
                               (t(.phoneLocation), lang.lang == .zh ? hit.1 : hit.2)]
                return
            }
            phoneFailed = true
            phoneResult = []
            return
        }
        guard let domesticNumber, domesticNumber.count >= 7,
              domesticNumber.allSatisfy({ $0.isNumber }),
              let url = URL(string: "https://cx.shouji.360.cn/phonearea.php?number=\(domesticNumber)") else {
            phoneFailed = true
            phoneResult = []
            return
        }
        phoneQuerying = true
        phoneFailed = false
        defer { phoneQuerying = false }
        var rows: [(String, String)] = [(t(.phoneNumber), number)]
        if let (data, _) = try? await URLSession.shared.data(from: url),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           (obj["code"] as? Int) == 0,
           let d = obj["data"] as? [String: Any] {
            let parts = [d["province"], d["city"]]
                .compactMap { $0 as? String }
                .filter { !$0.isEmpty }
            if !parts.isEmpty { rows.append((t(.phoneLocation), parts.joined(separator: " · "))) }
            if let sp = d["sp"] as? String, !sp.isEmpty {
                rows.append((t(.isp), sp))
            }
        }
        // 国外网络下国内接口可能查不到，改用离线号段库（全球 CDN，国外也能下）
        if rows.count == 1, let hit = await Self.offlinePhoneLookup(domesticNumber) {
            rows.append((t(.phoneLocation), hit.0))
            if !hit.1.isEmpty { rows.append((t(.isp), hit.1)) }
        }
        if rows.count == 1 {
            phoneFailed = true
            phoneResult = []
            return
        }
        if lang.lang != .zh {
            rows = rows.map { row in
                var v = row.1
                for (zh, en) in [("广东", "Guangdong"), ("云浮", "Yunfu"), ("移动", "China Mobile"),
                                 ("联通", "China Unicom"), ("电信", "China Telecom"), ("广电", "China Broadnet")] {
                    v = v.replacingOccurrences(of: zh, with: en)
                }
                return (row.0, v)
            }
        }
        phoneResult = rows
    }

    // 离线号段库：phone.dat（省|市|邮编|区号 + 号段索引），下载一次存到本地，断网也能查
    private static var phoneDataCache: Data?

    private static func loadPhoneData() async {
        if phoneDataCache != nil { return }
        let file = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("phone.dat")
        if let data = try? Data(contentsOf: file), data.count > 100000 {
            phoneDataCache = data
            return
        }
        guard let url = URL(string: "https://cdn.jsdelivr.net/gh/xluohome/phonedata@master/phone.dat"),
              let (data, _) = try? await URLSession.shared.data(from: url),
              data.count > 100000 else { return }
        phoneDataCache = data
        try? data.write(to: file)
    }

    private static func offlinePhoneLookup(_ number: String) async -> (String, String)? {
        guard number.count >= 7, let prefix = Int(number.prefix(7)) else { return nil }
        await loadPhoneData()
        guard let data = phoneDataCache, data.count > 8 else { return nil }
        func u32(_ offset: Int) -> Int {
            Int(data[offset]) | Int(data[offset + 1]) << 8
                | Int(data[offset + 2]) << 16 | Int(data[offset + 3]) << 24
        }
        let indexOffset = u32(4)
        let count = (data.count - indexOffset) / 9
        var lo = 0
        var hi = count - 1
        while lo <= hi {
            let mid = (lo + hi) / 2
            let base = indexOffset + mid * 9
            let p = u32(base)
            if p == prefix {
                let recordOffset = u32(base + 4)
                let type = data[base + 8]
                var end = recordOffset
                while end < data.count && data[end] != 0 { end += 1 }
                let text = String(decoding: data[recordOffset..<end], as: UTF8.self)
                let fields = text.split(separator: "|").map(String.init)
                let place = fields.prefix(2).filter { !$0.isEmpty }.joined(separator: " · ")
                let carrier: String
                switch type {
                case 1, 6: carrier = "移动"
                case 2, 5: carrier = "联通"
                case 3, 4: carrier = "电信"
                case 7: carrier = "广电"
                default: carrier = ""
                }
                return (place, carrier)
            }
            if p < prefix { lo = mid + 1 } else { hi = mid - 1 }
        }
        return nil
    }
}



// ip2region 离线库（IPv4 xdb，约 11 MB）：打开查询页自动下载存本地，断网也能查归属地
enum IPRegionOffline {
    private static var cache: Data?

    static func load() async {
        if cache != nil { return }
        let file = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ip2region_v4.xdb")
        if let data = try? Data(contentsOf: file), data.count > 1000000 {
            cache = data
            return
        }
        guard let url = URL(string: "https://cdn.jsdelivr.net/gh/lionsoul2014/ip2region@master/data/ip2region_v4.xdb"),
              let (data, _) = try? await URLSession.shared.data(from: url),
              data.count > 1000000 else { return }
        cache = data
        try? data.write(to: file)
    }

    // 返回 (国家, 省, 市, 运营商)，查不到返回 nil
    static func lookup(_ ip: String) async -> (String, String, String, String)? {
        let parts = ip.split(separator: ".").compactMap { UInt32($0) }
        guard parts.count == 4, parts.allSatisfy({ $0 <= 255 }) else { return nil }
        await load()
        guard let data = cache, data.count > 256 + 256 * 256 * 8 else { return nil }
        func u32(_ offset: Int) -> UInt32 {
            UInt32(data[offset]) | UInt32(data[offset + 1]) << 8
                | UInt32(data[offset + 2]) << 16 | UInt32(data[offset + 3]) << 24
        }
        let n = (parts[0] << 24) | (parts[1] << 16) | (parts[2] << 8) | parts[3]
        let idx = 256 + (Int(parts[0]) * 256 + Int(parts[1])) * 8
        let sPtr = Int(u32(idx))
        let ePtr = Int(u32(idx + 4))
        guard ePtr >= sPtr, ePtr + 14 <= data.count else { return nil }
        var lo = 0
        var hi = (ePtr - sPtr) / 14
        while lo <= hi {
            let mid = (lo + hi) / 2
            let off = sPtr + mid * 14
            let sip = u32(off)
            let eip = u32(off + 4)
            if n < sip {
                hi = mid - 1
            } else if n > eip {
                lo = mid + 1
            } else {
                let dlen = Int(data[off + 8]) | Int(data[off + 9]) << 8
                let dptr = Int(u32(off + 10))
                guard dptr + dlen <= data.count else { return nil }
                let text = String(decoding: data[dptr..<(dptr + dlen)], as: UTF8.self)
                let f = text.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
                guard f.count >= 4 else { return nil }
                return (f[0], f[1], f[2], f[3])
            }
        }
        return nil
    }
}

// 液体玻璃：iOS 26 用系统 glassEffect，低版本用毛玻璃代替
// 按下去轻微缩小 + 变亮的交互效果

extension View {
    @ViewBuilder
    func liquidGlassWhite(corner: CGFloat = 16) -> some View {
        if #available(iOS 99, *) {
            self.background(RoundedRectangle(cornerRadius: corner).fill(.ultraThinMaterial).overlay(RoundedRectangle(cornerRadius: corner).fill(Color.white.opacity(0.30))))
                .overlay(RoundedRectangle(cornerRadius: corner).stroke(Color.white.opacity(0.65), lineWidth: 1))
        } else {
            self.liquidGlassLite(corner: corner)
        }
    }

    // 轻量玻璃：嵌在大玻璃卡片里面的小卡片用，不再叠一层毛玻璃模糊和阴影，滑动更顺
    @ViewBuilder
    func liquidGlassLite(corner: CGFloat = 10) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: corner)
                    .fill(LinearGradient(colors: [Color.white.opacity(0.50), Color.white.opacity(0.28), Color(red: 0.55, green: 0.75, blue: 1.0).opacity(0.18)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .overlay(
                RoundedRectangle(cornerRadius: corner)
                    .stroke(LinearGradient(colors: [Color.white.opacity(0.95), Color.white.opacity(0.35), Color.white.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
            )
    }

    @ViewBuilder
    func liquidGlass(corner: CGFloat = 16) -> some View {
        if #available(iOS 99, *) {
        self
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: corner).fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: corner)
                        .fill(LinearGradient(colors: [Color.white.opacity(0.55), Color.white.opacity(0.30), Color(red: 0.55, green: 0.75, blue: 1.0).opacity(0.22)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: corner)
                    .stroke(LinearGradient(colors: [Color.white.opacity(0.9), Color.white.opacity(0.25), Color(red: 0.45, green: 0.70, blue: 1.0).opacity(0.45)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
        } else {
            self.liquidGlassLite(corner: corner)
        }
    }
}




enum GeoNamesOffline {
    static var cities: [(lat: Double, lon: Double, zh: String, en: String, cc: String)] = []
    static var loading = false
    static func load() {
        if !cities.isEmpty || loading { return }
        loading = true
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let file = docs.appendingPathComponent("cities5000.txt")
        if let data = try? Data(contentsOf: file), data.count > 1000000 { parse(data); loading = false; return }
        guard let url = URL(string: "https://download.geonames.org/export/dump/cities5000.zip") else { loading = false; return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data, let txt = unzip(data) else { loading = false; return }
            try? txt.write(to: file)
            parse(txt); loading = false
        }.resume()
    }
    static func unzip(_ zip: Data) -> Data? {
        // find local file header
        guard zip.count > 30 else { return nil }
        let nameLen = Int(zip[26]) | (Int(zip[27]) << 8)
        let extraLen = Int(zip[28]) | (Int(zip[29]) << 8)
        let method = Int(zip[8]) | (Int(zip[9]) << 8)
        let compSize = Int(zip[18]) | (Int(zip[19]) << 8) | (Int(zip[20]) << 16) | (Int(zip[21]) << 24)
        let uncompSize = Int(zip[22]) | (Int(zip[23]) << 8) | (Int(zip[24]) << 16) | (Int(zip[25]) << 24)
        let start = 30 + nameLen + extraLen
        guard start + compSize <= zip.count else { return nil }
        let comp = zip.subdata(in: start..<(start + compSize))
        if method == 0 { return comp }
        var out = Data(count: uncompSize)
        let result = out.withUnsafeMutableBytes { dst -> Int in
            comp.withUnsafeBytes { src -> Int in
                compression_decode_buffer(dst.baseAddress!.assumingMemoryBound(to: UInt8.self), uncompSize, src.baseAddress!.assumingMemoryBound(to: UInt8.self), compSize, nil, COMPRESSION_ZLIB)
            }
        }
        return result == uncompSize ? out : nil
    }
    static func parse(_ data: Data) {
        guard let text = String(data: data, encoding: .utf8) else { return }
        var arr: [(Double, Double, String, String, String)] = []
        for line in text.split(separator: "\n") {
            let f = line.split(separator: "\t", omittingEmptySubsequences: false)
            guard f.count > 8, let lat = Double(f[4]), let lon = Double(f[5]) else { continue }
            var zh = ""
            for alt in f[3].split(separator: ",") {
                if alt.unicodeScalars.contains(where: { $0.value >= 0x4E00 && $0.value <= 0x9FFF }) { zh = String(alt); break }
            }
            arr.append((lat, lon, zh, String(f[2]), String(f[8])))
        }
        cities = arr
    }
    static func nearest(lat: Double, lon: Double, zh: Bool) -> String? {
        if cities.isEmpty { load(); return nil }
        var best: (Double, String, String, String)? = nil
        for c in cities {
            let dlat = c.lat - lat
            var dlon = c.lon - lon
            if dlon > 180 { dlon -= 360 }
            if dlon < -180 { dlon += 360 }
            let d = dlat * dlat + dlon * dlon
            if best == nil || d < best!.0 { best = (d, c.zh, c.en, c.cc) }
        }
        guard let b = best else { return nil }
        let country = Locale(identifier: zh ? "zh_CN" : "en_US").localizedString(forRegionCode: b.3) ?? b.3
        let city = zh && !b.1.isEmpty ? b.1 : b.2
        return country + " " + city
    }
}

final class CompassManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var heading: Double = 0
    @Published var altitude: Double = 0
    @Published var accuracy: Double = 0
    @Published var latitude: Double = 0
    @Published var longitude: Double = 0
    @Published var pressure: Double = 0
    @Published var place: String = "—"
    @Published var tiltX: Double = 0
    @Published var tiltY: Double = 0
    @Published var tiltAngle: Double = 0
    @Published var tiltZ: Double = 0
    @Published var tubeLandscape: Bool = false
    private let altimeter = CMAltimeter()
    private let motion = CMMotionManager()
    private let manager = CLLocationManager()
    override init() { super.init(); manager.delegate = self; manager.headingFilter = 0.5 }
    func start() { GeoNamesOffline.load(); manager.requestWhenInUseAuthorization(); manager.startUpdatingHeading(); manager.startUpdatingLocation()
        if motion.isDeviceMotionAvailable { motion.deviceMotionUpdateInterval = 1.0 / 30.0; motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in if let g = data?.gravity { self?.tiltX = g.x; self?.tiltY = g.y; self?.tiltZ = g.z; self?.tiltAngle = acos(min(1, max(-1, -g.z))) * 180 / Double.pi; if abs(g.z) < 0.2 { self?.tubeLandscape = abs(g.x) > abs(g.y) } } } }
        if CMAltimeter.isRelativeAltitudeAvailable() { altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] data, _ in if let d = data { self?.pressure = d.pressure.doubleValue * 10 } } }
    }
    func stop() { manager.stopUpdatingHeading(); manager.stopUpdatingLocation(); altimeter.stopRelativeAltitudeUpdates(); motion.stopDeviceMotionUpdates() }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let loc = locations.last { altitude = loc.altitude; accuracy = loc.horizontalAccuracy; latitude = loc.coordinate.latitude; longitude = loc.coordinate.longitude
            if place == "—", let offline = GeoNamesOffline.nearest(lat: loc.coordinate.latitude, lon: loc.coordinate.longitude, zh: true) { place = offline }
            CLGeocoder().reverseGeocodeLocation(loc) { [weak self] marks, _ in if let m = marks?.first { self?.place = [m.country, m.administrativeArea, m.locality].compactMap { $0 }.joined(separator: " ") } }
        }
    }
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let target = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        var diff = target - heading
        if diff > 180 { diff -= 360 }
        if diff < -180 { diff += 360 }
        heading += diff * 0.35
        if heading < 0 { heading += 360 }
        if heading >= 360 { heading -= 360 }
    }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController { SFSafariViewController(url: url) }
    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}

struct UpdatePageView: View {
    let zh: Bool
    let version: String
    let notes: String
    let link: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing: 16) {
            Text((zh ? "发现新版本 " : "New version ") + version)
                .font(.title2.bold())
                .padding(.top, 24)
            Text((zh ? "当前版本 " : "Current version ") + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.5.3"))
                .foregroundColor(.gray)
            Divider()
            ScrollView {
                Text(notes)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Link(destination: URL(string: link)!) {
                Text(zh ? "更新" : "Update")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(Color.blue))
            }
            Button { dismiss() } label: {
                Text(zh ? "关闭" : "Close")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(Color(red: 0.92, green: 0.93, blue: 0.96)))
            }
        }
        .padding(24)
    }
}

struct CompassView: View {
    @ObservedObject var lang: LanguageManager
    @StateObject private var compass = CompassManager()
    @State private var copiedCoords = false
    @State private var copiedPlace = false
    @State private var targetHeading: Double? = nil
    @State private var tubeLevel = false
    private var tubeVertical: Bool { abs(compass.tiltY) >= abs(compass.tiltX) && abs(compass.tiltZ) < 0.08 }
    private var tubeAngle: Double { if abs(compass.tiltZ) < 0.08 { if abs(compass.tiltY) >= abs(compass.tiltX) { return (compass.tiltY < 0 ? atan2(compass.tiltX, -compass.tiltY) : atan2(-compass.tiltX, compass.tiltY)) * 180 / Double.pi }; var a = atan2(compass.tiltY, compass.tiltX) * 180 / Double.pi; if a > 90 { a -= 180 }; if a < -90 { a += 180 }; return a }; let axis = compass.tubeLandscape ? compass.tiltX : compass.tiltY; return compass.tiltZ > 0 ? atan2(axis, -compass.tiltZ) * 180 / Double.pi : asin(max(-1, min(1, axis))) * 180 / Double.pi }
    private var headingDeviation: Double {
        guard let t = targetHeading else { return 0 }
        var d = t - compass.heading
        while d > 180 { d -= 360 }
        while d < -180 { d += 360 }
        return d
    }
    var placeText: String = "—"
    private var sun: (rise: String, set: String, length: String, riseAz: Double, setAz: Double)? {
        let lat = compass.latitude, lon = compass.longitude
        if lat == 0 && lon == 0 { return nil }
        let cal = Calendar.current
        let now = Date()
        let doy = Double(cal.ordinality(of: .day, in: .year, for: now) ?? 1)
        let gamma = 2 * Double.pi / 365 * (doy - 1)
        let eqtime = 229.18 * (0.000075 + 0.001868 * cos(gamma) - 0.032077 * sin(gamma) - 0.014615 * cos(2 * gamma) - 0.040849 * sin(2 * gamma))
        let decl = 0.006918 - 0.399912 * cos(gamma) + 0.070257 * sin(gamma) - 0.006758 * cos(2 * gamma) + 0.000907 * sin(2 * gamma) - 0.002697 * cos(3 * gamma) + 0.00148 * sin(3 * gamma)
        let latRad = lat * Double.pi / 180
        let cosHA = cos(90.833 * Double.pi / 180) / (cos(latRad) * cos(decl)) - tan(latRad) * tan(decl)
        if cosHA < -1 || cosHA > 1 { return nil }
        let ha = acos(cosHA) * 180 / Double.pi
        let tz = Double(TimeZone.current.secondsFromGMT(for: now)) / 60
        func fmt(_ mins: Double) -> String { var m = Int(mins.rounded()) % 1440; if m < 0 { m += 1440 }; return String(format: "%02d:%02d", m / 60, m % 60) }
        let riseMin = 720 - 4 * (lon + ha) - eqtime + tz
        let setMin = 720 - 4 * (lon - ha) - eqtime + tz
        let alt = -0.833 * Double.pi / 180
        let cosAz = (sin(decl) - sin(alt) * sin(latRad)) / (cos(alt) * cos(latRad))
        let az = acos(min(1, max(-1, cosAz))) * 180 / Double.pi
        let len = Int((setMin - riseMin).rounded())
        return (fmt(riseMin), fmt(setMin), String(format: "%d:%02d", len / 60, len % 60), az, 360 - az)
    }
    private var direction: String {
        let dirsZh = ["北","北偏东","东北","东偏北","东","东偏南","东南","南偏东","南","南偏西","西南","西偏南","西","西偏北","西北","北偏西"]
        let dirsEn = ["N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW"]
        let idx = Int((compass.heading + 11.25) / 22.5) % 16
        return lang.lang == .zh ? dirsZh[idx] : dirsEn[idx]
    }
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0), Color(red: 0.0, green: 0.28, blue: 0.85)], startPoint:.top, endPoint:.bottom).ignoresSafeArea()
            ScrollView {
            VStack(spacing: 10) {
                HStack { Text(lang.lang == .zh ? "指南针" : "Compass").font(.largeTitle.bold()).foregroundColor(.white); Spacer() }
                ZStack {
                    Circle().fill(!tubeLevel && compass.tiltAngle < 0.5 ? Color.green.opacity(0.55) : Color.white.opacity(0.18)).frame(width: 110, height: 110).overlay(Circle().stroke(!tubeLevel && compass.tiltAngle < 0.5 ? Color.green : Color.white.opacity(0.9), lineWidth: 1.5))
                    Circle().stroke(!tubeLevel && compass.tiltAngle < 0.5 ? Color.green : Color.white.opacity(0.7), lineWidth: 1).frame(width: 56, height: 56)
                    Rectangle().fill(Color.white.opacity(0.8)).frame(width: 1, height: 150)
                    Rectangle().fill(Color.white.opacity(0.8)).frame(width: 150, height: 1)
                    if tubeLevel {
                        Circle().fill(abs(tubeAngle) < 0.5 ? Color.green : Color.black.opacity(0.55)).frame(width: 110, height: 110).overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                        ZStack {
                            HStack { Rectangle().fill(Color.white).frame(width: 26, height: 2); Spacer(); Rectangle().fill(Color.white).frame(width: 26, height: 2) }.frame(width: 92)
                            Text("\(Int(tubeAngle.rounded()))°").font(.system(size: 34, weight: .light)).foregroundColor(.white)
                        }.rotationEffect(.degrees(abs(compass.tiltZ) < 0.35 ? -atan2(compass.tiltX, -compass.tiltY) * 180 / Double.pi : 0))
                    } else {
                        Circle().fill(compass.tiltAngle < 0.5 ? Color.green : Color(red: 0.0, green: 0.9, blue: 0.6)).frame(width: 34, height: 34).overlay(Circle().stroke(Color.white, lineWidth: 1.5)).offset(x: CGFloat(max(-38, min(38, -compass.tiltX * 160))), y: CGFloat(max(-38, min(38, compass.tiltY * 160))))
                    }
                    ZStack {
                        ForEach(0..<180) { i in
                            Rectangle().fill(Color.white).frame(width: i % 15 == 0 ? 3 : 1, height: i % 15 == 0 ? 20 : 13).offset(y: -132).rotationEffect(.degrees(Double(i) * 2))
                        }
                        Text("0").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 0)).offset(y: -164).rotationEffect(.degrees(0))
                        Text("30").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 30)).offset(y: -164).rotationEffect(.degrees(30))
                        Text("60").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 60)).offset(y: -164).rotationEffect(.degrees(60))
                        Text("90").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 90)).offset(y: -164).rotationEffect(.degrees(90))
                        Text("120").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 120)).offset(y: -164).rotationEffect(.degrees(120))
                        Text("150").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 150)).offset(y: -164).rotationEffect(.degrees(150))
                        Text("180").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 180)).offset(y: -164).rotationEffect(.degrees(180))
                        Text("210").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 210)).offset(y: -164).rotationEffect(.degrees(210))
                        Text("240").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 240)).offset(y: -164).rotationEffect(.degrees(240))
                        Text("270").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 270)).offset(y: -164).rotationEffect(.degrees(270))
                        Text("300").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 300)).offset(y: -164).rotationEffect(.degrees(300))
                        Text("330").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 330)).offset(y: -164).rotationEffect(.degrees(330))
                        Text(lang.lang == .zh ? "北" : "N").font(.system(size: 30, weight: .medium)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 0)).offset(y: -92).rotationEffect(.degrees(0))
                        Text(lang.lang == .zh ? "东" : "E").font(.system(size: 30, weight: .medium)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 90)).offset(y: -92).rotationEffect(.degrees(90))
                        Text(lang.lang == .zh ? "南" : "S").font(.system(size: 30, weight: .medium)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 180)).offset(y: -92).rotationEffect(.degrees(180))
                        Text(lang.lang == .zh ? "西" : "W").font(.system(size: 30, weight: .medium)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 270)).offset(y: -92).rotationEffect(.degrees(270))
                        Image(systemName: "triangle.fill").font(.system(size: 14)).foregroundColor(.red).offset(y: -148)
                        if let sun = sun {
                            Image(systemName: "sunrise.fill").font(.system(size: 22)).foregroundColor(.orange).rotationEffect(.degrees(compass.heading - sun.riseAz)).offset(y: -118).rotationEffect(.degrees(sun.riseAz))
                            Image(systemName: "sunset.fill").font(.system(size: 22)).foregroundColor(.orange).rotationEffect(.degrees(compass.heading - sun.setAz)).offset(y: -118).rotationEffect(.degrees(sun.setAz))
                        }
                    }.rotationEffect(.degrees(-compass.heading)).animation(nil, value: compass.heading)
                    if targetHeading != nil && abs(headingDeviation) > 0.5 {
                        Path { p in
                            p.move(to: CGPoint(x: 140, y: 140))
                            p.addArc(center: CGPoint(x: 140, y: 140), radius: 117, startAngle: .degrees(-90), endAngle: .degrees(-90 + headingDeviation), clockwise: headingDeviation < 0)
                            p.closeSubpath()
                        }.fill(Color.red.opacity(0.85)).frame(width: 280, height: 280)
                    }
                    Rectangle().fill(Color.white).frame(width: 4, height: 42).offset(y: -166)
                    if let t = targetHeading {
                        Image(systemName: "triangle.fill").font(.system(size: 20)).foregroundColor(.red).rotationEffect(.degrees(180)).offset(y: -131).rotationEffect(.degrees(headingDeviation))
                        Text("\(Int(t))°").font(.system(size: 17, weight: .bold)).foregroundColor(.red).rotationEffect(.degrees(-headingDeviation)).offset(y: -190).rotationEffect(.degrees(headingDeviation))
                    }
                }
                .frame(width: 340, height: 340)
                .contentShape(Circle())
                .onTapGesture {
                    if targetHeading == nil { targetHeading = compass.heading } else { targetHeading = nil }
                }
                Text("\(Int(compass.heading))°").font(.system(size: 56, weight: .semibold)).foregroundColor(.white).animation(nil, value: compass.heading).animation(nil, value: compass.heading)
                ZStack {
                    Text(direction).foregroundColor(.white).animation(nil, value: compass.heading).animation(nil, value: direction)
                    HStack { Spacer(); HStack(spacing: 0) {
                        Button { tubeLevel = false } label: { Text(lang.lang == .zh ? "牛眼" : "Bull").font(.system(size: 13, weight: .semibold)).foregroundColor(tubeLevel ? .white : .black).frame(width: 52, height: 28).background(tubeLevel ? Color.clear : Color.white).clipShape(Capsule()) }
                        Button { tubeLevel = true } label: { Text(lang.lang == .zh ? "管状" : "Tube").font(.system(size: 13, weight: .semibold)).foregroundColor(tubeLevel ? .black : .white).frame(width: 52, height: 28).background(tubeLevel ? Color.white : Color.clear).clipShape(Capsule()) }
                    }.padding(2).background(Color.white.opacity(0.25)).clipShape(Capsule()).overlay(Capsule().stroke(Color.white.opacity(0.9), lineWidth: 1)) }
                }
                Text((tubeLevel ? abs(tubeAngle) : compass.tiltAngle) < 0.5 ? (lang.lang == .zh ? (tubeLevel && tubeVertical ? "已垂直" : "已水平") : (tubeLevel && tubeVertical ? "Vertical" : "Level")) : (lang.lang == .zh ? "倾角 \(String(format: "%.1f", tubeLevel ? abs(tubeAngle) : compass.tiltAngle))°" : "Tilt \(String(format: "%.1f", tubeLevel ? abs(tubeAngle) : compass.tiltAngle))°")).font(.system(size: 23, weight: .semibold)).foregroundColor((tubeLevel ? abs(tubeAngle) : compass.tiltAngle) < 0.5 ? .green : .white)
                if let t = targetHeading {
                    Text(lang.lang == .zh ? "目标 \(Int(t))° · " + (abs(headingDeviation) < 3 ? "已对准" : "偏离 \(Int(abs(headingDeviation)))°，向\(headingDeviation > 0 ? "右" : "左")转") : "Target \(Int(t))° · " + (abs(headingDeviation) < 3 ? "Aligned" : "Off by \(Int(abs(headingDeviation)))°, turn \(headingDeviation > 0 ? "right" : "left")")).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                }
                if let sun = sun {
                MetricTapBounce(shrink: 0.98) {
                HStack {
                    VStack { Text(lang.lang == .zh ? "日出" : "Sunrise").foregroundColor(.white); Text(sun.rise).bold().foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "日落" : "Sunset").foregroundColor(.white); Text(sun.set).bold().foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "昼长" : "Daylight").foregroundColor(.white); Text(sun.length).bold().foregroundColor(.white) }.frame(maxWidth: .infinity)
                }.padding().liquidGlass(corner: 20)
                }
                }
                MetricTapBounce(shrink: 0.98) {
                HStack {
                    VStack { Text(lang.lang == .zh ? "海拔" : "Altitude").foregroundColor(.white); Text("\(Int(compass.altitude)) \(lang.lang == .zh ? "米" : "m")").bold().foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "气压" : "Pressure").foregroundColor(.white); Text("\(Int(compass.pressure)) hPa").bold().foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "定位精度" : "Accuracy").foregroundColor(.white); Text("\(Int(max(compass.accuracy,0))) \(lang.lang == .zh ? "米" : "m")").bold().foregroundColor(.white) }.frame(maxWidth: .infinity)
                }.padding().liquidGlass(corner: 20)
                }
                MetricTapBounce(shrink: 0.98) {
                VStack(spacing: 4) {
                    Text(copiedCoords ? (lang.lang == .zh ? "已复制" : "Copied") : (lang.lang == .zh ? "当前坐标（点按复制）" : "Coordinates (tap to copy)")).foregroundColor(.white)
                    HStack {
                        VStack { Text(compass.latitude >= 0 ? (lang.lang == .zh ? "北纬" : "N") : (lang.lang == .zh ? "南纬" : "S")).foregroundColor(.white); Text(String(format: "%.4f°", abs(compass.latitude))).bold().foregroundColor(.white) }.frame(maxWidth: .infinity)
                        VStack { Text(compass.longitude >= 0 ? (lang.lang == .zh ? "东经" : "E") : (lang.lang == .zh ? "西经" : "W")).foregroundColor(.white); Text(String(format: "%.4f°", abs(compass.longitude))).bold().foregroundColor(.white) }.frame(maxWidth: .infinity)
                    }
                }.padding().liquidGlass(corner: 20)
                .contentShape(Rectangle())
                .onTapGesture {
                    UIPasteboard.general.string = String(format: "%.6f, %.6f", compass.latitude, compass.longitude)
                    copiedCoords = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copiedCoords = false }
                }
                }
                MetricTapBounce(shrink: 0.98) {
                HStack { VStack(alignment: .leading) { Text(copiedPlace ? (lang.lang == .zh ? "已复制" : "Copied") : (lang.lang == .zh ? "位置（点按复制）" : "Place (tap to copy)")).foregroundColor(.white); Text(placeText != "—" ? placeText : compass.place).bold().foregroundColor(.white) }; Spacer() }.padding().liquidGlass(corner: 20)
                .contentShape(Rectangle())
                .onTapGesture {
                    UIPasteboard.general.string = placeText != "—" ? placeText : compass.place
                    copiedPlace = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copiedPlace = false }
                }
                }
                Button { compass.start() } label: { Label(lang.lang == .zh ? "刷新定位" : "Refresh Location", systemImage: "location.circle").frame(maxWidth: .infinity).contentShape(Rectangle()) }.padding().foregroundColor(.white).background(RoundedRectangle(cornerRadius: 28).fill(LinearGradient(colors: [Color(red: 0.35, green: 0.65, blue: 1.0), Color(red: 0.0, green: 0.35, blue: 0.95)], startPoint: .top, endPoint: .bottom)))
            }.padding()
            }
        }
        .onAppear { compass.start() }
        .onDisappear { compass.stop() }
    }
}

struct RefreshCircleBackground: View {
    var body: some View {
        if #available(iOS 26.0, *) {
            Color.clear
        } else {
            Circle().fill(Color.white.opacity(0.55)).overlay(Circle().stroke(Color.white.opacity(0.95), lineWidth: 1.2)).shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 3)
        }
    }
}

struct MetricTapBounce<Content: View>: View {
    let shrink: CGFloat
    let content: Content
    @State private var tapped = false
    init(shrink: CGFloat = 0.92, @ViewBuilder content: () -> Content) {
        self.shrink = shrink
        self.content = content()
    }
    var body: some View {
        content
            .scaleEffect(tapped ? shrink : 1.0)
            .brightness(tapped ? 0.08 : 0)
            .simultaneousGesture(TapGesture().onEnded {
                withAnimation(.easeOut(duration: 0.08)) { tapped = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.35)) { tapped = false }
                }
            })
    }
}

struct ContentView: View {
    @StateObject private var engine = SpeedTestEngine()
    @StateObject private var info = NetworkInfo()
    @StateObject private var lang = LanguageManager()
    @State private var unitRaw = SpeedUnit.mbps.rawValue
    @AppStorage("speed.node") private var nodeRaw = SpeedNode.chinaAuto.rawValue
    @State private var showAbout = false
    @State private var showLanguage = false
    @State private var showDisclaimer = false
    @AppStorage("autoCheckUpdate") private var autoCheckUpdate = true
    @State private var showIPQuery = false
    @State private var showNodePicker = false
    @State private var showCompass = false
    @State private var nodeGroupChina = true
    @State private var nodePickerLevel = 0
    @State private var updateURL = ""
    @State private var showUpdate = false
    @State private var updateVersion = ""
    @State private var updateNotes = ""
    @State private var showLatest = false

    private var unit: SpeedUnit { SpeedUnit(rawValue: unitRaw) ?? .mbps }
    private var node: SpeedNode { SpeedNode(rawValue: nodeRaw) ?? .chinaAuto }

    private func t(_ k: K) -> String { lang.t(k) }



    // 紧凑分段切换（比系统 segmented 小一号）
    private func compactSegmented(options: [(String, String)],
                                  selection: Binding<String>) -> some View {
        HStack(spacing: 2) {
            ForEach(options.indices, id: \.self) { i in
                let opt = options[i]
                Button {
                    selection.wrappedValue = opt.0
                } label: {
                    Text(opt.1)
                        .font(.caption.weight(selection.wrappedValue == opt.0 ? .semibold : .regular))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .background(RoundedRectangle(cornerRadius: 7).fill(selection.wrappedValue == opt.0
                                    ? Color.white.opacity(0.75) : Color.clear))
                        .foregroundColor(Color.primary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .frame(width: 132)
        .liquidGlass(corner: 9)
    }

    var body: some View {
        TabView {
            speedBody
                .tabItem { Label(lang.lang == .zh ? "首页" : "Home", systemImage: "house.fill") }
            CompassView(lang: lang, placeText: lang.lang == .zh ? info.place : info.placeEn)
                .tabItem { Label(lang.lang == .zh ? "指南针" : "Compass", systemImage: "location.north.fill") }
            aboutSheet
                .tabItem { Label(lang.lang == .zh ? "设置" : "Settings", systemImage: "gearshape.fill") }
        }
        .onAppear { if autoCheckUpdate { checkUpdate() } }
        .alert(isPresented: $showLatest) {
            Alert(title: Text(lang.lang == .zh ? "当前已是最新版本" : "You are up to date"),
                  dismissButton: .default(Text(lang.lang == .zh ? "关闭" : "Close")))
        }
        .sheet(isPresented: $showUpdate) {
            UpdatePageView(zh: lang.lang == .zh, version: updateVersion, notes: updateNotes,
                           link: updateURL.isEmpty ? "https://github.com/yehaoge/speedtest-iOS/releases/latest" : updateURL)
        }
    }

    private func checkUpdate(manual: Bool = false) {
        guard let url = URL(string: "https://api.github.com/repos/yehaoge/speedtest-iOS/releases/latest") else { return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tag = obj["tag_name"] as? String else { return }
            let latest = tag.replacingOccurrences(of: "v", with: "")
            let current = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.5.3"
            let a = latest.split(separator: ".").map { Int($0) ?? 0 }
            let b = current.split(separator: ".").map { Int($0) ?? 0 }
            var newer = false
            for i in 0..<max(a.count, b.count) {
                let x = i < a.count ? a[i] : 0
                let y = i < b.count ? b[i] : 0
                if x != y { newer = x > y; break }
            }
            if newer {
                DispatchQueue.main.async {
                    updateVersion = latest
                    updateNotes = obj["body"] as? String ?? ""
                    updateURL = obj["html_url"] as? String ?? "https://github.com/yehaoge/speedtest-iOS/releases/latest"
                    showUpdate = true
                }
            } else if manual {
                DispatchQueue.main.async { showLatest = true }
            }
        }.resume()
    }

    private var speedBody: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 10) {
                    gaugeSection
                    startButton
                    infoCard
                    metricsRow
                    if let detail = engine.errorDetail {
                        Text("\(t(.testFailed)) (\(detail))")
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                    historySection
                }
                .padding(.horizontal)
                .padding(.top, 2)
                .padding(.bottom)
            }
            .background(
                ZStack {
                    LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0), Color(red: 0.0, green: 0.28, blue: 0.85), Color(red: 0.45, green: 0.70, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Circle().fill(RadialGradient(colors: [Color(red: 0.45, green: 0.70, blue: 1.0).opacity(0.55), Color(red: 0.45, green: 0.70, blue: 1.0).opacity(0.0)], center: .center, startRadius: 0, endRadius: 260)).frame(width: 520, height: 520).offset(x: 220, y: -420)
                    Circle().fill(RadialGradient(colors: [Color(red: 0.60, green: 0.82, blue: 1.0).opacity(0.50), Color(red: 0.60, green: 0.82, blue: 1.0).opacity(0.0)], center: .center, startRadius: 0, endRadius: 280)).frame(width: 560, height: 560).offset(x: -240, y: 480)
                    Circle().fill(RadialGradient(colors: [Color.white.opacity(0.65), Color.white.opacity(0.0)], center: .center, startRadius: 0, endRadius: 210)).frame(width: 420, height: 420).offset(x: -180, y: -80)
                }.ignoresSafeArea()
            )
            .navigationTitle(t(.title))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            info.refresh()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 19, weight: .bold))
                                .foregroundColor(.black)
                                .frame(width: 42, height: 42)
                                .background(RefreshCircleBackground())
                                .rotationEffect(.degrees(info.isRefreshing ? 360 : 0))
                                .animation(info.isRefreshing
                                           ? .linear(duration: 0.8).repeatForever(autoreverses: false)
                                           : .default,
                                           value: info.isRefreshing)
                        }
                    }
                }
            }
            .sheet(isPresented: $showLanguage) {
            ZStack { Color(red: 0.95, green: 0.95, blue: 0.97).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                HStack { Button { showLanguage = false } label: { Image(systemName: "chevron.left").font(.title2.bold()).foregroundColor(.black).frame(width: 44, height: 44).background(Circle().fill(Color.white)) }; Spacer() }
                Text(lang.lang == .zh ? "语言" : "Language").font(.largeTitle.bold())
                Button { lang.setting = .system; showLanguage = false } label: { HStack { Image(systemName: "globe").foregroundColor(.gray); VStack(alignment: .leading) { Text(t(.langSystem)).foregroundColor(.black); Text(lang.lang == .zh ? "中文" : "English").foregroundColor(.gray) }; Spacer(); if lang.setting == .system { Image(systemName: "checkmark").foregroundColor(.blue) } }.padding().background(RoundedRectangle(cornerRadius: 20).fill(Color.white)) }
                VStack(spacing: 0) {
                    Button { lang.setting = .zh; showLanguage = false } label: { HStack { Text("🇨🇳"); VStack(alignment: .leading) { Text("简体中文").foregroundColor(.black); Text("中文").foregroundColor(.gray) }; Spacer(); if lang.setting == .zh { Image(systemName: "checkmark").foregroundColor(.blue) } }.padding() }
                    Divider()
                    Button { lang.setting = .en; showLanguage = false } label: { HStack { Text("🇺🇸"); VStack(alignment: .leading) { Text("English").foregroundColor(.black); Text(lang.lang == .zh ? "英文" : "English").foregroundColor(.gray) }; Spacer(); if lang.setting == .en { Image(systemName: "checkmark").foregroundColor(.blue) } }.padding() }
                }.background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                Spacer()
            }.padding() }
        }
        .sheet(isPresented: $showIPQuery) {
                IPQueryView(lang: lang, initialIP: info.publicIP == "—" ? "" : info.publicIP)
            }
            .sheet(isPresented: $showAbout) {
                aboutSheet
            }
        }
        .navigationViewStyle(.stack)
        .environment(\.locale, lang.locale)
        .onAppear {
            info.refresh()
        }
        .onChange(of: info.countryCode) { code in
            if code == "CN" { nodeRaw = SpeedNode.chinaAuto.rawValue }
            else if !code.isEmpty { nodeRaw = SpeedNode.cloudflare.rawValue }
        }
        .overlay {
            if showNodePicker {
                ZStack {
                    Rectangle()
                        .fill(Color.white.opacity(0.001))
                        .ignoresSafeArea()
                        .onTapGesture {
                            showNodePicker = false
                        }
                    VStack(spacing: 0) {
                        if nodePickerLevel == 0 {
                            Button {
                                nodeGroupChina = true
                                nodePickerLevel = 1
                            } label: {
                                HStack {
                                    Text(lang.lang == .zh ? "国内节点" : "China Nodes")
                                        .foregroundColor(Color.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Color.secondary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 16)
                            }
                            Divider().padding(.leading, 16)
                            Button {
                                nodeGroupChina = false
                                nodePickerLevel = 1
                            } label: {
                                HStack {
                                    Text(lang.lang == .zh ? "全球节点" : "Global Nodes")
                                        .foregroundColor(Color.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Color.secondary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 16)
                            }
                        } else {
                            Button {
                                nodePickerLevel = 0
                            } label: {
                                HStack {
                                    Text(nodeGroupChina
                                         ? (lang.lang == .zh ? "国内节点" : "China Nodes")
                                         : (lang.lang == .zh ? "全球节点" : "Global Nodes"))
                                        .font(.body.weight(.semibold))
                                        .foregroundColor(Color.primary)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(Color.secondary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                            Divider()
                            ScrollView {
                                VStack(spacing: 0) {
                                    ForEach(SpeedNode.allCases.filter { $0.isChina == nodeGroupChina }) { n in
                                        Button {
                                            nodeRaw = n.rawValue
                                            showNodePicker = false
                                        } label: {
                                            HStack {
                                                Text(t(n.labelKey))
                                                    .foregroundColor(Color.primary)
                                                Spacer()
                                                if node == n {
                                                    Image(systemName: "checkmark")
                                                        .foregroundColor(.blue)
                                                }
                                            }
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                        }
                                        Divider().padding(.leading, 16)
                                    }
                                }
                            }
                            .frame(height: 340)
                        }
                    }
                    .frame(width: 300, height: 430, alignment: .top)
                    .background(RoundedRectangle(cornerRadius: 20).fill(LinearGradient(colors: [Color(red: 0.55, green: 0.75, blue: 1.0).opacity(0.68), Color(red: 0.20, green: 0.50, blue: 0.98).opacity(0.62)], startPoint: .topLeading, endPoint: .bottomTrailing)).overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.7), lineWidth: 1)))
                    .shadow(color: .black.opacity(0.25), radius: 20, y: 8)
                    .transition(.identity)
                    .animation(nil, value: nodePickerLevel)
                    .animation(nil, value: showNodePicker)
                }
            }
        }
    }

    // 关于页面（右上角 ⓘ 按钮）
    private var aboutSheet: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 8)
            ZStack {
                Text(lang.lang == .zh ? "设置" : "Settings").font(.headline)
            }
                    Text(lang.lang == .zh ? "通用" : "General").foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        Button { showLanguage = true } label: { HStack { Label(lang.lang == .zh ? "语言" : "Language", systemImage: "globe").foregroundColor(.primary); Spacer(); Text(lang.setting == .system ? t(.langSystem) : (lang.setting == .zh ? "中文" : "English")).foregroundColor(.gray); Image(systemName: "chevron.right").foregroundColor(.gray) } }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                    Text(lang.lang == .zh ? "开发者" : "Developer").foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        Link(destination: URL(string: "https://v.douyin.com/dgeK6hlODU0/")!) { HStack { Label(t(.authorQQ), systemImage: "paperplane").foregroundColor(.blue); Spacer() }.contentShape(Rectangle()) }
                        Divider()
                        Link(destination: URL(string: "https://qr.alipay.com/fkx10167tqtuschqxs28u57")!) { HStack { Label(t(.supportAuthor), systemImage: "heart").foregroundColor(.blue); Spacer() }.contentShape(Rectangle()) }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                    Text(t(.about)).foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            Image(uiImage: UIImage(named: "AppIcon60x60") ?? UIImage()).resizable().frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 14))
                            VStack(alignment: .leading, spacing: 4) {
                                HStack { Text(t(.title)).bold(); Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.5.3").foregroundColor(.gray) }
                                Text(lang.lang == .zh ? "一款简洁的 iOS 网络测速工具，支持下载、上传、延迟、抖动与丢包检测，带指南针、IP 和手机号码归属地查询，支持离线 IP 和手机号码归属地查询。" : "A clean iOS network speed test tool supporting up to 10000 Mbps (10 Gbps), with download, upload, latency, jitter and packet loss tests, a compass, and online/offline IP and phone number lookup.").foregroundColor(.gray).font(.subheadline)
                            }
                        }
                        Divider()
                        Button { checkUpdate(manual: true) } label: { HStack { Text(lang.lang == .zh ? "检查更新" : "Check for Updates").foregroundColor(.primary); Spacer(); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                        Divider()
                        HStack { Text(lang.lang == .zh ? "自动检查更新" : "Auto Check Updates"); Spacer(); Toggle("", isOn: $autoCheckUpdate).labelsHidden().tint(.black) }
                        Divider()
                        Link(destination: URL(string: "https://github.com/yehaoge/speedtest-iOS")!) { HStack { Text(lang.lang == .zh ? "项目与更新" : "Project & Updates").foregroundColor(.primary); Spacer(); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                        Divider()
                        Button { showDisclaimer = true } label: { HStack { Text(lang.lang == .zh ? "查看完整免责声明" : "View Full Disclaimer").foregroundColor(.primary); Spacer() }.contentShape(Rectangle()) }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
        }
        .padding()
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(red: 0.95, green: 0.95, blue: 0.97).ignoresSafeArea())
        .sheet(isPresented: $showDisclaimer) { disclaimerSheet }
    }

    // 免责声明页面
    private var disclaimerSheet: some View {
        let sections: [(String, String)] = lang.lang == .zh ? [
            ("1. 软件性质", "本软件是开源第三方网络测速工具，本身不提供网络服务。"),
            ("2. 测速节点", "测速节点取自公开第三方来源，软件将联网完成测速。"),
            ("3. 版权与用途", "本项目仅供个人学习交流，禁止商用、违规使用。请遵守当地网络相关法律法规。"),
            ("4. 隐私", "开发者不会主动收集用户数据；定位、IP 查询等相关信息仅在设备本地或测速请求过程临时使用。"),
            ("5. 免责", "本软件按“现状”提供，在法律允许范围内，开发者不对使用本软件带来的任何损失负责。本项目以对应开源协议发布。"),
            ("6. 其他", "如节点链接涉及侵权，请联系我，核实后及时删除。")
        ] : [
            ("1. Nature of the App", "This app is an open-source third-party network speed test tool and does not itself provide network services."),
            ("2. Test Nodes", "Test nodes come from public third-party sources. The app connects to the network to perform speed tests."),
            ("3. Copyright & Use", "This project is for personal learning and exchange only. Commercial or unlawful use is prohibited. Please comply with local network laws and regulations."),
            ("4. Privacy", "The developer does not actively collect user data. Location, IP lookup and related information are used only on the device or temporarily during speed test requests."),
            ("5. Disclaimer", "This app is provided \"as is\". To the extent permitted by law, the developer is not liable for any loss arising from its use. This project is released under its corresponding open-source license."),
            ("6. Other", "If any node link infringes your rights, please contact me and it will be removed promptly after verification.")
        ]
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Image(systemName: "exclamationmark.shield").font(.largeTitle).foregroundColor(.red)
                    Text(lang.lang == .zh ? "免责声明" : "Disclaimer").font(.largeTitle.bold())
                    Text(lang.lang == .zh ? "使用本测速软件前请阅读以下条款，点按“同意并继续”即表示接受。" : "Please read the following terms before using this speed test app. Tapping \"Agree and Continue\" means you accept them.").foregroundColor(.gray)
                    ForEach(sections.indices, id: \.self) { i in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(sections[i].0).font(.headline)
                            Text(sections[i].1).foregroundColor(.gray)
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Divider()
            Button { showDisclaimer = false } label: {
                Text(lang.lang == .zh ? "同意并继续" : "Agree and Continue").font(.headline).foregroundColor(.red)
                    .frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(RoundedRectangle(cornerRadius: 28).fill(Color.red.opacity(0.12)))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .background(Color.white.ignoresSafeArea())
    }

    // 网络信息卡片
    private var infoCard: some View {
        VStack(spacing: 10) {
            infoRow("wifi", t(.connection), t(info.connection.key))
            infoRow("network", t(.cellularTech), info.cellularTech)
            infoRow("house", t(.localIP), info.localIP)
            infoRow("network", t(.subnetMask), info.subnetMask)
            infoRow("globe", t(.publicIP), info.publicIP)
            infoRow("network", t(.publicIPv6), info.ipv6)
            infoRow("mappin.and.ellipse", t(.regionNode), "\(info.region) / \(info.node)")
            Button {
                showIPQuery = true
            } label: {
                HStack(spacing: 4) {
                    infoRow("location", t(.ipPhoneQuery), lang.lang == .zh ? info.location : info.locationEn)
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundColor(Color.secondary.opacity(0.6))
                }
            }
            .buttonStyle(.plain)
            infoRow("antenna.radiowaves.left.and.right", t(.isp), lang.lang == .zh ? info.isp : info.ispEn)
        }
        .padding()
        .liquidGlass(corner: 16)
    }

    private func infoRow(_ icon: String, _ label: String, _ value: String) -> some View {
        HStack {
            Image(systemName: icon).frame(width: 24).foregroundColor(.blue)
            Text(label).foregroundColor(Color.secondary)
            Spacer()
            Text(value)
                .font(.system(.body, design: .monospaced))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .textSelection(.enabled)
        }
        .font(.subheadline)
    }

    // 仪表盘
    private var gaugeSection: some View {
        VStack(spacing: 12) {
            Spacer().frame(height: 10)
            if engine.phase == .ping {
                GaugeView(value: engine.ping, unit: "ms",
                          fraction: pingFraction(ms: engine.ping),
                          title: t(engine.phase.titleKey), color: engine.phase.color)
            } else {
                // 对数刻度：0–5000 Mbps（弧度按 Mbps 算，数字按所选单位显示）
                let frac = gaugeFraction(mbps: engine.liveSpeed, mbPerSec: unit == .mbps ? false : true)
                GaugeView(value: unit.convert(engine.liveSpeed), unit: unit.label,
                          fraction: frac,
                          title: t(engine.phase.titleKey), color: engine.phase.color)
            }
            if engine.isRunning {
                ProgressView(value: engine.progress)
                    .tint(engine.phase.color)
                    .padding(.horizontal, 40)
            }
            compactSegmented(options: SpeedUnit.allCases.map { ($0.rawValue, $0.label) },
                             selection: $unitRaw)
            Button {
                nodeGroupChina = node.isChina
                nodePickerLevel = 0
                showNodePicker = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "server.rack")
                    Text(t(node.labelKey))
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color.primary)
                .frame(minWidth: 220)
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(Capsule().fill(LinearGradient(colors: [Color.white.opacity(0.50), Color.white.opacity(0.28), Color(red: 0.55, green: 0.75, blue: 1.0).opacity(0.18)], startPoint: .topLeading, endPoint: .bottomTrailing)))
                .overlay(Capsule().stroke(Color.white.opacity(0.85), lineWidth: 1.5))
            }
            .disabled(engine.isRunning)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical)
        .liquidGlass(corner: 16)
    }

    // 四项指标

    private var metricsRow: some View {
        HStack(spacing: 10) {
            metric(t(.download), unit.convert(engine.download), unit.label, "arrow.down.circle.fill", .blue)
            metric(t(.upload), unit.convert(engine.upload), unit.label, "arrow.up.circle.fill", .green)
            metric(t(.latency), engine.ping, "ms", "bolt.fill", .orange, alwaysShow: engine.phase != .idle)
            metric(t(.jitter), engine.jitter, "ms", "waveform.path", .pink, alwaysShow: engine.phase != .idle)
            metric(t(.loss), engine.loss, "%", "wifi.exclamationmark", .red, alwaysShow: engine.phase != .idle)
        }
    }

    private func metric(_ title: String, _ value: Double, _ unit: String,
                        _ icon: String, _ color: Color, alwaysShow: Bool = false) -> some View {
        MetricTapBounce {
            VStack(spacing: 4) {
                Image(systemName: icon).foregroundColor(color)
                Text(value > 0 || alwaysShow ? formatSpeed(value) : "—")
                    .font(.headline).monospacedDigit().foregroundColor(.primary)
                Text(unit).font(.caption2).foregroundColor(Color.secondary)
                Text(title).font(.caption).foregroundColor(Color.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .liquidGlass(corner: 14)
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // 开始按钮
    private var startButton: some View {
        Button {
            if engine.isRunning {
                engine.stop()
            } else {
                info.refresh()
                Task { await engine.start(ip: info.publicIP, node: node) }
            }
        } label: {
            Text(engine.isRunning ? t(.stop) : (engine.phase == .done ? t(.again) : t(.start)))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 28).fill(LinearGradient(colors: engine.isRunning ? [Color.red.opacity(0.75), Color.red] : [Color(red: 0.35, green: 0.65, blue: 1.0), Color(red: 0.0, green: 0.35, blue: 0.95)], startPoint: .top, endPoint: .bottom)))
                .overlay(RoundedRectangle(cornerRadius: 28).stroke(Color.white.opacity(0.95), lineWidth: 1.6))
                .shadow(color: Color.blue.opacity(0.25), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
    }

    // 历史记录
    private var historySection: some View {
        LazyVStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(t(.history)).font(.headline)
                Spacer()
                if !engine.history.isEmpty {
                    Button(t(.clear), role: .destructive) { engine.clearHistory() }
                        .font(.subheadline)
                }
            }

            if engine.history.isEmpty {
                Text(t(.noHistory))
                    .font(.subheadline)
                    .foregroundColor(Color.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                if engine.history.count >= 2 {
                    let items = Array(engine.history.prefix(20).reversed())
                    TrendChart(download: items.map { unit.convert($0.download) },
                               upload: items.map { unit.convert($0.upload) },
                               downloadLabel: "\(t(.download)) (\(unit.label))",
                               uploadLabel: "\(t(.upload)) (\(unit.label))")
                        .frame(height: 170)
                }

                statsView

                ForEach(engine.history) { r in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(r.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened)
                                .locale(lang.locale)))
                            .font(.subheadline.bold())
                        HStack(spacing: 12) {
                            Label("\(formatSpeed(unit.convert(r.download))) \(unit.label)", systemImage: "arrow.down")
                                .foregroundColor(.blue)
                            Label("\(formatSpeed(unit.convert(r.upload))) \(unit.label)", systemImage: "arrow.up")
                                .foregroundColor(Color(red: 0.0, green: 0.52, blue: 0.14))
                            Label(String(format: "%.0f ms", r.ping), systemImage: "bolt")
                                .foregroundColor(.orange)
                            Label(String(format: "%.1f ms", r.jitter), systemImage: "waveform.path")
                                .foregroundColor(.pink)
                            if let loss = r.loss {
                                Label(String(format: "%.0f%%", loss), systemImage: "wifi.exclamationmark")
                                    .foregroundColor(.red)
                            }
                        }
                        .font(.caption)
                        .labelStyle(.titleAndIcon)
                        Text("\(t(.ipPrefix))\(r.ip)")
                            .font(.caption2)
                            .foregroundColor(Color.secondary)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .liquidGlass(corner: 10)
                    .contextMenu {
                        Button(t(.deleteItem), role: .destructive) { engine.deleteResult(r) }
                    }
                }
            }
        }
        .padding()
        .liquidGlass(corner: 16)
    }

    // 历史对比：最高 / 最低 / 平均 + 稳定性
    private var statsView: some View {
        let downs = engine.history.map { $0.download }
        let ups = engine.history.map { $0.upload }
        let ratio = (downs.min() ?? 0) / max(downs.max() ?? 1, 0.001)
        let (stableKey, stableColor): (K, Color) =
            ratio >= 0.8 ? (.stableGood, Color(red: 0.0, green: 0.52, blue: 0.14)) :
            ratio >= 0.5 ? (.stableOk, .orange) : (.stableBad, .red)
        return VStack(spacing: 8) {
            statRow(t(.download), .blue, downs)
            statRow(t(.upload), Color(red: 0.0, green: 0.52, blue: 0.14), ups)
            HStack {
                Text(t(.stability)).foregroundColor(Color.secondary)
                Spacer()
                Text(t(stableKey)).fontWeight(.semibold).foregroundColor(stableColor)
            }
            .font(.subheadline)
        }
        .padding(10)
        .liquidGlass(corner: 10)
    }

    private func statRow(_ label: String, _ color: Color, _ values: [Double]) -> some View {
        HStack(spacing: 12) {
            Text(label).fontWeight(.semibold).foregroundColor(color)
            Spacer()
            Text("\(t(.statsMax)) \(formatSpeed(unit.convert(values.max() ?? 0)))")
            Text("\(t(.statsMin)) \(formatSpeed(unit.convert(values.min() ?? 0)))")
            Text("\(t(.statsAvg)) \(formatSpeed(unit.convert(values.reduce(0, +) / Double(max(values.count, 1)))))")
            Text(unit.label).foregroundColor(Color.secondary)
        }
        .font(.caption)
    }
}

// rebuild
