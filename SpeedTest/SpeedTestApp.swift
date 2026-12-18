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
            case .download: return Color(red: 0.0, green: 0.28, blue: 0.85)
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
                    line(upload, size: geo.size, maxV: maxV, color: .green)
                }
            }
            HStack(spacing: 16) {
                legend(downloadLabel, .blue)
                legend(uploadLabel, .green)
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
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(t(.ipSectionTitle)).font(.subheadline).foregroundColor(Color.secondary)
                    HStack {
                        TextField(t(.ipInputHint), text: $input)
                            .keyboardType(.numbersAndPunctuation)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .font(.system(.body, design: .monospaced))
                        Button(querying ? t(.querying) : t(.query)) {
                            Task { await lookup() }
                        }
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
                    Text(t(.phoneQueryTitle)).font(.subheadline).foregroundColor(Color.secondary)
                    HStack {
                        TextField(t(.phoneInputHint), text: $phoneInput)
                            .keyboardType(.phonePad)
                            .autocorrectionDisabled()
                            .font(.system(.body, design: .monospaced))
                        Button(phoneQuerying ? t(.querying) : t(.query)) {
                            Task { await lookupPhone() }
                        }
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
    private let altimeter = CMAltimeter()
    private let manager = CLLocationManager()
    override init() { super.init(); manager.delegate = self; manager.headingFilter = 0.5 }
    func start() { GeoNamesOffline.load(); manager.requestWhenInUseAuthorization(); manager.startUpdatingHeading(); manager.startUpdatingLocation()
        if CMAltimeter.isRelativeAltitudeAvailable() { altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] data, _ in if let d = data { self?.pressure = d.pressure.doubleValue * 10 } } }
    }
    func stop() { manager.stopUpdatingHeading(); manager.stopUpdatingLocation(); altimeter.stopRelativeAltitudeUpdates() }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let loc = locations.last { altitude = loc.altitude; accuracy = loc.horizontalAccuracy; latitude = loc.coordinate.latitude; longitude = loc.coordinate.longitude
            if let offline = GeoNamesOffline.nearest(lat: loc.coordinate.latitude, lon: loc.coordinate.longitude, zh: true) { place = offline }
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

struct CompassView: View {
    @ObservedObject var lang: LanguageManager
    @StateObject private var compass = CompassManager()
    var placeText: String = "—"
    private var direction: String {
        let dirsZh = ["北","东北","东","东南","南","西南","西","西北"]
        let dirsEn = ["N","NE","E","SE","S","SW","W","NW"]
        let idx = Int((compass.heading + 22.5) / 45) % 8
        return lang.lang == .zh ? dirsZh[idx] : dirsEn[idx]
    }
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0), Color(red: 0.0, green: 0.28, blue: 0.85)], startPoint:.top, endPoint:.bottom).ignoresSafeArea()
            ScrollView {
            VStack(spacing: 18) {
                HStack { Text(lang.lang == .zh ? "指南针" : "Compass").font(.largeTitle.bold()); Spacer() }
                ZStack {
                    Circle().fill(Color.white.opacity(0.55)).frame(width: 240, height: 240)
                    ZStack {
                        ForEach(0..<72) { i in
                            Rectangle().fill(Color.gray.opacity(0.5)).frame(width: 1, height: i % 18 == 0 ? 14 : 8).offset(y: -107).rotationEffect(.degrees(Double(i) * 5))
                        }
                        Text("N").font(.title3.bold()).foregroundColor(.blue).offset(y: -86)
                        Text("S").foregroundColor(.gray).offset(y: 86)
                        Text("E").foregroundColor(.gray).offset(x: 86)
                        Text("W").foregroundColor(.gray).offset(x: -86)
                        Text("NE").font(.caption).foregroundColor(.gray).offset(x: 61, y: -61)
                        Text("SE").font(.caption).foregroundColor(.gray).offset(x: 61, y: 61)
                        Text("SW").font(.caption).foregroundColor(.gray).offset(x: -61, y: 61)
                        Text("NW").font(.caption).foregroundColor(.gray).offset(x: -61, y: -61)
                    }.animation(nil, value: compass.heading)
                    VStack(spacing: 0) {
                        Image(systemName: "triangle.fill").font(.system(size: 30)).foregroundColor(.red).scaleEffect(x: 0.7, y: 3.2).frame(height: 90)
                        Image(systemName: "triangle.fill").font(.system(size: 30)).foregroundColor(.blue).scaleEffect(x: 0.7, y: 3.2).rotationEffect(.degrees(180)).frame(height: 90)
                    }.rotationEffect(.degrees(-compass.heading))
                    Circle().fill(Color.white).frame(width: 44, height: 44).shadow(radius: 4)
                }
                Text("\(Int(compass.heading))°").font(.system(size: 56, weight: .semibold)).animation(nil, value: compass.heading)
                Text(direction).foregroundColor(.white).animation(nil, value: direction)
                HStack {
                    VStack { Text(lang.lang == .zh ? "海拔" : "Altitude").foregroundColor(.white); Text("\(Int(compass.altitude)) \(lang.lang == .zh ? "米" : "m")").bold() }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "气压" : "Pressure").foregroundColor(.white); Text("\(Int(compass.pressure)) hPa").bold() }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "定位精度" : "Accuracy").foregroundColor(.white); Text("\(Int(max(compass.accuracy,0))) \(lang.lang == .zh ? "米" : "m")").bold() }.frame(maxWidth: .infinity)
                }.padding().liquidGlass(corner: 20)
                VStack(spacing: 4) {
                    Text(lang.lang == .zh ? "当前坐标" : "Coordinates").foregroundColor(.white)
                    HStack {
                        VStack { Text(compass.latitude >= 0 ? (lang.lang == .zh ? "北纬" : "N") : (lang.lang == .zh ? "南纬" : "S")).foregroundColor(.white); Text(String(format: "%.4f°", abs(compass.latitude))).bold() }.frame(maxWidth: .infinity)
                        VStack { Text(compass.longitude >= 0 ? (lang.lang == .zh ? "东经" : "E") : (lang.lang == .zh ? "西经" : "W")).foregroundColor(.white); Text(String(format: "%.4f°", abs(compass.longitude))).bold() }.frame(maxWidth: .infinity)
                    }
                }.padding().liquidGlass(corner: 20)
                HStack { VStack(alignment: .leading) { Text(lang.lang == .zh ? "位置" : "Place").foregroundColor(.white); Text(compass.place != "—" ? compass.place : placeText).bold() }; Spacer() }.padding().liquidGlass(corner: 20)
                Button { compass.start() } label: { Label(lang.lang == .zh ? "重新定位" : "Relocate", systemImage: "location.circle").frame(maxWidth: .infinity).contentShape(Rectangle()) }.padding().foregroundColor(.white).background(RoundedRectangle(cornerRadius: 28).fill(LinearGradient(colors: [Color(red: 0.35, green: 0.65, blue: 1.0), Color(red: 0.0, green: 0.35, blue: 0.95)], startPoint: .top, endPoint: .bottom)))
            }.padding()
            }
        }
        .onAppear { compass.start() }
        .onDisappear { compass.stop() }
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
    @State private var showIPQuery = false
    @State private var showNodePicker = false
    @State private var showCompass = false
    @State private var nodeGroupChina = true
    @State private var nodePickerLevel = 0
    @State private var updateURL = ""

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
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                                showNodePicker = false
                            }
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
                    .frame(width: 300)
                    .background(RoundedRectangle(cornerRadius: 20).fill(.ultraThinMaterial).overlay(RoundedRectangle(cornerRadius: 20).fill(LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0).opacity(0.45), Color(red: 0.0, green: 0.28, blue: 0.85).opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing))))
                    .shadow(color: .black.opacity(0.25), radius: 20, y: 8)
                    .transition(.scale(scale: 0.7, anchor: .center).combined(with: .opacity))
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
                        Link(destination: URL(string: "https://v.douyin.com/dgeK6hlODU0/")!) { Label(t(.authorQQ), systemImage: "paperplane").foregroundColor(.blue) }
                        Divider()
                        Link(destination: URL(string: "https://qr.alipay.com/fkx10167tqtuschqxs28u57")!) { Label(t(.supportAuthor), systemImage: "heart").foregroundColor(.blue) }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                    Text(t(.about)).foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            Image(uiImage: UIImage(data: Data(base64Encoded: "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")!)!).resizable().frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 14))
                            VStack(alignment: .leading, spacing: 4) {
                                HStack { Text(t(.title)).bold(); Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.3.2").foregroundColor(.gray) }
                                Text(lang.lang == .zh ? "简洁的 iOS 网络测速工具，支持下载、上传、延迟、抖动与丢包检测。" : "A clean iOS network speed test tool for download, upload, latency, jitter and packet loss.").foregroundColor(.gray).font(.subheadline)
                            }
                        }
                        Divider()
                        Text(lang.lang == .zh ? "检查更新" : "Check for Updates")
                        Divider()
                        HStack { Text(lang.lang == .zh ? "自动检查更新" : "Auto Check Updates"); Spacer(); Toggle("", isOn: .constant(true)).labelsHidden().tint(.black) }
                        Divider()
                        Link(destination: URL(string: "https://github.com/yehaoge/speedtest-iOS")!) { Text(lang.lang == .zh ? "项目与更新" : "Project & Updates").foregroundColor(.primary) }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
        }
        .padding()
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(red: 0.95, green: 0.95, blue: 0.97).ignoresSafeArea())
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
                withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                    showNodePicker = true
                }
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
                .liquidGlass(corner: 999)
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
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundColor(color)
            Text(value > 0 || alwaysShow ? formatSpeed(value) : "—")
                .font(.headline).monospacedDigit()
            Text(unit).font(.caption2).foregroundColor(Color.secondary)
            Text(title).font(.caption).foregroundColor(Color.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .liquidGlass(corner: 14)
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
                                .foregroundColor(.green)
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
            ratio >= 0.8 ? (.stableGood, .green) :
            ratio >= 0.5 ? (.stableOk, .orange) : (.stableBad, .red)
        return VStack(spacing: 8) {
            statRow(t(.download), .blue, downs)
            statRow(t(.upload), .green, ups)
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
