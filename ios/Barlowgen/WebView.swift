import SwiftUI
import WebKit

/// Hosts barlowgen.html unchanged. The page believes it has Web MIDI: a small
/// script gives it one output device, and every message sent to that device is
/// handed to MIDIEngine.
struct WebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let content = config.userContentController
        content.add(context.coordinator, name: "barlowgenMIDI")
        content.addUserScript(WKUserScript(source: WebMIDIBridge.polyfill,
                                           injectionTime: .atDocumentStart,
                                           forMainFrameOnly: true))
        content.addUserScript(WKUserScript(source: WebMIDIBridge.autoSelect,
                                           injectionTime: .atDocumentEnd,
                                           forMainFrameOnly: true))

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.012, green: 0.012, blue: 0.039, alpha: 1)
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never

        if let url = Bundle.main.url(forResource: "barlowgen", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler {
        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any],
                  let raw = body["bytes"] as? [NSNumber] else { return }
            let delayMs = (body["delayMs"] as? NSNumber)?.doubleValue ?? 0
            MIDIEngine.shared.send(raw.map { $0.uint8Value }, afterMs: delayMs)
        }
    }
}

enum WebMIDIBridge {
    static let deviceID = "barlowgen-native"

    /// Minimal Web MIDI: one output. The page passes a timestamp on the
    /// performance.now() clock; it is turned into a delay from "now" so the
    /// native side does not need to share the page's clock.
    static let polyfill = """
    (function () {
      // Tells the page it runs inside the app (it then keeps its audio output alive)
      window.BARLOWGEN_NATIVE = true;
      // 'playback' lets the sound, and with it the page, go on in the background
      // and ignores the silent switch; the default for Web Audio stops on both
      if (navigator.audioSession) {
        try { navigator.audioSession.type = 'playback'; } catch (e) {}
      }
      var post = function (m) { window.webkit.messageHandlers.barlowgenMIDI.postMessage(m); };
      var out = {
        id: '\(deviceID)',
        name: 'iPad instruments + virtual MIDI',
        manufacturer: 'Barlowgen',
        type: 'output', state: 'connected', connection: 'open',
        send: function (data, timestamp) {
          var delay = timestamp ? Math.max(0, timestamp - performance.now()) : 0;
          post({ bytes: Array.prototype.slice.call(data), delayMs: delay });
        },
        clear: function () {},
        open: function () { return Promise.resolve(out); },
        close: function () { return Promise.resolve(out); }
      };
      var access = {
        inputs: new Map(),
        outputs: new Map([[out.id, out]]),
        sysexEnabled: false,
        onstatechange: null
      };
      Object.defineProperty(navigator, 'requestMIDIAccess', {
        configurable: true,
        value: function () { return Promise.resolve(access); }
      });
    })();
    """

    /// Selects the native output in Barlowgen's MIDI section so notes flow
    /// without the user having to pick a device.
    static let autoSelect = """
    (function () {
      var tries = 0;
      var timer = setInterval(function () {
        var sel = document.getElementById('midi-dev');
        if (sel && sel.querySelector('option[value="\(deviceID)"]')) {
          sel.value = '\(deviceID)';
          sel.dispatchEvent(new Event('change'));
          clearInterval(timer);
        } else if (++tries > 40) {
          clearInterval(timer);
        }
      }, 250);
    })();
    """
}
