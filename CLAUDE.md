# BARLOWGEN — Project Brief

## What it is
Single-file browser instrument implementing Clarence Barlow's
algorithmic composition mathematics. No framework, no build step.
IBM Plex Mono font. Dark aesthetic (#03030a background, #e8c840 gold).

## Barlow mathematics
- Indigestibility ξ(N) = Σ e·2(p−1)²/p
- Harmonicity H(P:Q) = 1/(ξ(P)+ξ(Q))
- Indispensability: recursive stratification ranking; primes from 5 up follow Barlow's own series
  (`singleOrder()`), 4, 6, 8 … as one number have none
- Metric coherence (Barlow's M): metricCoherence(a, b) for two metres on the shared beat; shown by
  stratVizTick() under the diagrams of voices 2–4 and of a percussion metre of its own
- Metre glide (Barlow's metric modulation): P.metreGlide 0–1, one slider for all voices and the
  percussion. At a change of metre glideStart(G, oldIndis, oldIdx, Q) sets G.glide = { from, i, n, t }
  (G = a voice's state or perc, n = round(glide · Q)); glideNr(G, nr) in firePulse() and the
  percussion clock returns old + (new − old) · t / n for the first n pulses
- ⚄ coherence: P.randCoherence −1…1 (slider `randCoherence`, GLOBAL); cohereStrat(make) in randomizeVoice()
  and randomizeVoices() draws a voice's metre by metricCoherence() with P.strat; 0 = make() once
- Cycles per metre: P.metreCycles 1–4 (slider `metreCycles`, GLOBAL), read through metreCycles().
  cycleDone(G, n) (G = a voice's state or perc) says which metre of a list plays after each cycle:
  plain = that many cycles each (G.turns); with P.metreInsert (checkbox, Barlow's crossing over by
  insertion) old × N, new × 1, old × N−1 … new × N (G.ins = { N, a, b, k, onB, left })
- A list of metres per voice: o.strat = the first metre, o.stratSeq = further ones, o.stratPick
  (slider `stratPick` / `{v}-stratPick`): 0 = in turn, n = stay on metre n; o = P or a voice's
  params. metreTick(o, S, idx, rebuild) runs before each pulse in scheduler(); S.li / S.strat =
  the metre in play (metreInPlay), and rebuildState() / rebuildVoiceState() build indis and
  pulseDur from it, not from o.strat. voiceMetres(o), metresText(list), syncMetrePick(o, id)
- Additive metres: a level of a stratification is a number or, for "3+2+2", the list [3, 2, 2]
  (`parseStrat`; groups of 2 and 3 only). `sortedAdditive()` ranks by Barlow's truncation (groups × 3,
  added strokes dropped). Brackets = his fission: "2+(3+2)" is the nested list [2, [3, 2]] (`parseGroups`,
  `sortedFission`, `isFission`, `stratFlat` = the groups in order); a fission metre stands alone, no
  other levels. Never multiply a strat's levels by hand: `stratQ(strat)` = pulses,
  `stratSize(level)`, `stratText(strat, sep)` = the text form
- nr = normalized rank 0–1. Strong beats nr≈1, weak nr≈0
- Velocity: 64 + velocityDepth * (127-64) * pow(nr, 0.5) − velocityDepth * 24 * (1−nr)
- Duration: pulseDur * gate * (1.4 + 1.2 * nr); gate 0.05–3 (randomizers and evolve stay at 1 or below)
- Chords: P.chord / params.chord 0–1 (chance = chord × nr), chordSize 1–3, chordType open |
  triad; chordNotes(note, arr, size, type) picks by harmonicity of the real interval (open)
  or calls triadNotes() (thirds stacked in the scale, under the melody); strum 0–1 = up to
  80 ms between the notes, lowest first when nr ≥ 0.5, else highest first; soundNote(S, note, freq, amp, nr, dur,
  t, dest, bend, level) plays one note on the voice's instrument (melody and chord notes
  alike); chord notes get level 0.55 / √n
- Hold (not Barlow's): P.hold / params.hold 0–1 = chance a note lasts 1–4 more pulses;
  S.holdLeft counts the covered pulses down in firePulse() (no new note, not a rest)
- Coordination (Barlow's inter-temporal coordination): P.coord / params.coord 0–2; in
  firePulse() ton *= 1 − coord · (1 − nr), so strong pulses keep the tonality and weak
  ones lose it (1 = his c' = c · nr); above 1, not Barlow's: ton *= (1+4x) · nr^(1+2x),
  x = coord − 1
- Stepwise (not Barlow's): P.stepwise / params.stepwise 0–1; weightedPick(…, last, step)
  scales each note's weight by exp(−d · step · 0.8), d = semitones from S.lastNote
- barlowRandomStrat(): prime-weighted strat generator, P(p) ∝ 1/ξ(p)

## Architecture
- Single file: barlowgen.html (~3500+ lines)
- P object: all V1 parameters
- state object: derived from P via rebuildState()
- VOICE_DEFS (top of the script): one entry per voice after the first (strat, chan, ring,
  ringName, hueOff, kb). VOICE_RING_SCALES, VOICE_HUE_OFFSETS, VOICE_KB_COLORS are derived
  from it ([0] = voice 1) and are what the rings, note flashes and keyboard overlay read.
  buildVoicePanels() runs first and builds each voice's mute dot and its panel from
  <template id="voice-tpl"> ({v} = key 'v2', {n} = number, {i} = place in voiceExts, {p} = tab,
  {hue}, {ring}, {strat}); a change to a voice panel is made once, in the template
- voiceExts: the voices after the first (now V2, V3 and V4), built from VOICE_DEFS. Code loops over it and never names
  a voice by its place: voiceKey(i) = 'v2', 'v3' … is the voice's key in presets and sessions
  and the prefix of its element ids; voiceGains[] holds one gain per voice ([0] = voice 1);
  randomizeVoice(vi) randomizes one. Each has params+state+pTime+pIdx (+driftPhase). Own gate,
  jitter, swing, driftRate, driftDepth, restCluster, complexity, synnefism, velocityDepth
  (VOICE_TIMING); voiceFill(vp, src) gives older presets and sessions the values that keep
  their sound (VOICE_SHARED = the four that used to follow voice 1; VOICE_OWN =
  echoProbability, rotation, tonicShift, which only voice 1 had: 0 in older presets)
- firePulse(idx, t, S, vIdx): parameterized, no globals
- scheduler(): runs every 48ms, lookahead 150ms
- vQueue: visual events keyed to audio time
- clockNow(): the scheduler's clock. AC.currentTime in a browser; inside the iPad app
  (window.BARLOWGEN_NATIVE) it runs on from performance.now() while the context is stopped
  (clockFree), audioIdle() then skips built-in sounds, shiftClocks() rejoins the audio clock;
  acStalled = the context says running but its clock stands still (watchdog in initAudio(), app
  only; audioClockGone() / audioClockBack() switch between the two clocks)
- hcolor(nh, alpha, hoff): amber(38)→blue(226) harmonicity encoding
- phraseLoop: { active, len:8, buf, pos } — records/replays with 80% fidelity. firePulse() reads it
  as S.loop: state.loop = phraseLoop (voice 1), ve.state.loop for the others (checkbox v2-loop …);
  not saved in presets
- Stratification diagram, one per voice and one for the percussion (v = 'perc': field
  percStrat, ids perc-strat-viz …; empty field = voice 1's strat, view.pre() says so; its
  pick-list has a first row that empties the field): canvas strat-viz + strat-viz-txt under the strat
  field (voice 2 / 3: v2-strat-viz …; stratId(v, name) builds the ids, v = '' | 'v2' | 'v3'),
  drawn by stratVizTick() from frame() for each entry of STRAT_VIEWS ({ v, strat(), head(Q),
  key }; bars = barlowIndis, lines = grouping, lit pulse from lfoCyclePos() for voice 1 and
  from the voice's own pIdx / pTime for voice 2 and 3); redraws only when the view's key
  changes; previews the field while it is edited. stratDraw(cv, strat, w, barsH, head) does
  the drawing. Pick-list: .strat-pick toggles .strat-list, rows built from STRAT_LIST on
  first opening (stratListToggle(v))
- LFOs in presets and sessions: captureState().lfo = lfoCapture() (settings, no phase);
  lfoRestore(map, everything) from applyState() / loadSession(); undefined map (older
  presets) = leave running LFOs alone; lfoLocked(key) = recall locks; lfoField(key) =
  [scope, field] a slot drives; lfoSig(map) compares two sets of slots
- Slider LFO: lfoSlots[param] = { rate, shape, lo, hi, phase, sh, base, last }, stepped in
  tickModulators(); sweeps lo–hi (slider units) with lfoShape(), sets the slider's value and
  dispatches input (20/s), lfoHz(rate) = 0.02–5 Hz, base = value Clear returns to. lfo.sync =
  loops per LFO cycle (0 = free): phase = lfoCyclePos() / sync, from cycleN (voice 1 loops since
  play), pIdx and pTime; on bpm it free-runs at lfoSyncSecs(sync, mid tempo) to avoid feedback.
  shape 'seq' = step sequencer: lfo.steps[16] (0–1), lfo.count, lfo.glide, lfo.chance (a
  missed step holds lfo.cur), one pass per LFO
  cycle; edited on #ctx-seq-cv through seqDraft (seqLoad / seqLive / seqDraw). seqDraft.sel =
  the step last touched, shown as #ctx-seq-sel with its value in slider units (#ctx-seq-val,
  typed values set the step; seqRange() = Min/Max fields)
- scoreAuto / tickScore(): breakpoint automation, 12 params + morph; scoreAuto.voices ([0] = voice 1)
  = the voices it drives (buttons .sc-vbtn in #sc-voices, syncScoreVoices(); sessions: scoreVoices)
- Score lanes: SC_LANES (name, label, min, max, decimals) → one canvas per parameter in
  #sc-lanes (initScoreLanes, drawn by scoreLanesTick() from frame(), redraws when scLaneKey
  changes). The sc-<name> text field stays the stored form (sessions); a lane parses it and
  writes it back with scLaneWrite(). scLaneActive = the one lane open for editing; text rows
  are hidden unless #body-score has .sc-text
- morphTween / startTimedMorph(secs): timed A→B morph via setInterval
- window.SCALES = SCALES: exposes scale dict to randomizers
- Instruments: wave = sine | triangle | sawtooth (playNote), karplus (playKarplus —
  computed sample by sample into a buffer, not built from nodes),
  fm (playFM — carrier modulated by the tonic, freq*q/p; note objects carry p and q),
  any key of MODAL (playModal — additive sine partials: handpan, piano, steinharpa,
  gender, jaltarang, glass, waterphone); branch is in firePulse(). New instrument =
  one MODAL entry + an <option> in the three wave dropdowns
- Percussion: P.percLevel (0=off); drum on the most indispensable pulse, wood block for
  nr >= 0.5, shaker below (playPerc). percHit(nr, isTop, t) gates each pulse with
  P.percMetricity / P.percDensity; P.percDrum / percBlock / percShaker are per-sound levels.
  P.percKit = basic | tabla: playTabla() plays bayan + dayan on the top pulse, dayan (tuned
  to Sa) on strong pulses, a closed stroke on weak ones; syncPercKitUI() renames the sliders.
  P.percStrat empty: firePulse() calls percHit for each primary-voice pulse. P.percStrat set:
  own clock perc = { indis, pulseDur, pTime, pIdx, inner, pend, rideUntil, list, li } (a new metre waits in pend for the next beat; P.percSeq = further metres after percStrat, played in turn one cycle each: percMetres(), percText(), percParse(), percSet(i); P.percPick / slider percPick: 0 = in turn, n = stay on metre n, syncPercPick()), stepped in scheduler(), rebuildPerc()
  from rebuildState()
- Scale lock: scaleLock (all .scale-lock-btn buttons toggle it; one on the Master tab, one
  beside each scale and tonic field; saved in sessions). While on, rebuildVoiceState() holds
  a voice's scale and tonic to P's and rebuildState() rebuilds voices that differ, so every
  path (handlers, randomizers, presets, morph) keeps the voices together
- Voice levels: P.level (V1) / params.level (V2 and up), 0–1.5; updateVoiceGains() sets
  voiceGains[] (V1 mute dot wins). P.volume is the master volume
- Stereo: P.stereoWidth (0 = centre); firePulse() gives each note a StereoPannerNode,
  pan = sin(2π·idx/Q)·width, matching the pulse's position on the ring
- Echo: P.echoLevel / echoTime / echoFeedback, echoNodes = { d1, d2, fb1, fb2, wet } built in
  initAudio(), updateEcho() called from rebuildState(); notes reach it through reverbIn
- Evolve: P.evolve (0=off), evolveTick() at each V1 cycle start (called in scheduler()),
  EVO_WALK = walked params + bounds, walked in voice 1 and in every voice that is on; evoHome = values they are
  pulled back to, keyed by slider id ('gate', 'v2-gate' …)
- Drone layer: P.droneLevel (0=off), drone = { out, voices }, droneFreqs() picks tonic +
  two most harmonic scale intervals; startDrone/updateDrone/stopDrone, updateDrone() is
  called from rebuildState(). P.droneType = pad | tanpura: tanpura plucks four strings in
  turn (tanpuraTick() in scheduler(), tanpuraFreqs(), tanpuraBuffer(freq, jivari) cached in
  drone.bufs); P.droneFirst = auto | pa | ma | ni, P.droneJivari 0–1
- Piano keyboard overlay: kbActive[] {midi,voice,startAC,endAC}, kbNoteOn() called
  from firePulse, drawKeyboard() redraws each frame. initKeyboard() creates canvas
  #kb-cv (fixed, top:auto, bottom:var(--state-h), width up to the panel, height 36px,
  z-index:15), wires kb-toggle. VCOL = VOICE_KB_COLORS: amber(38), teal(170), purple(290), blue(215) per voice.
  MIDI 12–120 (C0–C9), 64 white keys. Visibility in localStorage.
- MIDI out: every note goes through midiPlay(freq, vel, chan, t, dur); its note-off waits in
  midiOffs ('chan:note' → { on, off }) and is sent by midiFlushOffs(until) from scheduler() or on
  stop, so a pitch struck again replaces the old note instead of being cut by its note-off; midiCfg.tuning =
  off | bend | mpe (localStorage, not in presets); midiTuningSetup() sends bend range / MPE zone
- Tonality envelope: toneEnv.bps scales P.tonality over the loop (ton in firePulse);
  stored in presets and sessions, applied with setToneEnv(). Edited on #tone-env-cv
  with pointer events (mouse and touch); right-click or long-press removes a point
- Preset fade: presetFadeSecs (state bar, localStorage); loadPreset() → startPresetFade()
  blends from the live state with applyMorphBetween(a, b, t), which applyMorph() also uses
- Grabbing during a fade: fadeSnaps holds the fade's own copies; releaseFromFade() drops a
  parameter when its control or a mapped MIDI CC is used. midiPickup = soft pickup after recall
- Recall locks: recallKeep { tempo, levels, voices } (SESSION section, localStorage);
  stripLocked(snap) removes locked groups; every path that applies a preset must use it
- Unsaved mark: liveIsUnsaved() compares captureState() with the active preset by value;
  updateUnsavedMark() toggles .pslot.unsaved every 400 ms
- Presets: click = load, right-click or long-press = save into slot, shift-click or
  B button (setPickB) then slot = morph target, double-click = name

## UI layout
- Status bar top: play | ⚄ master rand | ⊟ collapse-all | BARLOWGEN | bpm | pulses
- Right panel 280px: tab strip (M · 1 · 2 · 3 · 4, a .vtab-dot in each voice's colour, dimmed
  by .vtab.off when the voice is off: voiceDotSync(n, off) sets it with the mute dot; the
  tabs of voice 2 and up are built by buildVoicePanels()); .vtab[data-voice] shows
  .voice-panel[data-vpanel] with the same value: m, 0, 1, 2, 3. M (master) is open at load.
  A preset or session without a voice's key (saved before that voice existed) switches the
  voice off (applyState / loadSession); null = held by a recall lock
  Tab m: GLOBAL (tempo, master volume, evolve, stereo width) · PERCUSSION · DRONE · ECHO
  Tab 0: RHYTHM · HARMONY · CHORDS · TIMBRE (voice 1, the primary voice: P)
  Tab 1: VOICE 2 · TIMING (timing2) · CHORDS (chords2)
  Tab 2: VOICE 3 · TIMING (timing3) · CHORDS (chords3)
  Tab 3: VOICE 4 · TIMING (timing4) · CHORDS (chords4)
  Below tabs always: MIDI · TUNING · SCORE · SESSION (detachable)
- State bar bottom: + | B | preset slots | export/import; morph fader and timed morph
  controls appear once a morph target (B) is set; 46px high with 40px slots on touch
  screens (pointer: coarse), STATE_H holds the measured height. Named presets show the
  name under the number on touch screens (.pnum / .pname)
- Touch screens (pointer: coarse): one CSS block enlarges small targets to about 36px
  (status bar 46px, section header icons, mute dots, tabs, slider touch area, text fields,
  dropdowns); add new small controls there
- Slider menu (#ctx-menu: MIDI learn, LFO): right-click on a slider matching MENU_SEL
  ([data-param] sliders of the primary voice, MENU_IDS = Master and voice 1 sliders without
  data-param, all sliders of the other voices), or on touch a
  550 ms long press on the slider or its .lbl (showCtxMenu(e, key, tip)); the touch menu also
  shows the slider's data-tip. key = menuKey(el) (data-param, else the id), menuEl(key) finds
  the slider; ccMap and lfoSlots are keyed by it and work through the slider element.
  ccMap is kept in localStorage (barlowgen_cc, ccSave()); kept mappings start in midiPickup
- Canvas: full screen behind everything; drawing is centred on the area left of the panel
  (FREE_W = W − panel width, CX = FREE_W / 2, set in resize()); on phones the panel is an
  overlay and FREE_W = W
- Phones (max-width 600px): panel is a drawer toggled by ☰ (#panel-toggle,
  body.panel-hidden), closed at load; status bar shows controls only; state bar
  scrolls sideways

## Sections in right panel (current)
Tabs: M · 1 · 2 · 3 · 4 strip at top of panel (master, then the four voices).
Tab m (MASTER): GLOBAL, PERCUSSION, DRONE, ECHO
Tab 0 (VOICE 1): RHYTHM, HARMONY, CHORDS, TIMBRE
Tab 1 (VOICE 2): Voice 2 controls, TIMING, CHORDS
Tab 2 (VOICE 3): Voice 3 controls, TIMING, CHORDS
Tab 3 (VOICE 4): Voice 4 controls, TIMING, CHORDS
Always visible below tabs: MIDI OUT, TUNING, SCORE, SESSION
Each section has ▸ collapse arrow, ⓘ tooltip, ⚄ randomizer (where applicable),
⤢ detach icon. Detached sections float as draggable panels (pointer events:
mouse and touch; kept on screen); header
stays in panel with gold dot indicator. Click header to bring float to front.

## History and open work
- User manual (MIDI to other apps on iPad, live site address): see MANUAL.md
- Completed features: see CHANGELOG.md (add an entry in the same commit as the feature)
- Open bugs and planned features: see ROADMAP.md
- Lessons from past bugs: see Learned.md — read before editing, add an entry with each fix
- Barlow's own methods, with sources and pages, and how Barlowgen differs from them: the `barlow` skill
  (`.claude/skills/barlow/`); read it before changing the harmony or metre mathematics
- Language rules (Icelandic/English, glossary): see Málfar.md — reply in the language the user writes in
- Smoke test: `node test/smoke.js` — loads the instrument headless, plays,
  randomizes, toggles the keyboard; fails on any console/page error. Run after every change.
  GitHub runs it on every pull request and on main (`.github/workflows/smoke.yml`).
  Needs Playwright in the project folder or one above it: `npm install --no-save playwright@1 && npx playwright install chromium`

## Rules
- NEVER rewrite the whole file
- Always git commit before AND after every change
- One feature per prompt
- surgical str_replace edits only

## Current git state
Work happens on feature branches merged to main by pull request.
Live site: https://haraldurk.github.io/Barlowgen/ (GitHub Pages, deploys from main).
Always check git log before editing.
Run: grep -n "function_name" barlowgen.html to find line numbers.
