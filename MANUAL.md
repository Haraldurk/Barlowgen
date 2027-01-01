# Barlowgen Manual

## Playing other instruments from Barlowgen on an iPad

Barlowgen can play any synth on your iPad instead of (or together with) its
own sound. It sends the notes as MIDI; the other app makes the sound.

Safari and the other regular iPad browsers cannot send MIDI. A free browser
app, **MIDIWeb Browser**, can. Everything below runs through it.

This was tested with AudioKit Synth One on 30 November 2026. The steps for
other synths and for plugin hosts follow the same pattern but have not each
been tested.

### What you need

- An iPad with iPadOS 17.6 or later.
- **MIDIWeb Browser**, free on the App Store:
  <https://apps.apple.com/app/midiweb-browser/id6757226617>
- A synth app, or an AUv3 host with instruments loaded (see below).
- Barlowgen's address: <https://haraldurk.github.io/Barlowgen/>

### Steps

1. **Open your synth first.** In its settings, turn on *background audio* so it
   keeps sounding when another app is in front. If the synth has a MIDI input
   setting, leave it on "all" or "omni".
2. **Open MIDIWeb Browser.** Tap the address field at the very top of the
   screen (next to the **aA** button), type
   `https://haraldurk.github.io/Barlowgen/` and press Go.
   The search box further down the page only searches the MIDIWeb site
   directory; it does not open addresses.
3. **Allow MIDI or Bluetooth** if the browser asks.
4. **Press `start`** in Barlowgen.
5. **Open the MIDI section** in the right-hand panel and pick your synth under
   `device`.
6. **Tap `AUDIO`** in the top bar to mute Barlowgen's own sound, so you hear
   only the synth. Leave it on to hear both layered.

Keep MIDIWeb Browser in front, or side by side with the synth in Split View.
If you switch away from the browser completely, the iPad may pause it and the
notes stop.

### Standalone synth apps

Any synth app that accepts MIDI from other apps works this way: Synth One,
and most apps that describe themselves as supporting "Core MIDI" or
"virtual MIDI". The app shows up by name in Barlowgen's `device` list.

If it does not show up:

- Make sure the synth was opened before Barlowgen, then reload the page.
- Look in the synth's settings for "virtual MIDI input" or "MIDI in" and
  turn it on.

### The Barlowgen app for iPad

The app in [`ios/`](ios/README.md) (built from source with Xcode) needs no
MIDIWeb Browser. Tap the keyboard icon on the left edge for its **Instruments**
panel:

- **AUv3 instruments:** choose one per voice; they play inside the app.
  **Open** shows the instrument's own screen with a keyboard for trying sounds.
  The choices and their sounds are remembered.
- **Built-in sounds:** with **Keep playing in the background** on (the default),
  Barlowgen's own sounds go on while another app is in front. Switch it off if
  the sound lags or crackles.
- **Virtual MIDI output:** other apps see a MIDI input called "Barlowgen".
- **MIDI devices:** instruments on a cable, and **Bluetooth MIDI devices…** to
  pair one over Bluetooth; a paired device joins the list.
- **MIDI keyboard:** which voice's AUv3 instrument a connected keyboard plays.

Playing goes on in the background: notes to AUv3 instruments, MIDI devices and
other apps, LFOs and step sequences included.

### A keyboard or synth connected by cable (iPad app)

The Barlowgen app for iPad sends its notes to MIDI devices connected to the
iPad, alongside the AUv3 instruments and the virtual output:

1. Connect the instrument to the iPad by USB.
2. In the app, tap the keyboard icon on the left edge and look under
   **MIDI devices**. The instrument is listed by name and switched on.
3. Each Barlowgen voice is sent on its own MIDI channel (1 to 4 by default). An
   instrument that listens on one channel plays that voice only; set it to
   receive all channels (omni) to hear every voice, or give the voices the same
   channel in Barlowgen.

Other apps' MIDI inputs are listed there too, switched off: an app that already
listens to "Barlowgen" would play every note twice.

To play along on the keyboard with an AUv3 instrument: under **MIDI keyboard**
in the same panel, choose the voice whose instrument the keyboard should play.
Your notes go to that instrument only; they are not sent back to the keyboard
or to other apps. If the keyboard also plays its own sound, turn its volume
down or switch its local control off to hear the AUv3 instrument alone.

