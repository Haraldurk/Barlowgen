import SwiftUI
import AVFoundation
import CoreAudioKit

/// Native panel: pick an AUv3 instrument for each Barlowgen voice, open its
/// own screen, and switch the virtual MIDI output on or off.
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
                    Toggle("Send to other apps", isOn: $engine.virtualOutput)
                } header: {
                    Text("Virtual MIDI output")
                } footer: {
                    Text("Other apps see a MIDI input called \u{201C}Barlowgen\u{201D}. Choose it in Synth One, AUM, GarageBand and similar apps.")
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
            .onAppear { engine.refreshInstruments() }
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
            .sheet(isPresented: Binding(get: { openSlot != nil },
                                        set: { if !$0 { openSlot = nil } })) {
                if let index = openSlot, let unit = engine.slots[index].unit {
                    NavigationStack {
                        AudioUnitScreen(unit: unit)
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
