import AVFoundation
import AudioToolbox
import CoreMIDI

/// Receives the MIDI that the web instrument sends and delivers it to
///  1. a virtual MIDI source named "Barlowgen", which other apps (Synth One,
///     AUM, GarageBand ...) can choose as their MIDI input, and
///  2. up to three AUv3 instruments hosted here, one per Barlowgen voice,
///     chosen by MIDI channel (primary = 1, voice 2 = 2, voice 3 = 3).
final class MIDIEngine: ObservableObject {
    static let shared = MIDIEngine()

    struct Slot: Identifiable {
        let id: Int
        let title: String
        let channel: Int
        var name: String?
        var unit: AVAudioUnit?
    }

    @Published var slots: [Slot] = [
        Slot(id: 0, title: "Primary voice", channel: 1),
        Slot(id: 1, title: "Voice 2", channel: 2),
        Slot(id: 2, title: "Voice 3", channel: 3)
    ]
    @Published var available: [AVAudioUnitComponent] = []
    @Published var lastError: String?
    /// Diagnostics shown at the bottom of the Instruments panel
    @Published var log: [String] = []
    @Published var scanReport = ""

    func note(_ line: String) {
        print("[barlowgen] \(line)")
        DispatchQueue.main.async {
            self.log.append(line)
            if self.log.count > 40 { self.log.removeFirst(self.log.count - 40) }
        }
    }
    @Published var virtualOutput = true {
        didSet {
            let enabled = virtualOutput
            queue.async { self.virtualEnabled = enabled }
        }
    }

    private let engine = AVAudioEngine()
    private let queue = DispatchQueue(label: "barlowgen.midi", qos: .userInteractive)

    // Owned by `queue`
    private var blocks: [Int: AUScheduleMIDIEventBlock] = [:]
    private var virtualEnabled = true

    private var client = MIDIClientRef()
    private var source = MIDIEndpointRef()

    private init() {}

    // MARK: Setup

    func start() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            lastError = "Audio session: \(error.localizedDescription)"
        }

        MIDIClientCreateWithBlock("Barlowgen" as CFString, &client, nil)
        // The older packet API is used on purpose: it is simple and still works.
        MIDISourceCreate(client, "Barlowgen" as CFString, &source)

        refreshInstruments()
        // iOS registers the instruments of other apps a moment after launch, and
        // again when an app is installed: the first scan sees only Apple's own
        NotificationCenter.default.addObserver(
            forName: AVAudioUnitComponentManager.registrationsChangedNotification,
            object: nil, queue: .main) { [weak self] _ in self?.refreshInstruments() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.refreshInstruments() }

        // A running engine under a mixing playback session keeps the app alive
        // in the background without taking the audio from other apps
        startEngineIfNeeded()
        NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification,
                                               object: session, queue: .main) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            guard raw == AVAudioSession.InterruptionType.ended.rawValue else { return }
            try? session.setActive(true)
            self?.startEngineIfNeeded()
        }
    }

    func refreshInstruments() {
        let anyInstrument = AudioComponentDescription(componentType: kAudioUnitType_MusicDevice,
                                                      componentSubType: 0,
                                                      componentManufacturer: 0,
                                                      componentFlags: 0,
                                                      componentFlagsMask: 0)
        available = AVAudioUnitComponentManager.shared()
            .components(matching: anyInstrument)
            .sorted { label(for: $0) < label(for: $1) }
        // Everything iOS offers that is not Apple's, of any type, to see what a
        // missing instrument is registered as
        let everything = AudioComponentDescription(componentType: 0, componentSubType: 0,
                                                   componentManufacturer: 0,
                                                   componentFlags: 0, componentFlagsMask: 0)
        let all = AVAudioUnitComponentManager.shared().components(matching: everything)
        let others = all.filter { $0.manufacturerName != "Apple" }
            .map { "\($0.typeName): \(label(for: $0))" }
        scanReport = "instruments \(available.count), all units \(all.count), not Apple \(others.count)"
            + (others.isEmpty ? "" : "\n" + others.joined(separator: "\n"))
        print("[barlowgen] scan: \(scanReport)")
    }

    func label(for component: AVAudioUnitComponent) -> String {
        "\(component.manufacturerName) \(component.name)"
    }

    // MARK: Hosting AUv3 instruments

    func load(_ component: AVAudioUnitComponent?, slot index: Int) {
        guard slots.indices.contains(index) else { return }
        let channel = slots[index].channel

        if let old = slots[index].unit {
            queue.async { self.blocks[channel] = nil }
            engine.disconnectNodeOutput(old)
            engine.detach(old)
        }
        slots[index].unit = nil
        slots[index].name = nil
        guard let component = component else { return }

        let name = label(for: component)
        AVAudioUnit.instantiate(with: component.audioComponentDescription, options: []) { [weak self] unit, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                guard let unit = unit else {
                    self.lastError = "Could not load \(name): \(error?.localizedDescription ?? "unknown error")"
                    return
                }
                self.engine.attach(unit)
                self.engine.connect(unit, to: self.engine.mainMixerNode, format: nil)
                self.startEngineIfNeeded()
                self.slots[index].unit = unit
                self.slots[index].name = name
                // Valid once the engine has prepared the unit for rendering
                let block = unit.auAudioUnit.scheduleMIDIEventBlock
                self.queue.async { self.blocks[channel] = block }
            }
        }
    }

    private func startEngineIfNeeded() {
        guard !engine.isRunning else { return }
        _ = engine.mainMixerNode   // creates the mixer → output graph when no instrument is loaded
        engine.prepare()
        do {
            try engine.start()
        } catch {
            lastError = "Audio engine: \(error.localizedDescription)"
        }
    }

    // MARK: MIDI in from the web page

    func send(_ bytes: [UInt8], afterMs delayMs: Double) {
        guard !bytes.isEmpty else { return }
        queue.asyncAfter(deadline: .now() + max(0, delayMs) / 1000) { [weak self] in
            self?.deliver(bytes)
        }
    }

    private func deliver(_ bytes: [UInt8]) {
        if virtualEnabled { sendVirtual(bytes) }

        let status = bytes[0]
        guard status >= 0x80, status < 0xF0 else { return }
        let channel = Int(status & 0x0F) + 1
        guard let block = blocks[channel] else { return }
        bytes.withUnsafeBufferPointer { buffer in
            if let base = buffer.baseAddress {
                block(AUEventSampleTimeImmediate, 0, buffer.count, base)
            }
        }
    }

    private func sendVirtual(_ bytes: [UInt8]) {
        var packetList = MIDIPacketList()
        let packet = MIDIPacketListInit(&packetList)
        _ = MIDIPacketListAdd(&packetList, MemoryLayout<MIDIPacketList>.size, packet, 0, bytes.count, bytes)
        MIDIReceived(source, &packetList)
    }
}
