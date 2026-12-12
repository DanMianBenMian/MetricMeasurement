//
//  DylibEntry.swift — MetricMeasurement dylib 入口（V2.6.x 宿主集成）
//  宿主（RyConsole）dlopen 本 dylib 后调用 MetricMeasurementCreateViewController()
//  拿到一个可嵌入的 UIViewController（SwiftUI ContentView 包在 UIHostingController 里）。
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
