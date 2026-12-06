import SwiftUI
import WebKit
import Network

struct WebContainer: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.userContentController.add(context.coordinator, name: "native")
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        let wv = WKWebView(frame: .zero, configuration: cfg)
        wv.isOpaque = false
        wv.backgroundColor = UIColor(red: 0.02, green: 0.03, blue: 0.05, alpha: 1)
        wv.scrollView.contentInsetAdjustmentBehavior = .never
        wv.scrollView.bounces = false
        context.coordinator.web = wv
        if let url = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Web") {
            wv.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return wv
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler {
        weak var web: WKWebView?
        let monitor = NWPathMonitor()
        var timer: Timer?
        override init() {
            super.init()
            UIDevice.current.isBatteryMonitoringEnabled = true
            monitor.pathUpdateHandler = { [weak self] _ in DispatchQueue.main.async { self?.push() } }
            monitor.start(queue: .global())
            timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in self?.push() }
        }
        func push() {
            let p = monitor.currentPath
            let net = p.usesInterfaceType(.wifi) ? "wifi" : p.usesInterfaceType(.cellular) ? "cellular" : p.usesInterfaceType(.wiredEthernet) ? "ethernet" : "none"
            let lvl = Int(max(UIDevice.current.batteryLevel, 0) * 100)
            let chg = UIDevice.current.batteryState == .charging || UIDevice.current.batteryState == .full
            let ram = Int(ProcessInfo.processInfo.physicalMemory / 1_048_576)
            let js = "window.__iosInfo&&window.__iosInfo({battery:\(lvl),charging:\(chg),ram:\(ram),net:'\(net)',expensive:\(p.isExpensive)})"
            web?.evaluateJavaScript(js, completionHandler: nil)
        }
        func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
            guard let d = m.body as? [String: Any], let n = d["name"] as? String else { return }
            switch n {
            case "ready": push()
            case "haptic": UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            case "keepAwake": UIApplication.shared.isIdleTimerDisabled = (d["data"] as? Bool) ?? false
            default: break
            }
        }
    }
}
