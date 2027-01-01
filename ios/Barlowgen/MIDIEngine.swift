import AVFoundation
import AudioToolbox
import CoreMIDI
import UIKit

/// Receives the MIDI that the web instrument sends and delivers it to
///  1. a virtual MIDI source named "Barlowgen", which other apps (Synth One,
///     AUM, GarageBand ...) can choose as their MIDI input, and
///  2. up to four AUv3 instruments hosted here, one per Barlowgen voice,
///     chosen by MIDI channel (primary = 1, voice 2 = 2, voice 3 = 3, voice 4 = 4), and
///  3. the MIDI devices switched on in the panel: keyboards, synths and
///     interfaces connected by USB or Bluetooth, and the MIDI inputs of other apps.
///
/// It also listens to connected MIDI keyboards: what is played on one goes to
/// the AUv3 instrument of the voice chosen in the panel, to play along.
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
        Slot(id: 2, title: "Voice 3", channel: 3),
        Slot(id: 3, title: "Voice 4", channel: 4)
    ]
    /// A MIDI destination the system offers: a connected device or another app's input.
    struct Device: Identifiable {
        let id: Int32              // CoreMIDI's unique id, the same at the next launch
        let name: String
        let endpoint: MIDIEndpointRef
        let hardware: Bool         // false = another app's virtual input
        var enabled: Bool
    }

    @Published var devices: [Device] = []
    /// On unless switched off: the page's built-in sounds leave through a media element, which iOS may keep
    /// playing in the background. WebView hands it to the page at load and reloads the page on a change.
    @Published var backgroundAudio = UserDefaults.standard.object(forKey: "barlowgen.audio.background") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(backgroundAudio, forKey: "barlowgen.audio.background")
            if backgroundAudio != oldValue { WebView.reloadWithSettings() }   // the page reads it at load
        }
    }
    /// Connected keyboards (MIDI sources with hardware behind them), by name
    @Published var keyboards: [String] = []
    /// The slot a connected keyboard plays: -1 = none, else the slot's id
    @Published var keyboardSlot = UserDefaults.standard.object(forKey: "barlowgen.midi.keyboardSlot") as? Int ?? 0 {
        didSet {
            UserDefaults.standard.set(keyboardSlot, forKey: "barlowgen.midi.keyboardSlot")
            updateKeyboardChannel()
        }
    }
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
    private var deviceEndpoints: [MIDIEndpointRef] = []
    private var keyboardChannel: Int?          // the chosen slot's MIDI channel, nil = keyboard off

    private var client = MIDIClientRef()
    private var source = MIDIEndpointRef()
    private var outPort = MIDIPortRef()
    private var inPort = MIDIPortRef()
    private var connectedSources: Set<MIDIEndpointRef> = []
    private let devicesKey = "barlowgen.midi.devices"   // [unique id: on or off], as chosen in the panel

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

        // The block runs when a MIDI device is connected or removed
        MIDIClientCreateWithBlock("Barlowgen" as CFString, &client) { [weak self] message in
            switch message.pointee.messageID {
            case .msgSetupChanged, .msgObjectAdded, .msgObjectRemoved:
                DispatchQueue.main.async { self?.refreshDevices() }
            default: break
            }
        }
        // The older packet API is used on purpose: it is simple and still works.
        MIDISourceCreate(client, "Barlowgen" as CFString, &source)
        MIDIOutputPortCreate(client, "Barlowgen out" as CFString, &outPort)
        MIDIInputPortCreateWithBlock(client, "Barlowgen in" as CFString, &inPort) { [weak self] list, _ in
            self?.receive(list)
        }
        updateKeyboardChannel()
        refreshDevices()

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

        // The engine stops itself when the output changes (Bluetooth speaker,
        // headphones, audio interface) and does not start again by itself
        NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange,
                                               object: engine, queue: .main) { [weak self] _ in
            self?.rebuildAfterRouteChange()
        }

        // Diagnostics for playing in the background: whether the app kept
        // running there (ticks) and whether the page kept sending MIDI
        NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification,
                                               object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.backgroundSince = Date(); self.backgroundTicks = 0; self.backgroundMessages = 0
            self.backgroundTimer?.invalidate()
            self.backgroundTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                self?.backgroundTicks += 1
            }
        }
        NotificationCenter.default.addObserver(forName: UIApplication.willEnterForegroundNotification,
                                               object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            // Back in front: make sure the session is active and the engine runs. After a stay
            // in the background with nothing playing, iOS may have stopped both
            try? AVAudioSession.sharedInstance().setActive(true)
            self.startEngineIfNeeded()
            guard let since = self.backgroundSince else { return }
            self.backgroundTimer?.invalidate(); self.backgroundTimer = nil
            self.backgroundSince = nil
            self.note("background \(Int(Date().timeIntervalSince(since))) s: app ticks \(self.backgroundTicks),"
                + " MIDI messages \(self.backgroundMessages), engine \(self.engine.isRunning ? "running" : "stopped")")
        }
        // A plugin's sound is saved when the app leaves the foreground; iOS
        // gives no later moment that is sure to come
        NotificationCenter.default.addObserver(forName: UIApplication.willResignActiveNotification,
                                               object: nil, queue: .main) { [weak self] _ in self?.saveStates() }
    }

    // MARK: MIDI devices

    /// Lists the MIDI destinations the system offers now. A device connected by
    /// cable is on when it is first seen; another app's input is off, because
    /// such an app usually listens to the virtual output already and would
    /// play every note twice.
    func refreshDevices() {
        let saved = UserDefaults.standard.dictionary(forKey: devicesKey) as? [String: Bool] ?? [:]
        var found: [Device] = []
        for i in 0..<MIDIGetNumberOfDestinations() {
            let endpoint = MIDIGetDestination(i)
            guard endpoint != 0 else { continue }
            var offline: Int32 = 0
            MIDIObjectGetIntegerProperty(endpoint, kMIDIPropertyOffline, &offline)
            if offline != 0 { continue }
            var uid: Int32 = 0
            MIDIObjectGetIntegerProperty(endpoint, kMIDIPropertyUniqueID, &uid)
            var text: Unmanaged<CFString>?
            MIDIObjectGetStringProperty(endpoint, kMIDIPropertyDisplayName, &text)
            let name = (text?.takeRetainedValue() as String?) ?? "MIDI device"
            var entity = MIDIEntityRef()
            let hardware = MIDIEndpointGetEntity(endpoint, &entity) == noErr && entity != 0
            found.append(Device(id: uid, name: name, endpoint: endpoint, hardware: hardware,
                                enabled: saved[String(uid)] ?? hardware))
        }
        found.sort { ($0.hardware ? 0 : 1, $0.name) < ($1.hardware ? 0 : 1, $1.name) }
        if found.map({ $0.id }) != devices.map({ $0.id }) {
            note("MIDI devices: " + (found.isEmpty ? "none" : found.map { $0.name + ($0.enabled ? " (on)" : " (off)") }.joined(separator: ", ")))
        }
        devices = found
        let on = found.filter { $0.enabled }.map { $0.endpoint }
        queue.async { self.deviceEndpoints = on }
        refreshKeyboards()
    }

    // MARK: MIDI keyboards (input)

    /// Listens to every MIDI source that has hardware behind it. Other apps'
    /// virtual outputs are left out: one that passes Barlowgen's own notes on
    /// would play them a second time.
    private func refreshKeyboards() {
        var names: [String] = []
        var present: Set<MIDIEndpointRef> = []
        for i in 0..<MIDIGetNumberOfSources() {
            let endpoint = MIDIGetSource(i)
            guard endpoint != 0, endpoint != source else { continue }
            var offline: Int32 = 0
            MIDIObjectGetIntegerProperty(endpoint, kMIDIPropertyOffline, &offline)
            if offline != 0 { continue }
            var entity = MIDIEntityRef()
            guard MIDIEndpointGetEntity(endpoint, &entity) == noErr, entity != 0 else { continue }
            var text: Unmanaged<CFString>?
            MIDIObjectGetStringProperty(endpoint, kMIDIPropertyDisplayName, &text)
            names.append((text?.takeRetainedValue() as String?) ?? "MIDI keyboard")
            present.insert(endpoint)
            if !connectedSources.contains(endpoint) { MIDIPortConnectSource(inPort, endpoint, nil) }
        }
        connectedSources = present
        if names != keyboards { note("MIDI keyboards: " + (names.isEmpty ? "none" : names.joined(separator: ", "))) }
        keyboards = names
    }

    private func updateKeyboardChannel() {
        let channel = slots.first(where: { $0.id == keyboardSlot })?.channel
        queue.async { self.keyboardChannel = channel }
    }

    /// Called on CoreMIDI's own thread with what a keyboard sent. Channel
    /// messages (notes, pedal, pitch bend …) are moved to the chosen slot's
    /// channel and played by its instrument; nothing is sent on.
    private func receive(_ list: UnsafePointer<MIDIPacketList>) {
        var messages: [[UInt8]] = []
        var packet = UnsafeRawPointer(list)
            .advanced(by: MemoryLayout<MIDIPacketList>.offset(of: \MIDIPacketList.packet)!)
            .assumingMemoryBound(to: MIDIPacket.self)
        for _ in 0..<Int(list.pointee.numPackets) {
            let length = Int(packet.pointee.length)
            let data = UnsafeRawPointer(packet)
                .advanced(by: MemoryLayout<MIDIPacket>.offset(of: \MIDIPacket.data)!)
                .assumingMemoryBound(to: UInt8.self)
            var i = 0
            while i < length {
                let status = data[i]
                guard status >= 0x80 else { i += 1; continue }          // stray data byte
                guard status < 0xF0 else {                              // system: skip (sysex to its end)
                    if status == 0xF0 { while i < length && data[i] != 0xF7 { i += 1 } }
                    i += 1; continue
                }
                let size = (status & 0xF0 == 0xC0 || status & 0xF0 == 0xD0) ? 2 : 3
                guard i + size <= length else { break }
                messages.append((0..<size).map { data[i + $0] })
                i += size
            }
            packet = UnsafePointer(MIDIPacketNext(packet))
        }
        guard !messages.isEmpty else { return }
        queue.async { [weak self] in
            guard let self, let channel = self.keyboardChannel, let block = self.blocks[channel] else { return }
            for var bytes in messages {
                bytes[0] = (bytes[0] & 0xF0) | UInt8(channel - 1)
                bytes.withUnsafeBufferPointer { buffer in
                    if let base = buffer.baseAddress { block(AUEventSampleTimeImmediate, 0, buffer.count, base) }
                }
            }
        }
    }

    func setDevice(_ id: Int32, enabled: Bool) {
        guard let i = devices.firstIndex(where: { $0.id == id }) else { return }
        devices[i].enabled = enabled
        var saved = UserDefaults.standard.dictionary(forKey: devicesKey) as? [String: Bool] ?? [:]
        saved[String(id)] = enabled
        UserDefaults.standard.set(saved, forKey: devicesKey)
        let endpoint = devices[i].endpoint
        let on = devices.filter { $0.enabled }.map { $0.endpoint }
        queue.async {
            self.deviceEndpoints = on
            // Switched off: release whatever still sounds on it (all notes off, every channel)
            if !enabled { for channel in 0..<16 { self.sendDevice(endpoint, [0xB0 | UInt8(channel), 123, 0]) } }
        }
    }

    // MARK: Remembering the instruments

    private var restoring: Set<Int> = []

    private func choiceKey(_ index: Int) -> String { "barlowgen.slot.\(index).component" }

    private func stateURL(_ index: Int) -> URL? {
        guard let dir = try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                     appropriateFor: nil, create: true) else { return nil }
        return dir.appendingPathComponent("slot\(index).austate")
    }

    /// Writes each loaded instrument's own state (its chosen sound and settings).
    func saveStates() {
        for slot in slots {
            guard let unit = slot.unit, let url = stateURL(slot.id),
                  let state = unit.auAudioUnit.fullState,
                  let data = try? PropertyListSerialization.data(fromPropertyList: state,
                                                                 format: .binary, options: 0) else { continue }
            try? data.write(to: url, options: .atomic)
        }
    }

    private func forget(slot index: Int) {
        UserDefaults.standard.removeObject(forKey: choiceKey(index))
        if let url = stateURL(index) { try? FileManager.default.removeItem(at: url) }
    }

    /// Loads the instruments chosen last time. Called after every scan, because
    /// the instruments of other apps are registered a moment after launch.
    private func restoreSlots() {
        for slot in slots where slot.unit == nil && !restoring.contains(slot.id) {
            guard let saved = UserDefaults.standard.array(forKey: choiceKey(slot.id)) as? [NSNumber],
                  saved.count == 3 else { continue }
            let wanted = AudioComponentDescription(componentType: saved[0].uint32Value,
                                                   componentSubType: saved[1].uint32Value,
                                                   componentManufacturer: saved[2].uint32Value,
                                                   componentFlags: 0, componentFlagsMask: 0)
            guard let component = AVAudioUnitComponentManager.shared().components(matching: wanted).first
            else { continue }
            var state: [String: Any]?
            if let url = stateURL(slot.id), let data = try? Data(contentsOf: url) {
                state = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any]
            }
            restoring.insert(slot.id)
            load(component, slot: slot.id, state: state)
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
        print("[barlowgen] scan: \(scanReport)\n" + others.joined(separator: "\n"))
        restoreSlots()
    }

    func label(for component: AVAudioUnitComponent) -> String {
        "\(component.manufacturerName) \(component.name)"
    }

    // MARK: Hosting AUv3 instruments

    /// `state` is set only when restoring: a choice made in the panel starts
    /// from the instrument's own default sound.
    func load(_ component: AVAudioUnitComponent?, slot index: Int, state: [String: Any]? = nil) {
        guard slots.indices.contains(index) else { return }
        if state == nil && !restoring.contains(index) { forget(slot: index) }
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
        let chosen = component.audioComponentDescription
        UserDefaults.standard.set([NSNumber(value: chosen.componentType),
                                   NSNumber(value: chosen.componentSubType),
                                   NSNumber(value: chosen.componentManufacturer)],
                                  forKey: choiceKey(index))
        AVAudioUnit.instantiate(with: component.audioComponentDescription, options: []) { [weak self] unit, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.restoring.remove(index)
                guard let unit = unit else {
                    self.lastError = "Could not load \(name): \(error?.localizedDescription ?? "unknown error")"
                    return
                }
                if let state = state { unit.auAudioUnit.fullState = state }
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

    /// Connects every loaded instrument again in the new output's format and
    /// restarts the engine.
    private func rebuildAfterRouteChange() {
        note("output changed: \(AVAudioSession.sharedInstance().currentRoute.outputs.map { $0.portName })")
        for slot in slots {
            guard let unit = slot.unit else { continue }
            engine.disconnectNodeOutput(unit)
            engine.connect(unit, to: engine.mainMixerNode, format: nil)
        }
        try? AVAudioSession.sharedInstance().setActive(true)
        startEngineIfNeeded()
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

    private var backgroundSince: Date?
    private var backgroundTicks = 0
    private var backgroundMessages = 0
    private var backgroundTimer: Timer?

    func send(_ bytes: [UInt8], afterMs delayMs: Double) {
        guard !bytes.isEmpty else { return }
        if backgroundSince != nil { backgroundMessages += 1 }
        queue.asyncAfter(deadline: .now() + max(0, delayMs) / 1000) { [weak self] in
            self?.deliver(bytes)
        }
    }

    private func deliver(_ bytes: [UInt8]) {
        if virtualEnabled { sendVirtual(bytes) }
        for endpoint in deviceEndpoints { sendDevice(endpoint, bytes) }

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

    private func sendDevice(_ endpoint: MIDIEndpointRef, _ bytes: [UInt8]) {
        var packetList = MIDIPacketList()
        let packet = MIDIPacketListInit(&packetList)
        _ = MIDIPacketListAdd(&packetList, MemoryLayout<MIDIPacketList>.size, packet, 0, bytes.count, bytes)
        MIDISend(outPort, endpoint, &packetList)
    }
}
