import SwiftUI
import WebKit

#if os(iOS)
typealias PlatformViewRepresentable = UIViewRepresentable
#else
typealias PlatformViewRepresentable = NSViewRepresentable
#endif

/// Shows the bundled legal-pad page (Web/index.html) and connects it to SwiftData.
///
/// Page → app: `window.webkit.messageHandlers.scratchpad.postMessage({op, …})`
///   with op "ready", "set" (id, text, d, t), "delete" (id) or "copy" (text).
/// App → page: `window.__scratchpadSnapshot(notes, label)` with every note, after
///   "ready" and whenever the stored notes change (including changes from iCloud).
struct NoteWebView: PlatformViewRepresentable {
    var snapshot: [[String: Any]]
    var onMessage: ([String: Any]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onMessage: onMessage) }

    #if os(iOS)
    func makeUIView(context: Context) -> WKWebView {
        let web = makeWebView(context: context)
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.bounces = false
        web.scrollView.isScrollEnabled = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        return web
    }
    func updateUIView(_ web: WKWebView, context: Context) { update(context: context) }
    #else
    func makeNSView(context: Context) -> WKWebView {
        let web = makeWebView(context: context)
        web.setValue(false, forKey: "drawsBackground")
        return web
    }
    func updateNSView(_ web: WKWebView, context: Context) { update(context: context) }
    #endif

    private func makeWebView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.userContentController.add(WeakHandler(context.coordinator), name: "scratchpad")
        let web = WKWebView(frame: .zero, configuration: config)
        #if DEBUG
        if #available(iOS 16.4, macOS 13.3, *) { web.isInspectable = true }
        #endif
        context.coordinator.web = web
        if let page = Bundle.main.url(forResource: "index", withExtension: "html") {
            web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        }
        return web
    }

    private func update(context: Context) {
        context.coordinator.onMessage = onMessage
        context.coordinator.send(snapshot)
    }

    final class Coordinator: NSObject, WKScriptMessageHandler {
        var onMessage: ([String: Any]) -> Void
        weak var web: WKWebView?
        private var ready = false
        private var latest: [[String: Any]] = []

        init(onMessage: @escaping ([String: Any]) -> Void) { self.onMessage = onMessage }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any] else { return }
            if body["op"] as? String == "ready" {
                ready = true
                send(latest)
            } else {
                onMessage(body)
            }
        }

        func send(_ notes: [[String: Any]]) {
            latest = notes
            guard ready, let web,
                  let data = try? JSONSerialization.data(withJSONObject: notes),
                  var json = String(data: data, encoding: .utf8) else { return }
            // U+2028/2029 are valid in JSON but end a line in older JavaScript.
            json = json.replacingOccurrences(of: "\u{2028}", with: "\\u2028")
                       .replacingOccurrences(of: "\u{2029}", with: "\\u2029")
            let label = Self.storageLabel
            web.evaluateJavaScript("window.__scratchpadSnapshot && window.__scratchpadSnapshot(\(json), \"\(label)\")")
        }

        /// What the page shows under the notes list once everything is saved.
        /// Neutral on purpose: whether iCloud is on depends on the signing setup
        /// (see README, "Turning on iCloud sync").
        static var storageLabel: String { "Saved" }
    }

    /// The content controller keeps a strong reference to its handlers; this breaks the cycle.
    final class WeakHandler: NSObject, WKScriptMessageHandler {
        weak var target: WKScriptMessageHandler?
        init(_ target: WKScriptMessageHandler) { self.target = target }
        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            target?.userContentController(controller, didReceive: message)
        }
    }
}