### AUv3 instruments

An AUv3 instrument is a plugin. It cannot receive MIDI on its own; it has to be
loaded inside a host app, and Barlowgen sends its notes to the host.

1. Open the host and load your AUv3 instrument on a track or channel.
2. Make sure the host accepts MIDI from other apps (often called
   "virtual MIDI" or "MIDI input" in its settings).
3. Follow the steps above, choosing the **host** under `device`.

Hosts differ in what they allow:

| Host | Cost | One instrument per Barlowgen voice |
|---|---|---|
| GarageBand | Free | No. Only the selected track plays. |
| Loopy Pro | 7-day trial, then one-time purchase | Yes |
| AUM | Paid | Yes |

Many AUv3 instruments are also standalone apps. If yours is, opening it
directly is simpler than using a host.

### One instrument per voice

Each Barlowgen voice sends on its own MIDI channel:

| Voice | Default channel | Where to change it |
|---|---|---|
| Primary | 1 | MIDI section, `channel` |
| Voice 2 | 2 | tab 2, `midi ch` |
| Voice 3 | 3 | tab 3, `midi ch` |
| Voice 4 | 4 | tab 4, `midi ch` |

- **One synth for everything:** leave the synth on "omni" and it plays all
  four voices.
- **A different instrument per voice:** in a host that routes by channel, set
  one instrument to listen on channel 1, another on 2, and so on up to 4.
- **Only one voice to the synth:** set the synth to that voice's channel.

Voice 2, 3 and 4 are off until you enable them, with the dots next to
`AUDIO` or the `enable` box in their tabs.

### What is sent and what is not

- **Notes and velocity** for all four voices. `velocity depth` in the MIDI
  section sets how much louder strong beats are than weak ones.
- **The bass line** of the primary voice, on the primary channel. Set
  `bass vel` to 0 in TIMBRE to stop it.
- **The drone and the echo are not sent.** They are heard only from
  Barlowgen itself.
- **The `wave` setting does not matter** for MIDI. It only changes
  Barlowgen's own sound.
- **Tuning is sent only if you switch it on**, with `tuning over midi` in the
  MIDI section. See "Keeping the tuning" below.
- **Pressing `stop`** sends "all notes off" on every channel, so nothing
  hangs.

### Keeping the tuning

MIDI carries note numbers, so by default the synth plays the nearest ordinary
note and Barlowgen's just intonation is lost. `tuning over midi` in the MIDI
section changes that:

| Setting | What it does | Use it when |
|---|---|---|
| `off` | Nearest ordinary note. | The synth has its own tuning panel, or you want equal temperament. |
| `pitch bend` | Bends each note to its exact pitch on the voice's channel. | Almost any synth. Best with short notes. |
| `MPE` | Gives every note its own channel and its own bend. | The synth supports MPE. |

**Pitch bend.** Set the synth's pitch-bend range to the same value as
`bend range` in Barlowgen (2 semitones unless you change it). Barlowgen also
asks the synth to use that range, but many synths ignore the request. Notes
that sound at the same time on one channel share the most recent bend, so
long overlapping notes can shift slightly when the next note starts; lower
`gate` if you hear that. The bass line is not tuned in this mode; set
`bass vel` to 0 if it clashes.

**MPE.** Switch MPE on in the synth. Barlowgen then uses channels 2 to 16, one
per note, so overlapping notes each keep their own tuning. All four voices
play the same instrument in this mode, and the per-voice channels are not used.

If the notes sound badly out of tune after switching a mode on, the synth's
bend range does not match.

### On a computer

Chrome and Edge on Mac or Windows send MIDI without any extra app. Open
Barlowgen, press `start`, and choose the output under `device`. To reach
instruments in a DAW on a Mac, turn on the IAC Driver in Audio MIDI Setup and
choose it as the device; on Windows, use a virtual MIDI cable such as
loopMIDI.

A computer can also play synths on the iPad: connect the two by USB, Bluetooth
MIDI or a network MIDI session, set up in Audio MIDI Setup on a Mac.
