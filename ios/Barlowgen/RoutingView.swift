import SwiftUI
import AVFoundation
import CoreAudioKit

/// Native panel: pick an AUv3 instrument for each Barlowgen voice, open its
/// own screen, switch the virtual MIDI output on or off, and choose which
/// connected MIDI devices get the notes.
struct RoutingView: View {
    @ObservedObject private var engine = MIDIEngine.shared
    @Environment(\.dismiss) private var dismiss
    @State private var openSlot: Int?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(engine.slots) { slot in
                        VStack(alignment: .leading, spacing: 8) {
                            Text("\(slot.title) · MIDI channel \(slot.channel)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            HStack {
                                Menu(slot.name ?? "No instrument") {
                                    Button("No instrument") { engine.load(nil, slot: slot.id) }
                                    ForEach(engine.available.indices, id: \.self) { i in
                                        Button(engine.label(for: engine.available[i])) {
                                            engine.load(engine.available[i], slot: slot.id)
                                        }
                                    }
                                }
                                Spacer()
                                if slot.unit != nil {
                                    Button("Open") { openSlot = slot.id }
                                        .buttonStyle(.bordered)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("AUv3 instruments")
                } footer: {
                    Text("Each voice plays the instrument chosen here. Tap AUDIO in Barlowgen's top bar to mute its own sound. The channels are the defaults; if you change a voice's MIDI channel in Barlowgen, it plays the slot with that channel.")
                }

                Section {
                    Toggle("Keep playing in the background", isOn: $engine.backgroundAudio)
                } header: {
                    Text("Built-in sounds (experiment)")
                } footer: {
                    Text("Barlowgen's own sounds stop when the app is in the background; AUv3 instruments and MIDI go on. With this on, the sounds are sent another way that iOS may keep playing. Switching it reloads the instrument: playing stops, and settings not saved in a preset or session are lost. Switch it off if the sound lags or crackles.")
                }

                Section {
                    Toggle("Send to other apps", isOn: $engine.virtualOutput)
                } header: {
                    Text("Virtual MIDI output")
                } footer: {
                    Text("Other apps see a MIDI input called \u{201C}Barlowgen\u{201D}. Choose it in Synth One, AUM, GarageBand and similar apps.")
                }

                Section {
                    if engine.devices.isEmpty {
                        Text("No MIDI device found").foregroundColor(.secondary)
                    }
                    ForEach(engine.devices) { device in
                        Toggle(device.name, isOn: Binding(get: { device.enabled },
                                                          set: { engine.setDevice(device.id, enabled: $0) }))
                    }
                    NavigationLink("Bluetooth MIDI devices…") {
                        BluetoothMIDIView()
                            .navigationTitle("Bluetooth MIDI")
                            .navigationBarTitleDisplayMode(.inline)
                    }
                } header: {
                    Text("MIDI devices")
                } footer: {
                    Text("Keyboards, synths and interfaces connected by USB or Bluetooth, and the MIDI inputs of other apps. Each voice is sent on its MIDI channel. A connected device is on when it is first seen; another app\u{2019}s input is off, because an app that listens to \u{201C}Barlowgen\u{201D} would play every note twice.")
                }

                Section {
                    Picker("Keyboard plays", selection: $engine.keyboardSlot) {
                        Text("Nothing").tag(-1)
                        ForEach(engine.slots) { slot in
                            Text(slot.name.map { "\(slot.title) · \($0)" } ?? slot.title).tag(slot.id)
                        }
                    }
                    Text(engine.keyboards.isEmpty ? "No MIDI keyboard found" : engine.keyboards.joined(separator: ", "))
                        .foregroundColor(.secondary)
                } header: {
                    Text("MIDI keyboard")
                } footer: {
                    Text("What you play on a connected keyboard goes to the AUv3 instrument of the voice chosen here, so you can play along with it. The notes are not sent on to other devices or apps.")
                }

                Section {
                    Text(engine.scanReport + "\n" + engine.log.joined(separator: "\n"))
                        .font(.system(size: 11, design: .monospaced))
                        .textSelection(.enabled)
                    Button("Copy diagnostics") {
                        UIPasteboard.general.string = engine.scanReport + "\n" + engine.log.joined(separator: "\n")
                    }
                } header: {
                    Text("Diagnostics")
                }

                if let error = engine.lastError {
                    Section("Last problem") {
                        Text(error).foregroundColor(.red)
                    }
                }
            }
            .onAppear { engine.refreshInstruments(); engine.refreshDevices() }
            .navigationTitle("Instruments")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Rescan") { engine.refreshInstruments() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            // Full screen: a plugin's own screen needs the room, and a sheet on
            // top of this sheet is too small for most of them
            .fullScreenCover(isPresented: Binding(get: { openSlot != nil },
                                                  set: { if !$0 { openSlot = nil } })) {
                if let index = openSlot, let unit = engine.slots[index].unit {
                    NavigationStack {
                        VStack(spacing: 0) {
                            AudioUnitScreen(unit: unit)
                            AuditionKeyboard(channel: engine.slots[index].channel)
                        }
                            .ignoresSafeArea(.keyboard)
                            .onDisappear { engine.saveStates() }
                            .navigationTitle(engine.slots[index].name ?? "Instrument")
                            .navigationBarTitleDisplayMode(.inline)
                            .toolbar {
                                ToolbarItem(placement: .confirmationAction) {
                                    Button("Done") { openSlot = nil }
                                }
                            }
                    }
                }
            }
        }
    }
}

