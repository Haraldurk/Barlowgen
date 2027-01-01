import SwiftUI
import WebKit
import AVFoundation

/// Hosts barlowgen.html unchanged. The page believes it has Web MIDI: a small
/// script gives it one output device, and every message sent to that device is
/// handed to MIDIEngine.
struct WebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        // Keep the page's scripts running while the web view is not on screen,
        // so the scheduler goes on sending MIDI when the app is in the
        // background. The app itself stays awake through MIDIEngine's audio engine
        if #available(iOS 17.0, *) {
            config.preferences.inactiveSchedulingPolicy = .none
        }

        let content = config.userContentController
        content.add(context.coordinator, name: "barlowgenMIDI")
        #if DEBUG
        content.add(context.coordinator, name: "barlowgenLog")
        #endif
        WebView.addScripts(to: content)

        let web = WKWebView(frame: .zero, configuration: config)
        #if DEBUG
        if #available(iOS 16.4, *) { web.isInspectable = true }
        #endif
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.012, green: 0.012, blue: 0.039, alpha: 1)
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never

        if let url = Bundle.main.url(forResource: "barlowgen", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        WebView.current = web
        return web
    }

    /// The web view on screen, so a setting that the page reads at load can reload it
    static weak var current: WKWebView?

    /// The scripts the page gets at load. The background-audio experiment is one of them:
    /// the page reads window.BARLOWGEN_BG_AUDIO when its audio starts
    static func addScripts(to content: WKUserContentController) {
        if MIDIEngine.shared.backgroundAudio {
            content.addUserScript(WKUserScript(source: "window.BARLOWGEN_BG_AUDIO = true;",
                                               injectionTime: .atDocumentStart,
                                               forMainFrameOnly: true))
        }
        content.addUserScript(WKUserScript(source: WebMIDIBridge.polyfill,
                                           injectionTime: .atDocumentStart,
                                           forMainFrameOnly: true))
        content.addUserScript(WKUserScript(source: WebMIDIBridge.autoSelect,
                                           injectionTime: .atDocumentEnd,
                                           forMainFrameOnly: true))
        #if DEBUG
        content.addUserScript(WKUserScript(source: WebMIDIBridge.diagnostics,
                                           injectionTime: .atDocumentEnd,
                                           forMainFrameOnly: true))
        #endif
    }

    /// Load the page again with the scripts as the settings now call for
    static func reloadWithSettings() {
        guard let web = current else { return }
        let content = web.configuration.userContentController
        content.removeAllUserScripts()
        addScripts(to: content)
        web.reload()
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler {
        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            if message.name == "barlowgenLog" {
                let session = AVAudioSession.sharedInstance()
                MIDIEngine.shared.note("\(message.body) | \(session.category.rawValue.replacingOccurrences(of: "AVAudioSessionCategory", with: ""))"
                    + " mix=\(session.categoryOptions.contains(.mixWithOthers))"
                    + " other=\(session.isOtherAudioPlaying)")
                return
            }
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
      // Do not set navigator.audioSession.type = 'playback' here: that session
      // does not mix, and it silences every other app (tried; Synth One went mute)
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

    /// Debug builds: reports the page's audio state to the Xcode console
    /// whenever it changes, to see what iOS does on the way to the background.
    static let diagnostics = """
    (function () {
      var log = function (s) {
        try { window.webkit.messageHandlers.barlowgenLog.postMessage(String(s)); } catch (e) {}
      };
      var last = '';
      var check = function () {
        var s;
        try {
          s = 'audio=' + (AC ? AC.state : 'none') + (window.BARLOWGEN_BG_AUDIO ? ' bg=' + (typeof bgAudioEl !== 'undefined' && bgAudioEl ? (bgAudioEl.paused ? 'paused' : 'playing') : 'no element') + (window.bgAudioNote ? ' (' + window.bgAudioNote + ')' : '') : ' bg=off') + (typeof acStalled !== 'undefined' && acStalled ? ' (clock stalled)' : '') + ' hidden=' + document.hidden + ' playing=' + playing;
        } catch (e) { s = 'not ready'; }
        if (s !== last) { last = s; log(s); }
      };
      setInterval(check, 500);
      document.addEventListener('visibilitychange', check);
      window.addEventListener('error', function (e) { log('error: ' + e.message); });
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
