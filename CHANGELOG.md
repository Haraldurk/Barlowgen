# Changelog

Feature history of BARLOWGEN. Add new entries at the top of "Unreleased" in the
same commit as the feature. The implementation notes (function names, ranges)
are kept on purpose — they are the quickest way back into the code.

## Unreleased (after v1.2-working)

- Docs: `README.md` brought up to date (the score's voice buttons, the slider menu on every
  slider, the master tab's metre settings); `MANUAL.md` has a section on the iPad app's
  Instruments panel.
- Docs: new `screenshot.png` (four voices, voice 1's tab with a list of metres, the second in play).

- New checkbox **insert next metre** (GLOBAL, `P.metreInsert`): a list of metres crosses to its
  next metre by insertion, after Barlow: with cycles per metre at 3, old old old, new, old old,
  new new, old, new new new; that last block is the old one of the next crossing. Needs cycles
  per metre at 2 or more. `cycleDone(G, n)` now decides the next metre for voices (`metreTick`)
  and the percussion alike (G.ins holds the crossing). Saved in presets and sessions.

- New slider **⚄ coherence** (GLOBAL, `P.randCoherence` −1…1, default 0 = free): the randomizers
  of voices 2–4 pick a metre by its metric coherence with voice 1's (`cohereStrat(make)`: 12
  candidates ranked by `metricCoherence()`, drawn with weight exp(bias · 6 · (place − ½))).
  Right = alike, left = apart. Barlowgen's own use of Barlow's measure. Saved in presets and
  sessions; older ones load 0. Not in the morph.

- New slider **cycles per metre** (GLOBAL, `P.metreCycles` 1–4, default 1): each metre of a list
  plays that many cycles before the next takes over, in every voice and the percussion
  (`S.turns` in `metreTick()`, `perc.turns` in the percussion clock, `metreCycles()` rounds the
  value). Saved in presets and sessions; older ones load 1. Not in the morph.

- iPad app: "Keep playing in the background" is on by default and its section is called
  "Built-in sounds" (no longer an experiment). A choice already made on a device is kept.

- iPad app: with the switch "Keep playing in the background" on, the built-in sounds were heard
  in the background on an iPad (media element plus the resume every second). Off by default.

- iPad app, background-audio experiment: on a device the media element kept playing
  (`bg=playing`) while iOS interrupted the audio context behind it. With the experiment on, the
  watchdog now calls `AC.resume()` every second while the page is hidden; the diagnostics show
  the answer (`resume N: state` or `resume N refused: …`).

- iPad app: the switch "Keep playing in the background" takes effect at once. It reloads the
  page with the setting (`WebView.reloadWithSettings()`, scripts rebuilt by `WebView.addScripts`)
  where it used to wait for the next start of the app; a try on the iPad had run with it off
  (`bg=off` in the diagnostics).

- Metric coherence: the line "Coherence with voice 1" is always there under the diagrams of
  voices 2–4 and the percussion's own metre; where it cannot be computed it says so with a dash
  (it used to vanish, which happened whenever voice 1 played a fission metre). Against a fission
  metre it is computed now: the fission pulses are split further in 2 or 3 (as 2+1) to reach the
  common pulse (`sortedFission(tree, sub)`; Barlowgen's own, not in Barlow's text).
- iPad app diagnostics: the audio line shows `bg=off`, `bg=playing`, `bg=paused` or
  `bg=no element (reason)` for the background-audio experiment.

- Additive metres by fission, Barlow's second method: brackets choose the splits, `2+(3+2)` = seven
  as 2 + 5, `3+(2+2)` as 3 + 4, `(2+2)+3` as 4 + 3. Stored as a nested list ([2, [3, 2]]),
  ranked by `sortedFission()`; `parseGroups()` reads the brackets (every split in two, groups of
  2 and 3; a fission metre has no levels above or below it, else the entry is refused).
  `isFission()`, `stratFlat()`. The diagram draws one line for each round of splits; three rows
  in the pick-list. Without brackets `3+2+2` is truncation as before. His printed 2+(3+2) is in
  the smoke test. Metric coherence shows nothing where a fission metre would need subdividing.

- Score: a row "drives voice 1 2 3 4" above the lanes (`#sc-voices`, `.sc-vbtn`,
  `scoreAuto.voices`, [0] = voice 1). The lanes metricity, tonality, density, tonic shift,
  swing, rest cluster and drift rate set the same parameter in every voice lit there (and on);
  tempo and morph belong to the whole piece; gate min, gate max and velocity max stay voice
  1's. Saved in sessions as `scoreVoices`; older sessions drive voice 1 only.

- iPad app: "Bluetooth MIDI devices…" under MIDI devices in the Instruments panel opens iOS's
  own pairing screen (`BluetoothMIDIView`, a `CABTMIDICentralViewController`). A paired device
  joins the list of MIDI devices. `NSBluetoothAlwaysUsageDescription` added in `project.yml`:
  run `xcodegen` after pulling. Opens in the simulator; pairing not yet tried on a device.

- iPad app, experiment: a switch "Keep playing in the background" under "Built-in sounds" in the
  Instruments panel (`MIDIEngine.backgroundAudio`, read when the app starts). With it on the app
  sets `window.BARLOWGEN_BG_AUDIO` and `initAudio()` sends the sound through an `<audio>` element
  fed by a MediaStream (`bgAudioEl`) instead of the context's own output; iOS stops the latter in
  the background and may let the former play on. Off by default. Whether it works is not known
  until it is tried on a device.

- Fix (iPad app): after Stop, a visit to another app and Start, one note played and nothing
  more. The audio context came back saying "running" with its clock standing still, and the
  scheduler waited on that clock. A watchdog in `initAudio()` (app only, twice a second) now
  checks the clock itself: `acStalled` puts the scheduler on the free clock
  (`audioClockGone()`), a suspend/resume pair is tried every 3 s, and `audioClockBack()` moves
  the timing back when the clock runs. It also catches a missed state change. The app makes
  the audio session active and starts its engine again when it comes to the front. Reproduced
  and fixed with a frozen clock in the headless test; not yet confirmed on a device.

- Metric coherence: the text under the strat diagram of voices 2–4, and of the percussion when
  it has a metre of its own, ends with "Coherence with voice 1: 0.246" — Barlow's measure of how
  alike two metres feel when they run together (`metricCoherence(a, b)`; the two metres in play,
  subdivided to their common pulse on the shared beat). ∞ for two pulses against the same two;
  0 where his formula has no value; nothing shown when the common period is too long. Rotation
  is not counted. The smoke test checks his printed 0.46382 and 0.24638.

- Fix: synnefism was ignored in voice 1 while its phrase loop was on (the loop's picks read
  `state.synnefism`, which voice 1 does not have; they now fall back to `P.synnefism`).
- iPad app: the audition keys under a plugin's screen follow every finger, so several keys
  held together play a chord (`MultiTouchPad`, a UIView with multiple touch, in
  `RoutingView.swift`; `AuditionKeyboard.sounding` is now a set). Builds and runs in the
  simulator; chords not yet tried on a device.

- Evolve walks every playing voice, not only voice 1: in `evolveTick()` the parameters of
  `EVO_WALK` that a voice has (all but droneLevel) wander around that voice's own settings;
  the home of each is `evoHome['v2-gate']` …, keyed by the slider's id, so a slider moved by
  hand moves its home. A voice that is off stands still. A voice that evolve lets in wanders
  around the density and metricity it entered with. Fix: evolve's metre message and its
  "same metre?" test read additive metres with `stratText()`.

- LFOs, step sequences and drift keep running while the page is hidden (another tab, the iPad
  app in the background): `scheduler()` calls `tickModulators()` itself when `frame()` has not
  run for 250 ms (`modLast`). Only while playing, and as coarse as the timer: inside the app in
  the background notes are scheduled up to 2.5 s ahead, so a change lands that much later.

- Metre glide (GLOBAL, `P.metreGlide` 0–1, slider `metreGlide`): when a voice or the percussion
  changes metre (a list of metres or the metre slider), the strength of each pulse runs from the
  old metre's to the new one's over the first n = round(glide × pulses) pulses of the new metre,
  nr = old + (new − old) · t / n (`glideStart(G, from, i, Q)`, `glideNr(G, nr)`, `G.glide` on a
  voice's state or on `perc`). After Barlow's metric modulation; the pulse speed may change at the
  switch, which his does not. 0 = switch at once (older presets). Stored in presets and sessions,
  follows morph, has the slider menu. No glide at the start of play.

- iPad app: **MIDI in from a connected keyboard.** `MIDIEngine` opens an input
  port and listens to every MIDI source with hardware behind it
  (`refreshKeyboards()`, also when one is connected or removed). What is played
  (`receive()`: notes, pedal, pitch bend and other channel messages) is moved
  to the MIDI channel of the slot chosen under "MIDI keyboard" in the
  Instruments panel (`keyboardSlot`, kept between launches, Primary voice at
  first) and played by that slot's AUv3 instrument. Nothing is sent on to
  devices or other apps, and other apps' virtual outputs are not listened to.
  Built for the simulator and launched there; not yet tried with a keyboard.

- **A list of metres in every voice.** A stratification field takes several
  metres with commas between them (`3 2, 5 2, 3+2+2`, up to 8); they play in
  turn, one cycle each, on a shared beat. `o.strat` stays the first metre,
  `o.stratSeq` holds the rest (o = `P` or a voice's params); `metreTick()` runs
  before each pulse in `scheduler()` and `S.li` / `S.strat` are the metre in
  play, which `rebuildState()` / `rebuildVoiceState()` build from
  (`metreInPlay()`). New slider **metre** under the field (`stratPick`,
  `{v}-stratPick`; shown when there is a list): 0 = in turn, n = stay on metre
  n from the next beat; it has the LFO and MIDI learn menu, so a step
  sequencer can jump between metres. The diagram and the status bar show the
  metre in play ("2 of 3:"), the pick-list's `+` appends a metre in every
  field, presets and sessions store the list (older ones: one metre), and a
  randomizer gives one metre.

- **Additive metres.** "3+2+2" in a stratification field is now a bar of seven
  with unequal groups (it used to be read as 3 × 2 × 2). `parseStrat` stores
  the level as the list [3, 2, 2]; `sortedAdditive()` ranks the pulses by
  Barlow's truncation (*Bus Journey to Parametron*): the metre groups × 3 with
  the added third strokes dropped, so 3+2+2 = 6 0 3 4 1 5 2 and 2+3 = 4 0 3 1 2,
  as printed. Works in every voice and in the percussion (also in its list).
  Groups of 2 and 3 only; anything else is refused. Barlowgen's own: four or
  more groups rank by their prime factors, and the level may have others above
  and below ("3+2+2 2"). The diagram draws the unequal groups, the pick-list
  has six additive rows, and the smoke test checks three printed orders.
  `stratQ()`, `stratSize()`, `stratText()` replace the hand-written products
  and joins.

- Randomizers set **coordination**: `randomCoord()` gives 0 half the time, else
  0.3–1.2, from `randomizeHarmony()` (voice 1) and `randomMelodyOf()` (every
  voice). Evolve still leaves it alone.

- iPad app: **MIDI to connected devices.** `MIDIEngine` opens an output port and
  sends every message also to the MIDI destinations switched on in the
  Instruments panel (new section "MIDI devices"): keyboards, synths and
  interfaces connected by USB or Bluetooth, and the MIDI inputs of other apps.
  `refreshDevices()` lists them (also when one is connected or removed),
  `setDevice(id, enabled:)` switches one and sends all-notes-off when it goes
  off; the choice is kept by CoreMIDI unique id (`barlowgen.midi.devices`). A
  connected device is on when first seen, another app's input off. The virtual
  output and the AUv3 instruments work as before. Confirmed on an iPad with a
  digital piano connected by USB.

- **Coordination** now runs 0–2 (it was 0–1; at 1 the difference was found too
  small by ear). 0–1 is unchanged: at 1 Barlow's c' = c · nr. Above 1
  (Barlowgen's, not his) the contrast is exaggerated in `firePulse()`:
  `ton *= (1 + 4x) · nr^(1 + 2x)`, x = coord − 1, so at 2 the stronger half of
  the pulses gets more tonal strength than the slider gives (five times on the
  strongest) and the weaker half almost none. Measured at tonality 0.9 in
  2×2×2, major: share of tonic notes on the strongest / weakest pulse 42 % / 16 %
  at 1 and 71 % / 19 % at 2.

- **Coordination** slider in every voice, under tonality (`coord`, `v2-coord` …;
  `P.coord` / `params.coord`, 0–1, in `VOICE_OWN` and `VOICE_TIMING`). Barlow's
  inter-temporal coordination: strong pulses get the notes most harmonic with
  the tonic, weak pulses freer ones. In `firePulse()`:
  `ton *= 1 − coord · (1 − nr)`, so coord 1 is his c' = c · (n − r)/(n − 1)
  [Bus Journey to Parametron, p. 80 of the PDF] and 0 changes nothing (older
  presets load as 0). Checked against his printed example, c = 0.4 in 6/8:
  0.40 0.00 0.16 0.32 0.08 0.24. His part is the scaling of the tonal strength by
  the pulse; the pitch curve it scales is Barlowgen's (`weightedPick`), and the
  amount slider between 0 and 1 is an adaptation. Randomizers and evolve leave
  it alone.

- Docs: `.claude/skills/barlow/references/barlowgen-map.md` covers the
  percussion's change of metre, its list of metres and the metre slider: four
  new rows under "Different", notes under "Not implemented" (additive metres,
  modulation), and the list and slider named as Barlowgen's own.

- **Percussion: metre slider** (`percPick`, `P.percPick`) under the stratification
  field. 0 = the metres of the list in turn; n = stay on metre n, taken up on the
  next beat (`scheduler()`). Its max follows the length of the list
  (`syncPercPick()`, label "in turn" or "2 · 3 2"). It is in `MENU_IDS`, so an
  LFO or the step sequencer can jump between the metres and a MIDI CC can pick
  one. Absent in older presets and sessions = 0; morph switches it with
  `percStrat`.

- **Percussion: a list of metres.** The stratification field on the Master tab
  takes several metres with commas between them (`5 2, 3 2, 7`; also `;` `|` `/`),
  up to 8, each at most 64 pulses; they are played in turn, one cycle each.
  `P.percStrat` stays the first metre and the new `P.percSeq` holds the further
  ones (absent in older presets and sessions = none), so older versions read the
  first metre. `percMetres()`, `percText()`, `percParse()`; `perc.list` /
  `perc.li` = the metres and the one in play, `percSet(i)` switches, the
  scheduler moves on when a cycle ends. The diagram shows the metre in play and
  "2 of 3:"; each row of the pick-list has a **+** button that adds the metre to
  the list (a tap on the row still replaces the field). Morph switches the list
  with `percStrat` at the midpoint.
- Fix: at the start of play the percussion with its own metre now starts on the
  downbeat with voice 1 (it used to wait for voice 1's next cycle).
- Fix: **metres with 5, 7, 11 or a larger prime** now rank their pulses as Clarence
  Barlow does: 5 = 4 0 3 1 2 (was 4 0 1 2 3), 7 = 6 0 4 2 5 1 3 (was 6 0 1 2 3 4 5).
  `singleOrder()` builds a prime from the metre with one pulse fewer, and
  `revOrder()` is derived from it. Presets and sessions in such metres sound
  different: other pulses are strong. Metres of 2 and 3 are unchanged, and so are
  4, 6, 8 … typed as one number (he has no ranking for those; write 2 2 for 4).
  The smoke test now checks a few of Barlow's printed values.

- **Barlow skill** (documentation only, the instrument is unchanged):
  `.claude/skills/barlow/` collects Clarence Barlow's methods from 16 of his
  texts on clarlow.org, with page references: harmony, metre, Autobusk, other
  techniques, works and sources. `references/barlowgen-map.md` lists what
  Barlowgen does the same way, differently or not at all.

- Fix: the slider menu (MIDI learn, LFO) did not open on eleven sliders of the
  Master tab and voice 1 that have no `data-param`: evolve, the five percussion
  sliders (metricity, density, drum, block, shaker), jivari, octave, ambitus,
  voice 1's level and FM depth. `MENU_IDS` lists them and is part of `MENU_SEL`;
  `lfoField('sl-fmDepth-primary')` = `['v1', 'fmDepth']`.

- Fix: changing the **percussion stratification** while playing left a silence of
  up to a whole cycle of voice 1 (the percussion's clock was reset and waited for
  voice 1's next downbeat). Now the old metre finishes its beat and the new one
  starts on the next: `rebuildPerc()` puts the new metre in `perc.pend`,
  `scheduler()` swaps it in when `perc.pIdx % perc.inner === 0`. Going from an
  empty field to an own metre, the clock joins on voice 1's next beat
  (`perc.rideUntil`; `firePulse()` keeps striking until then).

- **Percussion stratification** (Master tab) gets the diagram and the pick-list
  the voices have: `perc-strat-viz`, `perc-strat-viz-txt`, `perc-strat-pick`,
  `perc-strat-list`; `stratId('perc', 'strat')` = the existing `percStrat` field.
  New entry in `STRAT_VIEWS` (`v: 'perc'`): shows `P.percStrat`, or voice 1's
  strat with the prefix "same as voice 1:" (`view.pre()`) while the field is
  empty; the lit pulse follows the percussion's own clock (`perc.pIdx` /
  `perc.pTime`) or voice 1's (`stratHeadV1`), and is off while `percLevel` is 0.
  The list has one more row at the top, "same as the rhythm of voice 1", which
  empties the field.

- Randomizers set the new controls of voices 2 to 4: `randomMelodyOf()` gives
  **rotation** (30% of the time, in steps of 0.05, else 0) and **tonic shift**
  (20% of the time, −3 to +3 semitones, else 0), as voice 1's randomizers do;
  `randomTimingOf()` gives **echo prob** (half the time, up to 0.4, else 0). So
  the voice ⚄, the TIMING ⚄ (echo prob only) and the master ⚄ cover them.

- Voices 2 to 4 get their own **echo prob**, **rotation**, **tonic shift** and
  **phrase loop**, which only voice 1 had. Sliders `v2-echoProbability`,
  `v2-rotation`, `v2-tonicShift` and checkbox `v2-loop` (and v3, v4) in the voice
  template; params `echoProbability`, `rotation`, `tonicShift` (`VOICE_OWN`).
  `firePulse()` reads the phrase loop from `S.loop` (voice 1: `phraseLoop`).
  Presets and sessions saved before this load the three as 0. The phrase loop is
  not saved, as for voice 1. The randomizers leave the new controls alone.

- The dot in a voice's tab dims when the voice is switched off (voice 1: when its
  audio is muted). `voiceDotSync(n, off)` sets the tab dot and the status bar's mute
  dot together. Fix: the mute dots of voices that start switched off were bright at
  load; they are now dimmed from the start.

- Fix: over MIDI, a pitch struck again while it still sounded was cut short by the
  earlier note's note-off (common with gate above 1, hold, and voices sharing a
  channel). Note-offs now wait in `midiOffs` until they are due (`midiFlushOffs()`,
  from `scheduler()` and on stop); a repeated pitch releases the old note 2 ms before
  the new one and takes over the key.

- Gate goes up to 3 in every voice (sliders `gate` and `v2-gate` … `v4-gate`,
  were 0.05–1). The length formula is unchanged, `pulseDur * gate * (1.4 + 1.2
  * nr)`, so gate 3 gives notes of 4.2 to 7.8 pulses. The randomizers and
  evolve still stay at 1 or below. Voice 1's gate slider has a help text.

- Docs: new `screenshot.png` (four voices, keyboard overlay, tab 4 of the
  M · 1 · 2 · 3 · 4 strip open).

- A fourth voice (step 4 of 4). One more entry in `VOICE_DEFS`: stratification
  `3 2`, MIDI channel 4, innermost ring at 32% radius, hue offset +180°, blue
  on the keyboard overlay; off until enabled. Its panel (`v4-…` ids, sections
  `voice4`, `timing4`, `chords4`), mute dot, gain, stratification diagram, LFO
  and MIDI learn menu come from the template and the loops of steps 1–3.
- The tab strip reads M · 1 · 2 · 3 · 4, each voice with a dot in its colour
  (`.vtab-dot`); the tabs of voice 2 and up are built by `buildVoicePanels()`.
- A preset or session saved before a voice existed switches that voice off:
  `applyState()` and `loadSession()` treat a missing `v4` in a snapshot that
  stores voices as "silent", and keep its settings. `null` (a recall lock)
  still means "leave as it is". `liveIsUnsaved()` marks the preset unsaved
  when such a voice is switched on.
- iPad app: a fourth instrument slot, "Voice 4" on MIDI channel 4
  (`MIDIEngine.slots`).

- More than three voices, step 3 of 4: what is drawn per voice comes from
  `VOICE_DEFS`. Each entry now holds `ring` (radius as a fraction of
  `ringR()`), `ringName`, `hueOff` and `kb` (keyboard glow `[h, s, l]`);
  `VOICE_RING_SCALES`, `VOICE_HUE_OFFSETS` and `VOICE_KB_COLORS` are derived
  from it (`[0]` = voice 1) and replace the three-item lists in the ring
  drawing, the note flashes and `initKeyboard()`. `buildVoicePanels()` also
  builds the mute dots of voice 2 and up and the ring text and dot colour of
  each panel. Nothing looks or sounds different.

- More than three voices, step 2 of 4: the panels of voice 2 and 3 come from
  one template. `<template id="voice-tpl">` holds a voice panel with `{v}`
  (key, `v2`), `{n}` (number), `{i}` (place in `voiceExts`), `{p}` (tab),
  `{hue}`, `{ring}` and `{strat}`; `VOICE_DEFS` lists the voices after the
  first and `buildVoicePanels()`, the first thing the script does, builds a
  panel for each. `voiceExts` is built from `VOICE_DEFS` too. The DOM after
  load is the same as before; ids, presets and sessions are unchanged.

- More than three voices, step 1 of 4: the code no longer names voice 2 and 3
  by their place. `voiceKey(i)` gives a voice's key (`'v2'`, `'v3'`) in presets
  and sessions and the prefix of its element ids; `captureState()`,
  `applyState()`, `stripLocked()`, `applyMorphBetween()`, `liveIsUnsaved()`,
  sessions, `syncVoiceUI()`, the control wiring, `STRAT_VIEWS`, the rings and
  the randomizers loop over `voiceExts`. `voiceGains[]` replaces `v1Gain` /
  `v2Gain` / `v3Gain`, `randomizeVoice(vi)` replaces `randomizeVoice2()` /
  `randomizeVoice3()`, and the LFO and menu keys accept any voice number. No
  change in sound or layout; there are still two entries in `voiceExts` and
  the panels of voice 2 and 3 are still written out by hand.

- Voice 2 and 3 have their own rest cluster, complexity, synnefism and
  velocity depth (sliders `v2-restCluster` … `v3-velocityDepth`; listed in
  `VOICE_TIMING`). They used to follow voice 1's values (`VOICE_SHARED`):
  `voiceFill()` and `applyMorphBetween()` give a preset without the voice's
  own value voice 1's, so older presets sound as before. `playNote()` /
  `playNoteMidi()` take the voice's velocity depth for the MIDI velocity.
  Set by the voice randomizers. Evolve and the score's rest-cluster lane now
  reach voice 1 only for these.
- Stratification diagram and pick-list for voice 2 and 3 (`v2-strat-viz`,
  `v2-strat-pick`, `v2-strat-list` … ; `STRAT_VIEWS`, `stratId()`,
  `stratListToggle(v)`). The lit pulse follows each voice's own clock and is
  off while the voice is disabled. `#strat-pick` / `#strat-list` styles became
  the classes `.strat-pick` / `.strat-list`.
- MIDI learn mappings are kept between launches: `ccMap` is loaded from and
  saved to localStorage (`barlowgen_cc`, `ccSave()`), a setup choice like the
  MIDI tuning, not part of presets or sessions. Kept mappings start in soft
  pickup (`midiPickup`), since the faders' positions are unknown. Learning a
  slider again replaces its old CC.
- Randomizers cover the newer controls. `randomChordsOf(o)` (chords 0.2–0.8
  or off, 1–3 notes, open or triad, strum 0–0.6 or off), `randomMelodyOf(o)`
  (stepwise 0.2–0.9 or off, hold 0–0.5 or off), `randomTimingOf(vp)` (gate
  0.4–1, jitter 0–0.3, swing 0–0.5, drift), each group off about half the
  time. Used by the master randomizer, the harmony / expression randomizers
  (stepwise / hold) and the voice 2 and 3 randomizers. The CHORDS and TIMING
  sections have their own ⚄ (`randomizeChords(vi)`, `randomizeTiming(vi)`).
- Panel sections: the controls added lately have their own collapsible,
  detachable sections. Voice 1: CHORDS (`hdr-chords`: chords, chord notes,
  chord type, strum) between HARMONY and TIMBRE. Voice 2 and 3: TIMING
  (`hdr-timing2/3`: gate, jitter, swing, hold, drift rate, drift depth) and
  CHORDS (`hdr-chords2/3`) under the main voice section. Layout only: rows
  moved in the markup, no id or parameter changed.
- Voice 2 and 3 have their own gate, jitter, swing, drift rate and drift
  depth (`VOICE_TIMING`; sliders `v2-gate` … `v3-driftDepth` under density).
  Before: jitter was voice 1's for every voice, swing and drift were voice 1
  only, and gate was a parameter without a slider. `firePulse()` reads
  `S.jitter` / `S.swing` for voice 2 and 3; `tickModulators()` gives each
  voice its own drift wave (`ve.driftPhase` → `state.driftBias`).
  `voiceFill()` loads older presets and sessions with voice 1's jitter, no
  swing and no drift, so they sound as before. Stored in presets and
  sessions, morphs, LFO / MIDI learn menu. Still shared with voice 1:
  rest cluster, complexity, synnefism, velocity depth; voice 1 only: echo
  prob, phrase loop, rotation, tonic shift.
- Strum: a slider in each voice under chord type (`P.strum` / `params.strum`,
  0–1). The notes of a chord, the melody note included, are struck one after
  another: gap = strum × 80 ms, never more than 0.8 × pulseDur / chord notes,
  so the strum fits inside one pulse. Lowest note first when nr ≥ 0.5, highest
  first on weaker pulses. 0 = all together, as before. The gaps go out over
  MIDI too. Stored in presets and sessions, morphs, LFO / MIDI learn menu;
  older presets load it as 0.
- Chords, type: a "chord type" list in each voice, open | triad
  (`P.chordType` / `params.chordType`, default open = as before).
  `triadNotes(note, arr, size)` stacks thirds in the scale on the melody note
  (third, fifth, seventh), starting from the note an octave below so the chord
  lies under the melody: A → C♯ E G♯ in A major. Each step takes the scale
  note 2.5–5.5 semitones up, a third before any other; in five-note scales
  some steps are fourths and a chord may have fewer notes. Stored in presets
  and sessions, switches at the midpoint of a morph; older presets load open.
- LFOs and step sequencers are stored in presets and sessions.
  `captureState()` adds `lfo` (`lfoCapture()`: each slot's rate, shape, lo,
  hi, sync, steps, count, glide, chance and base; not its phase).
  `applyState()` and `loadSession()` call `lfoRestore(map)`, which removes
  slots the preset lacks, installs its own and keeps the phase of a slot that
  stays. A preset or session saved before this has no `lfo` and leaves the
  running LFOs alone. Recall locks: `lfoLocked(key)` (tempo → bpm, levels →
  the level sliders, voices → every voice 2 and 3 slider), applied in
  `stripLocked()` and `lfoRestore()`; a session load ignores the locks. With a
  preset fade the LFOs change at the start and the values fade. Unsaved mark:
  a slider an LFO is moving no longer counts (`lfoField(key)`), a different
  set of LFOs does (`lfoSig()`). Morphing between A and B does not touch LFOs.
- Chords, level: chord notes were too loud on handpan (heard on the iPad).
  On karplus, fm and the modal instruments they played at the melody note's
  full level, so a four-note chord measured about 6 dB above a single note.
  `soundNote()` now takes `level`, which scales velocity and amplitude on
  every instrument and the MIDI velocity; a chord note plays at
  0.55 / √(notes in the chord). Measured: a chord is 1–2 dB above a single
  note on handpan, piano, karplus, fm and triangle.
- Chords: two new sliders in each voice (HARMONY in voice 1, under hold in
  voice 2 and 3). `chord` 0–1 = how often a melody note brings a chord; the
  chance is `chord × nr`, so strong pulses get them first. `chordSize` 1–3 =
  notes added. `chordNotes(note, arr, size)` takes scale notes of other pitch
  classes within 16 semitones, one at a time, by the summed Barlow harmonicity
  of the real interval to the melody note and to the notes already taken; no
  two lie closer than a minor third. The result is open chords of fifths and
  fourths (A → D E B in A major), not triads. Over MIDI in pitch-bend
  mode they are sent without bend (the channel's bend belongs to the melody
  note); MPE and off are unaffected. The instrument dispatch moved from
  `firePulse()` into `soundNote()`. Stored in presets and sessions, morphs
  (size switches at the midpoint), LFO / MIDI learn menu; older presets load
  chords as 0.
- Hold: a new slider in each voice (RHYTHM in voice 1, under stepwise in
  voice 2 and 3). `P.hold` / `params.hold`, 0–1 = the chance that a struck
  note lasts 1–4 more pulses (short holds likelier; `S.holdLeft` counts them
  down in `firePulse()`), during which the voice strikes nothing and no rest
  is counted. A hold never crosses the loop's first pulse. Measured: mean
  note length 1.6 pulses at 0, about 3 at 1. Stored in presets and sessions,
  morphs, has the LFO / MIDI learn menu; older presets load it as 0.
- Stepwise: a new slider in each voice (HARMONY in voice 1, beside tonality
  in voice 2 and 3). `P.stepwise` / `params.stepwise`, 0–1. `weightedPick()`
  multiplies each note's weight by exp(−d · stepwise · 0.8), d = semitones
  from the voice's last note (the same note counts as d = 4, so steps come
  before repeats). 0 = as before. Measured on the default scale: leaps larger
  than a major third fall from about 85% of the moves to under 10%. Stored in
  presets and sessions, morphs, and has the LFO / MIDI learn menu; presets
  saved before it load it as 0.
- Scale lock: a "same scale and tonic in all voices" lock on the MASTER tab
  (the same lock as the small padlock beside each scale and tonic field).
  Fixed: the lock was broken by the randomizers, which gave each voice its
  own scale again; it now holds through randomizing, presets and morphs.
- Step sequencer: the step last touched is outlined and shown under the row
  as "step 3/8" with its value in the slider's own units (e.g. 90 bpm). The
  value can be typed, and ◂ ▸ move to the neighbouring step.
- The MASTER tab is the one open at start (was VOICE 1).
- Visual score: the SCORE section shows a drawn lane per parameter instead of
  twelve text fields. Tap a lane to open it; tap adds a point, drag moves it,
  a long press or right-click removes it. Each lane has its own range (tempo
  30–220, tonic shift ±12, ...), a playhead crosses the lanes while the score
  runs and edits are heard at once. The text form is behind the "text" button
  and is still what sessions store; a "length" field sets the time shown.
- Panel tabs are now MASTER · VOICE 1 · VOICE 2 · VOICE 3. MASTER holds what
  belongs to the whole piece: Global (tempo, master volume, evolve, stereo
  width), Percussion, Drone and Echo. VOICE 1 (was PRIMARY) keeps its own
  rhythm, harmony and timbre. Layout only: no parameter, preset or sound
  changed.
- Stratification pick-list: the ▾ button beside the primary voice's
  stratification field opens 18 common stratifications, each with its pulse
  count, a plain description and a small diagram. Choosing one applies it.
- Stratification diagram under the primary voice's stratification field: one
  bar per pulse (height = indispensability), lines for the grouping at each
  level, a one-line description, a preview while typing and the playing pulse
  lit.
- Step sequencer on a slider (after ImWeb's step sequencer): in the slider menu,
  the shape "Step sequencer (draw)" shows a row of 2–16 bars to draw with the
  mouse or a finger. The slider steps through the row once per LFO cycle, so
  Rate, Sync, Min and Max apply as for an LFO; Glide slides between steps;
  Chance is how likely each step is to sound (a step that misses holds the
  value before it). The
  row can be redrawn while it plays, and the playing step is highlighted.
- MIDI learn and LFO on Voice 2 and 3: every slider there now has the slider
  menu (right-click, or long press on touch). A mapped CC or an LFO moves the
  slider itself, so the voice's own handler applies the value. Also fixes MIDI
  CC range on the primary karplus sliders (their range was read as 0–1).
- LFO sync (after ImWeb's beat sync): "Sync to the loop" in the slider menu locks
  an LFO to the primary voice, one LFO cycle per 1/4, 1/2, 1, 2, 4, 8 or 16
  loops, in phase with the downbeat and following tempo changes. Rate is greyed
  out while synced. On the tempo slider itself a synced LFO runs in even time.
- LFO range and shape (after ImWeb's ctrlMin/ctrlMax and LFO shapes): Min and
  Max replace Depth, so the sweep is set in the slider's own units and no longer
  clips at the end of the slider; six shapes (sine, triangle, sawtooth, ramp
  down, square, sample + hold). Moving the slider by hand shifts the range.
- LFO on a slider now drives the parameter itself, so the slider moves and all
  27 primary-voice sliders respond (before, only 14 did, and nothing was shown).
  Rate is 0.2–50 s per cycle with a readout; depth is a share of the slider's
  range; the slider's name turns blue while an LFO runs; Clear returns to the
  centre. (After ImWeb, where a controller drives the parameter value.)
- Touch: a long press (550 ms) on a slider's name, or on the slider without
  moving it, opens the MIDI learn / LFO menu that right-click opens with a
  mouse. The menu appears above the finger, has finger-sized rows, and shows
  the slider's tooltip text when it has one (`#ctx-tip`). Text fields and
  dropdowns are 37–39 px high on touch screens; the morph time field and its
  buttons match the fade field.
- Docs: new `screenshot.png` (three voices, keyboard overlay, current panel);
  README points to the live site and no longer says "no mobile support" — it
  describes the touch interface and the iPad app in `ios/`.
- Touch screens (`pointer: coarse`): finger-sized targets. Status bar 46 px
  with 36 px buttons; AUDIO and the three mute dots 36 px high; voice tabs
  42 px; section headers 42 px with ⓘ, ⚄ and ⤢ each 36 × 36; lock buttons,
  inline randomizers and the float's close button padded out. Sliders keep
  their 1 px line but are touchable 14 px above and below it, with a 22 px
  thumb. Preset slots that have a name show it under the number
  (`.pnum` / `.pname`, slot grows up to 92 px wide). Nothing changes with a
  mouse.
- Smoke test runs on GitHub: `.github/workflows/smoke.yml` runs
  `test/smoke.js` on every pull request and on each push to main.
- iPad app, playing in the background, second approach (confirmed on an iPad):
  the web view asks not to be suspended off screen
  (`inactiveSchedulingPolicy = .none`, iOS 17+). Inside the app the scheduler
  runs on `clockNow()`, which continues from `performance.now()` while the
  audio context is stopped (`clockFree`), so MIDI out keeps its timing;
  `audioIdle()` skips the built-in sounds meanwhile, and `shiftClocks()` moves
  the voices back onto the audio clock when it returns. Hidden, the scheduler
  looks 2.5 s ahead. `playNoteMidi()` is the MIDI half of `playNote()`. The
  Instruments panel reports each stay in the background (app ticks, MIDI
  messages). In a browser nothing changes: `clockFree` stays false.
- iPad app remembers its instruments: `MIDIEngine.load()` stores the chosen
  component (type, subtype, manufacturer) per slot in UserDefaults;
  `saveStates()` writes each plugin's `fullState` to Application Support when
  its screen closes and when the app leaves the foreground; `restoreSlots()`
  runs after every scan, since other apps' instruments register after launch.
  Choosing an instrument in the panel starts from its default sound.
- iPad app: the plugin's screen is a full-screen cover with a two-octave
  strip of keys (`AuditionKeyboard`) to hear a sound before choosing it; the
  `inter-app-audio` entitlement makes other apps' instruments visible.
- Coming back from a pause: `scheduler()` rejoins the clock when voice 1's
  `pTime` is more than 0.2 s behind (voices 2, 3 and percussion already did),
  and `wakeAudio()` follows a failed `resume()` with a suspend/resume pair and
  also runs on focus and on any touch. Debug builds of the iPad app print the
  page's audio state and the app's audio session to the Xcode console
  (`[barlowgen] …`, `WebMIDIBridge.diagnostics`).
- iPad app, playing in the background (tried on an iPad: still stops): the
  app's Web MIDI script sets `window.BARLOWGEN_NATIVE`; with that flag
  `initAudio()` adds a constant at 1e-5 straight to the destination, so the
  output is never digital silence. `MIDIEngine.start()` keeps its
  `AVAudioEngine` running under a `.playback` + `.mixWithOthers` session and
  restarts it after an interruption. (A `playback` session set from the page
  was tried first and removed: it silenced other apps.) `firePulse()` no longer
  queues visual events (`vQueue`) while the page is hidden.
- Audio wakes up after an interruption: `wakeAudio()` resumes the context from
  any state that is not running (iOS leaves it `interrupted` after another app
  has had the audio). Called from `startEngine()` and when the page becomes
  visible again. `midi.perfOffset` is measured again on each `statechange` to
  running, so MIDI timing stays right after a pause.
- A control grabbed during a preset fade wins: the fade works on private
  copies (`fadeSnaps`), and `releaseFromFade(scope, key)` removes a parameter
  from them when its slider or dropdown is used, or a mapped MIDI controller
  moves it. The rest of the fade continues, and the grabbed value is not
  overwritten when the fade lands. Stored presets are untouched.
- MIDI soft pickup: after a recall, a mapped controller is ignored until it
  comes within 4 % of the parameter's current value (`midiPickup`), so
  touching a hardware fader does not make the sound jump.
- Recall locks: "preset recall keeps" in SESSION, with tempo, levels (volume
  and the three voice levels) and voices 2 + 3. `stripLocked(snap)` returns a
  copy of a preset without the locked groups, and every preset path uses it:
  `loadPreset()` (snap and fade), `applyMorph()` and `liveIsUnsaved()`.
  Session files still restore everything. Kept in localStorage
  (`barlowgen_keep`); stored presets are not modified.
- Unsaved mark: a small dot on the active preset slot (`.pslot.unsaved`) when
  the live sound differs from that preset. `liveIsUnsaved()` compares
  `captureState()` with the stored data by value, only on keys the preset
  has, every 400 ms (`updateUnsavedMark()`); no "edited" flag. Not shown
  during a preset fade.
- Preset fade, after the states in ImWeb: a `fade` time (seconds) in the state
  bar. With a time set, `loadPreset()` glides from the live state
  (`captureState()` at the moment of the click) to the preset through
  `startPresetFade()`: smoothstep curve, numbers interpolate, scale / tonic /
  instrument switch at the midpoint, the primary stratification at the end,
  and the fade lands exactly on the preset with `applyState()`. Recalling
  another preset mid-fade starts a new fade from the live values. The time is
  kept in localStorage (`barlowgen_fade`), not in presets. `applyMorph()` now
  delegates to `applyMorphBetween(a, b, t)`, shared by the A/B fader and the
  fade. Loading a preset also resets evolve's home values.
- Tabla kit: `kit` in PERCUSSION, `basic` (drum, block, shaker; default) or
  `tabla` (`P.percKit`). `playPerc()` hands over to `playTabla(nr, isTop, t,
  level)`. Strongest pulse: "dha", the bayan (pitch rising about a fifth
  after the stroke, with an octave partial and a soft click) together with a
  bright dayan stroke. Strong pulses: the dayan, "na" (nr >= 0.75, bright) or
  "tin" (softer, more fundamental), five nearly harmonic partials on Sa
  (the tonic, placed between 250 and 500 Hz, so it follows tonic and tonic
  shift). Weak pulses: "te", a dry closed stroke. The three level sliders
  keep their parameters and are renamed `bayan`, `dayan`, `closed` while the
  tabla kit is chosen (`syncPercKitUI()`). Saved in presets, morphs and
  sessions.

- Percussion made audible: the shaker was a 45 ms burst of noise above 6 kHz
  at a peak of about 0.05, and the drum a sine sweep from 130 to 48 Hz that
  tablet and phone speakers cannot reproduce. Shaker: highpass 3.8 kHz, 100 ms
  with a soft attack, about five times the peak. Drum: sweep 190 to 62 Hz plus
  a triangle an octave up and a short click. Block peak roughly doubled.
  Default `percMetricity` 0.5 → 0.3 so weak pulses (the shaker) are struck
  more often.

- Percussion section: the `percussion` slider moved out of RHYTHM into its own
  PERCUSSION section (`hdr-perc` / `body-perc`, detachable) between RHYTHM and
  HARMONY. New controls: `stratification` (`P.percStrat`, empty = follow the
  rhythm section), `metricity` (`P.percMetricity`), `density` (`P.percDensity`)
  and a level each for `drum`, `block` and `shaker` (`P.percDrum`,
  `P.percBlock`, `P.percShaker`). With its own stratification the percussion
  runs on its own clock (`perc = { indis, pulseDur, pTime, pIdx }`, stepped in
  `scheduler()`, rebuilt by `rebuildPerc()`): same beat as the melody, first
  factor = beats per cycle, so 5 2 against 3 2 2 drifts and realigns. It joins
  at voice 1's next cycle start. `percHit(nr, isTop, t)` gates each pulse:
  density drops pulses from the weakest up, metricity uses the melody's
  indispensability curve. The shaker's old fixed random thinning is replaced by
  metricity (default 0.5). Saved in presets, morphs and sessions.

- Tanpura drone: `drone type` in TIMBRE, `pad` (the sustained drone, default)
  or `tanpura` (`P.droneType`). Four strings are plucked in turn, first
  string, Sa, Sa, low Sa, about 4 s per cycle and independent of the tempo
  (`tanpuraTick()`, called from `scheduler()`). `tanpuraFreqs()` places middle
  Sa between 110 and 220 Hz and tunes in pure ratios; `first string`
  (`P.droneFirst`) is `auto` (Pa 3:2 if the scale has it, else Ma 4:3, else
  Ni 15:8), `pa`, `ma` or `ni`. `tanpuraBuffer(freq, jiv)` builds one string
  additively: decaying harmonics plus the jivari, a band of overtones sliding
  down through them; `jivari` slider (`P.droneJivari`, 0–1). Buffers are
  cached per pitch and jivari value. The `drone` slider sets the level for
  both types; `updateDrone()` rebuilds the drone when the type changes.
  Saved in presets, morphs and sessions.

- Fix: typed stratifications did not stick. `syncUI()` (called by evolve,
  morph, score and MIDI CC) rewrote the field while it was being typed in.
  `setStratField()` now leaves a field alone while it has an unsaved edit, and
  `wireStratField()` handles all three fields: applies on Enter or when the
  field is left, accepts `3 2 2`, `3x2x2`, `3×2×2` and `3,2,2`
  (`parseStrat`), and puts the old value back with a red flash when the entry
  is not usable (empty, or more than 64 pulses). Voice 2 and 3 get the same
  64-pulse limit.
- Fix: on touch screens a tap left a hover tooltip on screen for good (the
  browser sends a fake `mouseenter` after a tap and never a `mouseleave`), so
  the preset tooltip covered the slots. Hover tooltips are skipped while the
  last pointer was touch (`tipTouch`); the tapped (i) tooltips are unchanged.
- Touch screens (`@media (pointer: coarse)`): state bar 46 px high, preset
  slots 40 × 40 px, larger state-bar buttons. `STATE_H` is measured in
  `resize()` and positions the score timeline.

- Per-voice level: a `voice level` slider (0–1.5, default 1) in TIMBRE for
  the primary voice (`P.level`) and at the top of VOICE 2 / VOICE 3
  (`params.level`). `updateVoiceGains()` writes them to `v1Gain` / `v2Gain` /
  `v3Gain` (the V1 mute dot still wins) and is called from `rebuildState()`,
  `rebuildVoiceState()` and the slider handlers. The bass follows voice 1;
  percussion and drone keep their own sliders. Saved in presets, morphs and
  sessions; older presets leave the levels as they are. The old `volume`
  slider is now labelled `master volume`.

- Detached panels can be dragged with a finger: `startDrag` / `onDrag` /
  `stopDrag` use pointer events (`dhdr.onpointerdown`, `pointermove`,
  `pointerup`, `pointercancel`) and `.detached-hdr` has `touch-action: none`.
  `onDrag` clamps the position so the header stays on screen.

- Tonality envelope works with a finger: the `#tone-env-cv` handlers use
  pointer events (`pointerdown` / `pointermove` / `pointerup` /
  `pointercancel`, with `setPointerCapture`) and the canvas has
  `touch-action: none`, so dragging moves a point instead of scrolling the
  panel. Touch grabs a point within 18 px (mouse: 10 px); holding still on
  an inner point for 550 ms removes it, as right-click does with a mouse.

- Phone layout (`@media (max-width: 600px)`): the panel starts closed and
  opens as a drawer with the new `☰` button (`#panel-toggle`, toggles
  `body.panel-hidden`, which also sets `--panel-w: 0px` so the keyboard
  overlay spans the full width). The status bar hides title, pulses, strat
  and bpm so its buttons fit; the state bar scrolls sideways instead of
  wrapping preset slots below the screen. Wider screens are unchanged.
- Percussion layer: `percussion` slider in RHYTHM (`P.percLevel`, 0 = off).
  `playPerc(nr, isTop, t, level)` is called from `firePulse()` for every
  pulse of the primary voice: the most indispensable pulse gets a low drum,
  pulses with `nr >= 0.5` a wood block tuned to the tonic, weaker pulses a
  shaker with probability `0.35 + nr`. Follows stratification, rotation and
  swing; not sent over MIDI.
- Preset names are edited in place: double-click a slot and a text field
  appears above it (`renamePreset(i)`); Enter or clicking elsewhere keeps the
  name, Escape cancels. Replaces the browser `prompt()`.
- Tapping a section's (i) icon shows its tooltip until the next tap, for touch
  screens. The tap no longer folds the section.
- Ping-pong echo: with `stereo width` above 0 the first echo repeat leans left
  and the second right (`echoNodes.panL` / `panR`, set in `updateEcho()`). At
  width 0 the echo is unchanged, to the sample.
- Fix: karplus was out of tune and unstable (a 330 Hz note sounded near
  140 Hz and grew to thousands of times full scale). `playKarplus()` now
  computes the plucked string sample by sample into an `AudioBuffer`: a delay
  line of whole samples, a two-point lowpass and an allpass for the fractional
  remainder, so the loop is exactly one period and its gain is always below 1.
  Measured pitch error is under half a cent from 55 Hz to 2.6 kHz. Same three
  controls; the level now matches the other instruments (it was far louder),
  and the string is damped when the note ends.
- Stereo placement: `stereo width` slider in TIMBRE (`P.stereoWidth`, 0 =
  centre, as before). In `firePulse()` each note gets a `StereoPannerNode`
  with `pan = sin(2π·idx/Q) · width`, the same horizontal position as its
  pulse on the ring, for all three voices and every instrument. The bass, the
  drone and the echo stay in the centre.
- FM voice: `wave = fm` for all three voices, `playFM(freq, modFreq, amp,
  velocity, duration, t, dest, depth)`. The modulator is the tonic in the
  note's own octave (`freq * q/p`), so sidebands sit at `freq ± k·tonic`:
  consonant degrees give harmonic spectra, dissonant ones inharmonic. Note
  objects from `buildNotes()` now carry their ratio (`p`, `q`). Per-voice
  `fm depth` slider (0–8, default 2.5; `P.fmDepth` / voice params
  `fmDepth`), shown only for `wave = fm` via `syncFmUI()`; saved in presets
  and morphs for the primary voice.
- The ring is centred on the free area left of the panel instead of on the
  whole window: `resize()` sets `FREE_W` (window width minus the panel) and
  `CX = FREE_W / 2`, and `ringR()` sizes from `min(FREE_W, H)`. On narrow
  windows the ring no longer sits under the panel; the score timeline uses
  the same width.
- Tuning over MIDI: `tuning over midi` in the MIDI section, `off` (default) |
  `pitch bend` | `MPE`. All notes go through `midiPlay(freq, vel, chan, t,
  dur)`, which sends the nearest note number and, when tuning is on, a pitch
  bend for the remainder just before the note-on.
  - pitch bend: bend on the voice's own channel, range `bend range`
    (1–24 st, default 2). The bass is sent without a bend because it overlaps
    the melody on the same channel.
  - MPE: lower zone, master channel 1, each note on the member channel (2–16)
    that has been silent longest (`mpeChannel`), bend range 48.
  - `midiTuningSetup()` centres all bends and sends the bend-range RPN or the
    MPE configuration; it runs on start, on device change and on mode change.
  - The choice lives in `midiCfg` (localStorage `barlowgen_midi`), not in
    presets.
- Fix: the score timeline ran underneath the right-hand panel on narrower
  windows. `drawScoreTimeline()` keeps it centred under the ring but narrows
  it so its right end stops 12 px before the panel.
- Presets store the tonality envelope (`captureState().toneEnv`); loading a
  preset restores it and a morph switches from A's envelope to B's at the
  midpoint. `setToneEnv(raw)` validates and applies saved envelope data for
  presets, morph and sessions; presets saved earlier leave the current
  envelope alone.
- Fix: keyboard overlay was hidden behind the status bar (global
  `canvas { top: 0 }` beat `bottom: 0`). It now has `top: 'auto'`, sits above
  the state bar (`bottom: var(--state-h)`) and stops at the panel.
  `kbNoteOn` accepts MIDI 12–120, the range the overlay draws. The score
  timeline moved up so the state bar and keyboard no longer cover it.
- Fix: `randomizeHarmony()` picked tonics `Bb`, `Eb`, `Ab`, which the tonic
  dropdown and `TONICMAP` do not have; it now uses `Object.keys(TONICMAP)`.
- Fix: `randomizeTimbre()` picked the invalid wave `'saw'`; now `'sawtooth'`.
  It only shuffles between the basic waveforms and leaves a chosen
  instrument (karplus, handpan, piano ...) alone.
- Touch gestures for presets: long-press a slot to save into it; the new `B`
  button in the state bar (`setPickB`) arms "next slot tapped becomes the
  morph target". Right-click and shift-click still work.
- Sessions save and restore the tonality envelope (`toneEnv.bps`).
- `logVoiceSummary()` only runs when `window.BARLOW_DEBUG` is true.
- Tooltips corrected: MIDI (no pitch bend is sent) and preset slots (real
  gestures).
- Smoke test: checks the keyboard overlay's position and that randomizing
  never leaves the scale, tonic or wave dropdown blank.
- `screenshot.png` halved to 1714 px wide, full colour (1.4 MB → 0.4 MB).
- Fix: the `tonality` slider had no effect on voice 1 while playing, because
  `firePulse` overwrote `S.tonality` every pulse from the tonality envelope.
  The envelope now scales the slider value instead (`ton` in `firePulse`):
  mid-height (0.5) leaves it unchanged, the top doubles it, the bottom is
  zero. Default envelope is flat at 0.5, with a dashed neutral line in the
  canvas. Randomizer, morph, score lane and LFO on tonality work again, and
  evolve now walks tonality too (`EVO_WALK`).
- Echo controls: `echo level`, `echo time` and `echo feedback` sliders in
  TIMBRE (`P.echoLevel` 0–0.6, `P.echoTime` 0.05–1.5 s, `P.echoFeedback`
  0–0.85). Level 0 is fully dry. Defaults (0.2 / 0.37 s / 0.28) reproduce the
  previously fixed echo. `echoNodes` holds the delay graph built in
  `initAudio()`; `updateEcho()` applies the values and is called from
  `rebuildState()`. Saved in presets and sessions, and morphs.
- `MANUAL.md`: how to play other synth apps and AUv3 instruments from
  Barlowgen on an iPad through MIDIWeb Browser, MIDI channels per voice, and
  what is and is not sent over MIDI.
- GitHub Pages: `index.html` redirects to `barlowgen.html`, so the instrument
  is at `https://haraldurk.github.io/Barlowgen/`. `.nojekyll` makes Pages serve
  the files as they are.
- Rare instruments: `steinharpa` (Icelandic stone harp), `gender` (Javanese
  gamelan, beating key pairs), `jaltarang` (water-tuned bowls), `glass`
  (glass harmonica) and `waterphone` in all three `wave` dropdowns.
  `playModal()` is now driven by the `MODAL` table: struck entries have
  `ring`, sustained ones (`sustain: true`) have `att` / `rel` and optional
  per-partial pitch `bend`. Strike and friction noise come from one shared
  buffer (`modalNoiseBuf()`). Adding an instrument = one `MODAL` entry plus
  an `<option>` in the three dropdowns.
- Built-in instruments: `handpan` and `piano` in all three `wave` dropdowns,
  synthesized from sine partials by `playModal(kind, freq, velocity, duration,
  t, dest)` (no samples). Handpan: partials 1 : 2 : 3 with a slow beat and a
  soft strike, rings 2.4–4.5 s regardless of gate. Piano: 7 inharmonic
  partials, two-stage decay, brightness follows velocity, damped at note end.
  Velocity uses the same indispensability formula as Karplus; MIDI out as usual.
- Evolve: `evolve` slider in RHYTHM (`P.evolve`, 0 = off). `evolveTick()` runs
  at each V1 cycle boundary from `scheduler()`. Params in `EVO_WALK` random-walk
  and are pulled back to `evoHome` (captured on enable, updated when the user
  moves a walked slider). Occasional structural events: voice 2/3 enters or
  leaves, metre regroups (`P.strat` reversed or regenerated), scale moves to a
  neighbour sharing the most ratios (`evoNeighborScale()`), rotation changes.
  Events flash in the status-bar title. Inspired by the "evolve" actions of
  step sequencers such as Five12 Numerology.
- Fix: a voice enabled while playing fired a burst of catch-up pulses because
  its `pTime` was stale; `scheduler()` now resyncs it.
- Drone layer: `drone` slider in TIMBRE (`P.droneLevel`, 0 = off). Sustained
  tonic one octave below the register plus the two scale intervals with the
  highest harmonicity (`droneFreqs()`), each a detuned sine+triangle pair with
  its own slow swell. `startDrone` / `updateDrone` / `stopDrone`; follows
  scale, tonic, octave and tonic shift; saved in presets and sessions, morphs.
- Repo housekeeping: `.gitignore`, `CHANGELOG.md`, `ROADMAP.md`, smoke test
  (`test/smoke.js`); `GEMINI.md` and `.DS_Store` removed.
- Keyboard overlay moved to `bottom:0`, range widened to MIDI 12–120 (C0–C9).
  Known bug: see ROADMAP.md.
- Karplus-Strong synthesis: physical plucked string model per voice. playKarplus(freq, vel, dur, t, gain, kDecay, kBright, kPluck). Noise burst → delay loop → lowpass → feedback. Pitch set by delayTime = 1/freq (JI-exact). wave dropdown: sine | triangle | sawtooth | karplus. Three per-voice params in P/makeVoiceParams (karplusDecay 0.90–0.999, karplusBrightness 0.1–2.0, karplusPluck 0.0–1.0). Sliders hidden unless wave=karplus. Propagated through rebuildState/rebuildVoiceState/syncUI/syncVoiceUI.
- Piano keyboard overlay: canvas #kb-cv fixed at canvas bottom (above state bar). MIDI 21–84 (A0–C6), 38 white keys, compact 36px height. V1=amber, V2=teal, V3=purple glow with radial gradient bloom. Snap-on at note startAC, 350ms fade-out. Toggle via keyboard SVG icon in status bar; state persists in localStorage key 'barlowgen_kb'.

## v1.2-working (2026-03-25)

- Tooltip system: #tip div, data-tip on all controls, cursor-following
- Color hierarchy: gold=open header, white-gray=collapsed, near-white=values, muted-gray=labels
- Section detach: draggable floats, reattach, icon toggle ⤢/⤡, indicator dot
- Velocity depth: Barlowian reimagining — 0=flat, 1=full indispensability-driven dynamics
- V2 and V3 full controls: strat, metricity, tonality, scale, tonic, octave, ambitus, density, wave, MIDI ch
- VOICE 2 / VOICE 3 as separate collapsible sections (split from single VOICES)
- Timed morph: startTimedMorph(secs), ▶ button, morphPos persistence
- Preset system: captureState/applyState with {v1,v2,v3}, left-click=load, right-click=set B
- Directed randomizers: randomizeRhythm/Harmony/Timbre/Expression/Drift/Voice2/Voice3
- Barlowian strat generator: barlowRandomStrat(), prime weights by 1/ξ(p)
- ⚄ per-section header icons + inline expression/drift ⚄ in Timbre body
- Master ⚄ in status bar (R key also triggers)
- Score automation: 12 params automatable via breakpoint syntax
- Session save/load: full JSON snapshot (P, V2/V3 params, presets, score inputs). SESSION section at panel bottom.
- Score timeline: dark bar at canvas bottom, 12-param colored dots (amber→blue hue spread), live playhead when scoreAuto.running
- Right-click context menu: MIDI learn (range-aware CC→param mapping via onMidiMessage(), wired to all inputs via populateMidiDevices()), LFO assign per slider (sinusoidal, 3–300s period, non-destructive state write). 18 V1 sliders have data-param attributes.
- Bass shadow voice MIDI output: freqToMidi(bn.freq/2) matched to WebAudio bass, vel = round(bassVel×64) clamped 1–80, guarded by P.bassVel > 0 && voiceIdx === 0 && midiOut. Fires at same tFire and bassDur as WebAudio event.
- Preset name in status bar: #sb-title shows slot name for 3s on load, reverts to "barlowgen". clearTimeout on element prevents stacking on rapid switches. Fallback to P1…P8 if name is blank.
- V2/V3 params in timed morph: applyMorph() now interpolates 10 numeric keys (metricity, tonality, density, gate, gateMin, gateMax, octave, ambitus, velocityMin, velocityMax) and snaps discrete keys (scale, tonic, wave, midiChan, enabled) at t>0.5. strat array snapped separately. rebuildVoiceState(ve) + syncVoiceUI() called per morph tick.
- Tooltip positioning fixed: mouseenter now sets left/top before first mousemove (was rendering at viewport top-left)
- Session files use .barlo extension (accept=".barlo,.json" for backward compat with old .json saves)
- Preset buttons show slot number + truncated name (8 chars, gold, ellipsis). .pslot widened to 46px, flex-column layout.
- Preset export/import: ⬇P/⬆P buttons in state bar. exportPreset() saves presets[activeIdx] as barlowgen-<name>.barlo. importPreset() reads .barlo/.json into activeIdx, calls savePresets() + loadPreset() + renderPresets().