/// Shows the instrument's own screen, as supplied by the plugin.
struct AudioUnitScreen: UIViewControllerRepresentable {
    let unit: AVAudioUnit

    func makeUIViewController(context: Context) -> UIViewController {
        let host = UIViewController()
        host.view.backgroundColor = .black
        unit.auAudioUnit.requestViewController { controller in
            guard let controller = controller else { return }
            DispatchQueue.main.async {
                host.addChild(controller)
                controller.view.frame = host.view.bounds
                controller.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                host.view.addSubview(controller.view)
                controller.didMove(toParent: host)
            }
        }
        return host
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

/// A strip of keys under the plugin's screen, to hear a sound before choosing
/// it. Plays the slot's MIDI channel; slide across the keys to play a run,
/// or hold several keys for a chord.
struct AuditionKeyboard: View {
    let channel: Int
    @State private var octave = 4          // octave of the lowest key (C4 = MIDI 60)
    @State private var sounding = Set<Int>()

    private let whites = [0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19, 21, 23, 24]
    private let blackAfter: [Int: Int] = [0: 1, 1: 3, 3: 6, 4: 8, 5: 10, 7: 13, 8: 15, 10: 18, 11: 20, 12: 22]

    var body: some View {
        HStack(spacing: 8) {
            VStack(spacing: 6) {
                Button { shift(1) } label: { Image(systemName: "chevron.up") }
                Text("C\(octave)").font(.system(size: 12, design: .monospaced))
                Button { shift(-1) } label: { Image(systemName: "chevron.down") }
            }
            .frame(width: 44)
            .buttonStyle(.bordered)

            GeometryReader { geo in
                let w = geo.size.width / CGFloat(whites.count)
                ZStack(alignment: .topLeading) {
                    HStack(spacing: 0) {
                        ForEach(whites.indices, id: \.self) { i in
                            Rectangle()
                                .fill(sounding.contains(note(whites[i])) ? Color(red: 0.91, green: 0.78, blue: 0.25) : Color.white)
                                .overlay(Rectangle().stroke(Color.black, lineWidth: 1))
                        }
                    }
                    ForEach(Array(blackAfter.keys), id: \.self) { i in
                        Rectangle()
                            .fill(sounding.contains(note(blackAfter[i]!)) ? Color(red: 0.91, green: 0.78, blue: 0.25) : Color.black)
                            .frame(width: w * 0.6, height: geo.size.height * 0.6)
                            .offset(x: w * CGFloat(i + 1) - w * 0.3)
                    }
                }
                .overlay(MultiTouchPad { points in
                    play(Set(points.compactMap { key(at: $0, width: w, height: geo.size.height) }))
                })
            }
        }
        .padding(8)
        .frame(height: 110)
        .background(Color(white: 0.1))
        .onDisappear { play([]) }
    }

    private func note(_ offset: Int) -> Int { 12 * (octave + 1) + offset }

    private func key(at point: CGPoint, width w: CGFloat, height h: CGFloat) -> Int? {
        guard point.x >= 0, point.y >= 0, point.y <= h else { return nil }
        if point.y < h * 0.6 {
            for (i, offset) in blackAfter where abs(point.x - w * CGFloat(i + 1)) < w * 0.3 {
                return note(offset)
            }
        }
        let i = Int(point.x / w)
        return whites.indices.contains(i) ? note(whites[i]) : nil
    }

    /// The keys under the fingers now: stops those released, starts those new.
    private func play(_ next: Set<Int>) {
        guard next != sounding else { return }
        let status = UInt8(channel - 1) & 0x0F
        for old in sounding.subtracting(next) where (0...127).contains(old) {
            MIDIEngine.shared.send([0x80 | status, UInt8(old), 0], afterMs: 0)
        }
        for new in next.subtracting(sounding) where (0...127).contains(new) {
            MIDIEngine.shared.send([0x90 | status, UInt8(new), 100], afterMs: 0)
        }
        sounding = next
    }

    private func shift(_ by: Int) {
        play([])
        octave = min(7, max(0, octave + by))
    }
}

/// Reports where every finger on it is. SwiftUI's DragGesture follows one
/// finger only, which is why the keys could not play a chord.
struct MultiTouchPad: UIViewRepresentable {
    var onChange: ([CGPoint]) -> Void

    func makeUIView(context: Context) -> TouchView {
        let view = TouchView()
        view.onChange = onChange
        return view
    }

    func updateUIView(_ view: TouchView, context: Context) { view.onChange = onChange }

    final class TouchView: UIView {
        var onChange: (([CGPoint]) -> Void)?
        private var fingers = Set<UITouch>()

        override init(frame: CGRect) {
            super.init(frame: frame)
            isMultipleTouchEnabled = true
            backgroundColor = .clear
        }

        required init?(coder: NSCoder) { fatalError("not used") }

        private func report() { onChange?(fingers.map { $0.location(in: self) }) }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { fingers.formUnion(touches); report() }
        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { report() }
        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { fingers.subtract(touches); report() }
        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { fingers.subtract(touches); report() }
    }
}

/// iOS's own screen for finding and pairing Bluetooth MIDI devices. A device
/// paired here shows up in the list of MIDI devices like one on a cable.
struct BluetoothMIDIView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> CABTMIDICentralViewController {
        CABTMIDICentralViewController()
    }

    func updateUIViewController(_ controller: CABTMIDICentralViewController, context: Context) {}
}
