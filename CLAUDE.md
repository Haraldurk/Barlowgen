# BARLOWGEN — Project Brief

## What it is
Single-file browser instrument implementing Clarence Barlow's
algorithmic composition mathematics. No framework, no build step.
IBM Plex Mono font. Dark aesthetic (#03030a background, #e8c840 gold).

## Barlow mathematics
- Indigestibility ξ(N) = Σ e·2(p−1)²/p
- Harmonicity H(P:Q) = 1/(ξ(P)+ξ(Q))
- Indispensability: recursive stratification ranking
- nr = normalized rank 0–1. Strong beats nr≈1, weak nr≈0
- Velocity: 64 + velocityDepth * (127-64) * pow(nr, 0.5) − velocityDepth * 24 * (1−nr)
- Duration: pulseDur * gate * (1.4 + 1.2 * nr)
- barlowRandomStrat(): prime-weighted strat generator, P(p) ∝ 1/ξ(p)

## Architecture
- Single file: barlowgen.html (~3500+ lines)
- P object: all V1 parameters
- state object: derived from P via rebuildState()
- voiceExts[0,1]: V2 and V3, each has params+state+pTime+pIdx
- firePulse(idx, t, S, vIdx): parameterized, no globals
- scheduler(): runs every 48ms, lookahead 150ms
- vQueue: visual events keyed to audio time
- hcolor(nh, alpha, hoff): amber(38)→blue(226) harmonicity encoding
- phraseLoop: { active, len:8, buf, pos } — records/replays with 80% fidelity
- scoreAuto / tickScore(): breakpoint automation, 12 params + morph
- morphTween / startTimedMorph(secs): timed A→B morph via setInterval
- window.SCALES = SCALES: exposes scale dict to randomizers
- Instruments: wave = sine | triangle | sawtooth (playNote), karplus (playKarplus),
  any key of MODAL (playModal — additive sine partials: handpan, piano, steinharpa,
  gender, jaltarang, glass, waterphone); branch is in firePulse(). New instrument =
  one MODAL entry + an <option> in the three wave dropdowns
- Echo: P.echoLevel / echoTime / echoFeedback, echoNodes = { d1, d2, fb1, fb2, wet } built in
  initAudio(), updateEcho() called from rebuildState(); notes reach it through reverbIn
- Evolve: P.evolve (0=off), evolveTick() at each V1 cycle start (called in scheduler()),
  EVO_WALK = walked params + bounds, evoHome = values they are pulled back to
- Drone layer: P.droneLevel (0=off), drone = { out, voices }, droneFreqs() picks tonic +
  two most harmonic scale intervals; startDrone/updateDrone/stopDrone, updateDrone() is
  called from rebuildState()
- Piano keyboard overlay: kbActive[] {midi,voice,startAC,endAC}, kbNoteOn() called
  from firePulse, drawKeyboard() redraws each frame. initKeyboard() creates canvas
  #kb-cv (fixed bottom:30px, height:36px, z-index:15), wires kb-toggle button.
  VCOL = [amber(38), teal(170), purple(290)] per voice. MIDI 21–84 (A0–C6), 38
  white keys. Black key x = wkBefore[n]*wkW − bkW*0.5. Visibility in localStorage.

## UI layout
- Status bar top: play | ⚄ master rand | ⊟ collapse-all | BARLOWGEN | bpm | pulses
- Right panel 280px: voice tab strip (PRIMARY · VOICE 2 · VOICE 3)
  Tab 0: RHYTHM · HARMONY · TIMBRE (PRIMARY VOICE)
  Tab 1: VOICE 2 controls
  Tab 2: VOICE 3 controls
  Below tabs always: MIDI · TUNING · SCORE · SESSION (detachable)
- State bar bottom: preset slots + morph fader + timed morph controls
- Canvas: full screen behind everything, CX = W/2

## Sections in right panel (current)
Voice tabs: PRIMARY · VOICE 2 · VOICE 3 strip at top of panel.
Tab 0 (PRIMARY): RHYTHM, HARMONY, TIMBRE
Tab 1 (VOICE 2): Voice 2 controls
Tab 2 (VOICE 3): Voice 3 controls
Always visible below tabs: MIDI OUT, TUNING, SCORE, SESSION
Each section has ▸ collapse arrow, ⓘ tooltip, ⚄ randomizer (where applicable),
⤢ detach icon. Detached sections float as draggable panels; header
stays in panel with gold dot indicator. Click header to bring float to front.

## History and open work
- User manual (MIDI to other apps on iPad, live site address): see MANUAL.md
- Completed features: see CHANGELOG.md (add an entry in the same commit as the feature)
- Open bugs and planned features: see ROADMAP.md
- Lessons from past bugs: see Learned.md — read before editing, add an entry with each fix
- Language rules (Icelandic/English, glossary): see Málfar.md — reply in the language the user writes in
- Smoke test: `node test/smoke.js` — loads the instrument headless, plays,
  randomizes, toggles the keyboard; fails on any console/page error. Run after every change.

## Rules
- NEVER rewrite the whole file
- Always git commit before AND after every change
- One feature per prompt
- surgical str_replace edits only

## Current git state
Main branch. Tag v1.2-working = 6eb8fd2.
Post-prompt-3 state: session, timeline, ctx-menu complete.
Always check git log before editing.
Run: grep -n "function_name" barlowgen.html to find line numbers.
