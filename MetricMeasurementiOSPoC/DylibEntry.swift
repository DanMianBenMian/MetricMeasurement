//
//  DylibEntry.swift — MetricMeasurement dylib 入口（V2.6.x 宿主集成）
//  宿主（RyConsole）dlopen 本 dylib 后调用：
//   • MetricMeasurementCreateViewController() —— 拿可嵌入的 SwiftUI 全屏 VC
//   • MetricMeasurementProcessesJSON()        —— 同步跑一次 trace，回进程列表 JSON（CLI 用）
//
import SwiftUI
import UIKit

@_cdecl("MetricMeasurementCreateViewController")
public func MetricMeasurementCreateViewController() -> UIViewController {
    let root = NavigationStack { ContentView() }
    let host = UIHostingController(rootView: root)
    host.title = "MetricMeasurement"
    return host
}

@_cdecl("MetricMeasurementVersion")
public func MetricMeasurementVersion() -> UnsafePointer<CChar> {
    let s = "1.0-dylib"
    return (s as NSString).utf8String!
}

// 同步跑一次 trace 并返回进程列表 JSON（CLI 命令用）。
// 必须在后台线程调用（内部用 semaphore 等 async）；返回的字符串由调用方 strdup 后释放。
private var gLastJSON: String = ""
@_cdecl("MetricMeasurementProcessesJSON")
public func MetricMeasurementProcessesJSON() -> UnsafePointer<CChar> {
    let sem = DispatchSemaphore(value: 0)
    var result = "{\"ok\":false,\"error\":\"not-captured\"}"
    Task.detached(priority: .userInitiated) {
        do {
            let url = try await TraceCaptureClient.capture()
            let procs = try await Task.detached(priority: .userInitiated) {
                try ATRCProcessParser.parse(url: url)
            }.value
            var arr: [String] = []
            for p in procs {
                let name = p.name.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
                let path = (p.executablePath ?? "").replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
                let mem = p.snapshot.physicalFootprintBytes
                let cpuUser = p.snapshot.terminatedThreadUserTime
                let cpuSys = p.snapshot.terminatedThreadSystemTime
                let threads = p.threadSummary.count
                arr.append("{\"pid\":\(p.pid),\"ppid\":\(p.parentPID ?? -1),\"uid\":\(p.uid ?? 0),\"name\":\"\(name)\",\"path\":\"\(path)\",\"mem\":\(mem),\"cpuUser\":\(cpuUser),\"cpuSys\":\(cpuSys),\"threads\":\(threads)}")
            }
            result = "{\"ok\":true,\"count\":\(procs.count),\"processes\":[\(arr.joined(separator: ","))]}"
        } catch {
            let raw = error.localizedDescription
            let safe = raw.replacingOccurrences(of: "\"", with: "'").replacingOccurrences(of: "\n", with: " ")
            result = "{\"ok\":false,\"error\":\"" + safe + "\"}"
        }
        sem.signal()
    }
    sem.wait()
    gLastJSON = result
    return (gLastJSON as NSString).utf8String!
}
