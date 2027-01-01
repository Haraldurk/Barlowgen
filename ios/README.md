# Barlowgen for iPad

A native shell around the web instrument. `barlowgen.html` runs unchanged
inside the app; the app adds what a browser on iPad cannot do:

- **AUv3 instruments:** choose one instrument per voice and Barlowgen plays it
  directly, with no host app in between.
- **Virtual MIDI output:** other apps see a MIDI input called "Barlowgen", so
  Synth One, AUM, GarageBand and similar apps can be played without a special
  browser.
- **MIDI devices:** a keyboard, synth or interface connected by USB (or already
  paired by Bluetooth) gets the notes too, each voice on its MIDI channel.
  Switch devices on and off under "MIDI devices" in the Instruments panel.
- **MIDI keyboard:** what you play on a connected keyboard goes to the AUv3
  instrument of one voice, chosen under "MIDI keyboard" in the Instruments
  panel, so you can play along.

**Status: runs on an iPad.** Hosting AUv3 instruments and MIDI to other apps
and playing in the background are confirmed on a device.

## Build and install

You need a Mac with Xcode 15 or later, and the iPad connected by cable.

1. Install XcodeGen, which creates the Xcode project from `project.yml`:

   ```bash
   brew install xcodegen
   ```

2. Create the project:

   ```bash
   cd ios
   ```

   ```bash
   xcodegen
   ```

3. Open it:

   ```bash
   open Barlowgen.xcodeproj
   ```

4. In Xcode, select the **Barlowgen** target, open **Signing & Capabilities**,
   and choose your **Team** (your Apple ID). If Xcode complains about the
   bundle identifier, change `com.haraldurk.Barlowgen` to something of your own.
5. Choose your iPad as the run destination and press **Run**.
6. The first time, the iPad asks you to trust the developer: Settings →
   General → VPN & Device Management.

With a free Apple ID the app stops opening after 7 days; run it from Xcode
again to renew. A paid developer account removes that limit.

### Without XcodeGen

Create a new **iOS App** project in Xcode (SwiftUI, Swift) called Barlowgen,
delete the two Swift files it generates, and drag in the five files from
`ios/Barlowgen/` plus `barlowgen.html` from the repo root (make sure
"Add to target" is ticked). Then add the **Background Modes** capability and
tick **Audio, AirPlay, and Picture in Picture**.

## Using it

- The instrument looks and works as on the web.
- Tap the **keyboard icon** on the left edge for the Instruments panel.
- **AUv3 instruments:** pick one for Primary voice, Voice 2, Voice 3 and Voice 4.
  **Open** shows the instrument's own screen, full screen, for choosing
  sounds; the keys along the bottom play it so you can hear a sound first.
- Tap **AUDIO** in Barlowgen's top bar to mute its built-in sound and hear
  only the instruments.
- **Send to other apps** is on by default. In the other app, choose
  "Barlowgen" as MIDI input.

## How it works

| File | Role |
|---|---|
| `WebView.swift` | Loads `barlowgen.html` and gives the page a Web MIDI output; everything the page sends to it is passed to the native side. |
| `MIDIEngine.swift` | Publishes the virtual MIDI source, hosts the AUv3 instruments (routing by MIDI channel 1 to 4) sends to the connected MIDI devices that are switched on, and passes what a connected keyboard plays to one slot's instrument. |
| `RoutingView.swift` | The Instruments panel and the plugin screens. |
| `ContentView.swift`, `BarlowgenApp.swift` | App frame. |
| `project.yml` | Project description for XcodeGen. |

The page schedules notes up to 150 ms ahead. Each message carries its delay,
and the native side fires it after that delay.

## Known limits of this version

- The chosen instruments and their sounds are remembered between launches
  (confirmed on an iPad with Mela). The sound is saved when the instrument's
  screen closes and when the app leaves the foreground; they are not part of
  Barlowgen's own presets or sessions.
- Tuning is not sent: instruments play the nearest ordinary note, as with any
  MIDI output from Barlowgen.
- Playing in the background (confirmed on an iPad, needs iOS 17 or later):
  the web view is told not to suspend off screen, and the page keeps time
  without its audio clock. Only MIDI goes out then: instruments in other apps
  and AUv3 instruments hosted here keep playing, while the page's built-in
  sounds stay silent until the app is in front again. An experiment to keep them
  playing (switch "Keep playing in the background" in the Instruments panel; switching it
  reloads the page) sends them through a media element. On a device the element plays on, but
  iOS interrupts the audio context that feeds it; the page asks for it back every second.
  With that the built-in sounds were heard in the background on an iPad. The switch is on by default;
  someone who had switched it keeps their choice. After each stay in the
  background the Instruments panel shows a line
  `background N s: app ticks …, MIDI messages …`. LFOs and step sequences
  go on in the background too (not yet tried on a device), in coarser steps.
- Saving sessions and exporting presets from the web page may not work inside
  the app, because those use browser downloads.
