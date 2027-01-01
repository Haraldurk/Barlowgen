# Learned

Lessons from past bugs in BARLOWGEN. Read before editing `barlowgen.html`.
Each entry: what went wrong, why, and the rule to follow. Add a new entry in
the same commit as the fix; keep entries short.

## Layout and DOM

**An element captured in a handler may already be gone.**
The first click of a double-click loads the preset, which redraws the slots;
the `dblclick` handler then measured a detached element and got an empty
rectangle, so the name field was placed off screen.
Rule: when a handler can run after a redraw, look the element up again by
index or id; do not keep the one from the closure.

**Global CSS rules also hit elements created in JavaScript.**
The keyboard overlay canvas was given `bottom: 0` in `initKeyboard()`, but the
global rule `canvas { position: fixed; top: 0 }` still applied, so it rendered
at the top of the window behind the status bar (commit `2e10b4d`; fixed later
with `top: 'auto'`, and the smoke test now checks the position).
Rule: when positioning a new canvas, override every property the global rule
sets (`top: 'auto'`), and confirm the result on screen or with
`getBoundingClientRect()`.

**Script runs before markup that comes after it.**
The context-menu `addEventListener` calls ran at parse time, but the menu's
HTML sits after `</script>`, so the elements were `null` (fixed in `aae6ae7`).
Rule: wire up late elements inside `DOMContentLoaded`, with a null guard.

**"No console errors" does not mean "works".**
The keyboard bug throws nothing; the smoke test passes while the keyboard is
invisible.
Rule: after a visual change, look at a screenshot. Use the smoke test only to
catch crashes.

**Inline `style` attributes beat a media query.**
Many status-bar and state-bar elements carry inline `margin-left` or
`flex-wrap`. A rule in `@media (max-width: 600px)` cannot change those
without `!important`, and nothing warns when it is ignored.
Rule: when a responsive rule seems to do nothing, check the element for an
inline style; measure the result at 360–412 px wide, not only on desktop.

**Mouse events do not give you a drag on a touch screen.**
The tonality envelope listened to `mousedown` / `mousemove`. A tap produced
one emulated `mousedown` (so a point appeared), but a finger drag scrolled the
panel and no `mousemove` arrived.
Rule: use pointer events for anything dragged, put `touch-action: none` on
the element, capture the pointer, and give touch a replacement for
right-click (long-press). The detached panels had the same fault and the
same fix; clamp a dragged panel so its header cannot leave the screen.

**A sync function must not write into a field the user is typing in.**
`syncUI()` runs from evolve, morph, score and MIDI, several times a second.
It reset the stratification text field mid-entry, so on a playing instrument
with evolve on, numbers "did not stick".
Rule: text fields are written through a setter that skips a field with an
unsaved edit (`dataset.editing`); commit on change/blur/Enter, and put the
old value back when the entry is rejected so the field never lies.

**A tap sends `mouseenter` but never `mouseleave`.**
Hover handlers therefore open on touch and stay open. Track the last
`pointerType` and ignore hover while it is `touch`.

**Markup built by script must exist before anything looks for it.**
The panels of voice 2 and up are built from `#voice-tpl` by `buildVoicePanels()`.
Every `getElementById('v2-…')` and every `querySelectorAll('.sec-rand')` in the
script assumes they are there, so the builder is the first statement of the
script. Inline handlers (`onclick="toggleSec(this)"`) work in markup inserted
with `insertAdjacentHTML`. The check for such a change: compare `outerHTML`, the
list of ids and the value of every control after load, before and after.

## Pitch and harmony

**One outlier can flatten a normalization.**
`absHarm(1,1)` is 100 while every other harmonicity is below 0.3. Dividing by
the maximum left all non-tonic notes at nh ≈ 0.001, so tonality had almost no
effect (fixed in `2f9148e`).
Rule: normalize against the largest non-unison value, set unison to 1.0, and
check the actual number range before normalizing anything.

**Transpose the note pool, not the playback frequency.**
Tonic shift was first a multiplier applied at playback. Harmonicity was then
computed relative to the wrong key, and the shift could be applied twice
(fixed in `6239102`).
Rule: `buildNotes` takes the shift and rebuilds the pool; `tonicMult` stays 1.

**Ranges should be centred on the control that names the centre.**
Ambitus only extended upward from the register octave. It now runs from
−ambitus to +ambitus around it.

**Guard the extremes.**
The bass shadow voice produced inaudible "ghost" notes below 40 Hz; it is now
skipped under that frequency. Clamp or skip at the edges of any derived pitch.

## State and voices

**A rule about presets must sit where every path passes.**
A preset reaches the instrument four ways: load, fade, the A/B morph and the
unsaved-mark comparison. A lock applied in only one of them would leak through
the others. `stripLocked()` is the single gate (the idea and the warning come
from ImWeb's `_stripLocked`).
Rule: when adding a way to apply a preset, route it through `stripLocked()`.

**A modulator must not overwrite the value it modulates.**
The tonality envelope wrote its result into `S.tonality` on every pulse. That
silently killed the slider, the randomizer, morph, the score lane and the LFO
for that parameter, and nothing looked broken.
Rule: compute the modulated value into a local (`ton`) and leave the stored
parameter alone. A modulator scales or offsets; it never replaces.

**A voice that was skipped by the scheduler has a stale clock.**
Disabled voices keep their old `pTime`. Enabling one mid-play made the
`while (pTime < now + lookahead)` loop fire every missed pulse at once.
Rule: when something rejoins the scheduler, reset its `pTime` to now.

**A `let` used by `rebuildState()` must be declared above the first call.**
`rebuildState()` runs once at load, in the middle of the script. Module-level
`let`/`const` it touches (for example `drone`) must sit earlier in the file,
or the page dies with a temporal-dead-zone error. Function declarations hoist;
`let` does not.

**Inside `firePulse`, read per-voice values from `S`, never from `P`.**
`P` is voice 1 only. Using `P.midiChan` sent all three voices to one MIDI
channel (fixed in `6239102`).

**A new parameter must travel the whole chain.**
`P` / `makeVoiceParams` → `rebuildState` / `rebuildVoiceState` → `syncUI` /
`syncVoiceUI` → the input handlers → `captureState` / `applyState` → morph →
session save/load. Missing one link gives a control that works until a preset
is loaded. The Karplus parameters took six commits for this reason.

**Prove a refactor with a recording, not with a reading.**
Making the code loop over `voiceExts` touched some sixty places. The check was a
script that seeds `Math.random`, runs the randomizers, fires a few hundred pulses
per voice straight through `firePulse()`, applies presets, morphs, locks and a
session, moves every voice control, and writes all of it to a file; the file
from `main` and the file from the branch had to be identical. Values that follow
the clock (`driftBias`, the lit pulse) are left out, or two runs of the same
code differ.
Rule: before a change that must not alter behaviour, record the behaviour of
`main` with a fixed seed and compare. Run the recording twice on `main` first.

**A preset saved before a feature existed must say what that feature does in it.**
With a fourth voice, an older preset has no `v4`. Left alone, the voice kept
playing whatever it played before the preset was loaded, so the same preset
sounded different each time. Now a missing voice means "silent" (`undefined`),
while `null` still means "held by a recall lock, leave it".
Rule: when something new can sound, decide what an old preset does with it, and
keep "not stored" and "locked" as two different values.

**One piece of state, however many controls show it.**
The mute dots and the voice-enable checkbox drifted apart until both were made
to read and write the same value (`ec4c65c`).

## Debugging and process

**A feedback loop built from audio nodes is not the loop you drew.**
In Chrome a `DelayNode` inside a cycle gets one extra render block (128
samples, 2.9 ms) of delay, so a Karplus loop tuned with `delayTime = 1/freq`
sounds far too low; and any filter in the loop with even a small resonance can
push the loop gain above 1, so the note grows instead of decaying. Nothing
throws; it is only audible, or measurable in an offline render.
Rule: render new sound code offline and check peak level and pitch before
trusting it. For tight loops, compute the samples directly, as `playKarplus()`
now does.

**A diagnostic must use the same formula as the code it reports on.**
`logVoiceSummary` computed note weights differently from `weightedPick` and
printed misleading probabilities (fixed in `5cb835c`).
Rule: call the real function, or copy the formula exactly and say so.

**Remove debug logging when the hunt is over.**
`logVoiceSummary` printed on every play press for months. It is now behind
`window.BARLOW_DEBUG`.

**A list of values written by hand drifts from the list the UI uses.**
The harmony randomizer had its own tonic names (`Bb`, `Eb`, `Ab`) and the
timbre randomizer its own wave names (`saw`); neither matched the dropdowns,
so the dropdown went blank and the sound silently fell back to a default.
Rule: derive such lists from the one source (`Object.keys(TONICMAP)`), and
let the smoke test check that no dropdown is blank after randomizing.

**Update the docs in the commit that changes the behaviour.**
The keyboard's position and range changed in code while `CLAUDE.md` kept the
old values, and a second brief (`GEMINI.md`) fell a month behind before it was
deleted. Keep one brief.

**An audio context has more states than `suspended` and `running`.**
On iOS, after another app has had the audio, the context is `interrupted`.
`startEngine()` only resumed a `suspended` one, so after a visit to another
app, play did nothing: the audio clock stood still and the scheduler waited
for it for ever. Found on the first run of the iPad app.
Rule: resume whenever the state is not `running`, and do it again when the
page becomes visible. Anything derived from the audio clock and another clock
(`midi.perfOffset`) must be measured again after a pause.

**A web page's `playback` audio session silences other apps.**
To keep the iPad app playing in the background, the page was given
`navigator.audioSession.type = 'playback'`. That session cannot mix: Synth One
went mute the moment Barlowgen played. The Web Audio Session API has no
"playback, mix with others".
Rule: leave the page's session alone; set mixing in the native
`AVAudioSession` (`.playback` + `.mixWithOthers`), and test any audio-session
change with a second synth app running.

**An iOS host sees only Apple's audio units without the inter-app-audio entitlement.**
The iPad app listed AUMIDISynth and AUSampler and nothing else, although
third-party AUv3 instruments were installed; rescanning did not help. The
scan itself was right (the panel's diagnostics showed 41 units, none from
others). Nothing fails or warns: the list is just short.
Rule: a host app needs `inter-app-audio` in its entitlements (`project.yml`).

**`AVAudioEngine` stops when the audio output changes.**
In the iPad app the AUv3 instruments went silent when the output was switched
to a Bluetooth speaker, while the page's own Web Audio carried on. The engine
stops on a configuration change and stays stopped.
Rule: observe `.AVAudioEngineConfigurationChange`, reconnect the nodes with
`format: nil` and start the engine again (`rebuildAfterRouteChange()`).

**In the background iOS stops the page's audio context, and with it any clock built on it.**
In the iPad app the instrument stopped whenever another app came to the front.
A playback session and a never-silent output did not help: the web view was
suspended, and `AC.currentTime`, which the scheduler runs on, stood still.
Rule: a native shell that must keep sending MIDI sets
`inactiveSchedulingPolicy = .none` on the web view, and the page reads time
through `clockNow()`, never `AC.currentTime`, for anything that schedules
pulses. Use `AC.currentTime` only for audio parameters. Skip built-in sounds
while `audioIdle()`, or they all play late when the context wakes.

**Padding on a slider moves it unless it is a block.**
To give the 1 px sliders a touchable area, padding with equal negative margins
was tried first; the inline-block input then sat on a different baseline and
the line landed on the label above. Rule: on touch, make the range input
`display: block` with `box-sizing: content-box`, padding for the touch area,
`background-clip: content-box` to keep the line thin, and explicit margins;
then compare a screenshot with the mouse layout. A touch layout can be
checked headless: Playwright with `hasTouch: true, isMobile: true` matches
`(pointer: coarse)`.

**A modulator that writes only to `state` is invisible and half deaf.**
The per-slider LFO added its swing to `state[name]`, never to `P` or the slider.
Nothing moved on screen, and the 13 sliders whose parameter is not copied into
`state` (bpm, volume, echo, drone, stereo...) ignored it. It also clamped to 0–1
whatever the slider's range. Rule: a modulator sets the slider's value and
dispatches `input`, so it takes the same path as a hand; keep the centre in
`lfo.base` and treat any change it did not make (`P[name] !== lfo.last`) as a
new centre.

**A rule enforced only in event handlers is broken by every other path.**
The scale lock copied voice 1's scale to the others inside the dropdowns'
`change` handlers. Randomizers, presets and morphs set `params.scale` directly,
so one press of ⚄ gave three different scales with the padlock still closed.
Rule: enforce an invariant where state is rebuilt (`rebuildVoiceState`,
`rebuildState`), not where one control is handled.

**A top-level `const` cannot be used by code that runs above it.**
`initScoreLanes()` was called a few hundred lines above `const SC_LANES`. Function
declarations are hoisted, `const` is not: the call threw "Cannot access before
initialization", and everything after it in the script (keyboard, presets) never
ran. The smoke test caught it. Rule: call an init function below the constants
it reads, or right after its own definition.

**After resolving a merge, search every file for markers before committing.**
A merge reported conflicts in two files; only one was seen (the output was cut
to its last lines) and `git add -A` committed `README.md` with `<<<<<<<` and
`>>>>>>>` in it, into main. Rule: after any merge with conflicts run
`git diff --check` or grep all files for `^<<<<<<<` before `git add`.

**Every `<canvas>` is `position: fixed` unless it says otherwise.**
The page's first rule is `canvas { position: fixed; top: 0; left: 0 }`, for the
full-screen drawing. A new canvas inside a panel or menu therefore jumps to the
top-left of the window and stretches. Rule: give any other canvas
`position: static` (or its own positioning) in its style.

**Look a slider up by what names it, not by guessing its id.**
MIDI CC looked up the slider with `getElementById(paramName)`. The karplus
sliders have ids like `sl-kDecay`, so no element was found, the range fell back
to 0–1 and a CC drove karplus decay (0.90–0.999) far out of range. Rule: use
`menuEl(key)`, which finds a slider by `data-param` first and by id second.

**A modulator must not be clocked by the thing it modulates.**
The synced LFO takes its phase from voice 1's loop position. On the tempo slider
that is a feedback loop: phase speed ∝ bpm, so the LFO crawled through the slow
end and rushed past the fast end (measured: sine 60–180 bpm, the fall from the
peak took a third of the time of the rise into it). Rule: an LFO on `bpm` runs
on the wall clock, with the period of the tempo in the middle of its range.

**A swing around the current value clips when the value sits at an end.**
The LFO swung ± depth around the slider's value. Many sliders rest at 0 or 1
(density, complexity), so half the swing was clamped and the slider sat still at
the end for half of each cycle. Rule: give a modulator an explicit range
(`lo`, `hi`) inside the slider's range, not a centre and a depth.

**A long press on a slider moves the slider first.**
In Chromium a touch anywhere on a range input jumps the thumb there, so a
long-press menu attached only to the slider would change the value it is
about to offer MIDI learn for. Rule: put the long press on the slider's label
as well, and cancel it when the value changed during the press. A menu that
closes on an outside `mousedown` must also ignore the emulated mouse events
that follow the press (`ctxOpenedAt`). A long press can be tested headless
with CDP `Input.dispatchTouchEvent` (touchStart, wait, touchEnd).

**A sound that passes a headless test can still be inaudible on the device.**
The percussion's drum was a sine sweep ending at 48 Hz and its shaker a 45 ms
burst above 6 kHz at a tenth of a note's level. The timing test passed; on an
iPad the drum and shaker could not be heard. Rule: give every low sound some
energy above 150 Hz (an octave partial or a click), and compare each new
sound's measured peak with a melody note before shipping it.

**A preset saved before a parameter existed does not reset it.**
`applyState()` copies the preset over `P` with `Object.assign`, so a key the
preset lacks keeps whatever value is live. Loading an old preset with stepwise
at 0.8 would have kept 0.8, and the same preset would sound different each time.
Rule: when a new parameter changes the sound, give it its default in
`applyState()` when the preset has no such key, and treat a missing key as the
default in `applyMorphBetween()`.

**A chain of shell commands after a failed script still runs.**
A docs script stopped on an assertion, but the commands after it were joined
with `;`, so the commit and pull request went out with the code alone and the
changelog had to follow in a second commit. Rule: join edit → test → commit
with `&&`, and read `git status -s` before the commit.

**Loudness has to be set where each instrument takes it.**
Chord notes were made quieter by passing a smaller `amp`, but only the
oscillators and FM read `amp`; karplus and the modal instruments take their
level from velocity. Chords were 6 dB too loud on exactly those, and it was
heard on the iPad, not in the test. Rule: scale a note's level in one place
that covers `amp` and velocity (`soundNote(…, level)`), and measure the result
on one instrument of each kind.

**A modulator saved with a preset needs the same gates as the values.**
Storing LFOs in presets touched four places besides save and load: the recall
locks (a locked tempo must keep its LFO too), the preset fade (the fade and
the LFO both write the slider), the unsaved mark (an LFO moves the value, so
every preset looked unsaved) and sessions.
Rule: when something new is stored in a preset, walk `stripLocked()`,
`startPresetFade()`, `liveIsUnsaved()` and `saveSession()` / `loadSession()`.

**Making a shared control per-voice changes old presets unless they inherit it.**
Jitter was read from `P` for all three voices. Giving voice 2 and 3 their own
jitter with a default of 0 would have made every old preset with jitter sound
tighter in two voices. `voiceFill()` copies voice 1's jitter into a voice
whose preset has none.
Rule: when a shared value becomes per-voice, a preset without the new key
gets the value it used to share, not the new default.

## A MIDI note-off sent ahead of time cannot be taken back

`midiPlay()` sent each note-off together with its note-on, timed `t + dur`. When the
same pitch was struck again on the same channel before that time, the old note-off
arrived in the middle of the new note and ended it: with gate 3, 28 of 103 notes were
cut short, and 89 of 219 with chords, hold and two voices on one channel.

Rule: a message that a later event may need to change is kept in the page until it is
due (here `midiOffs`, sent by `midiFlushOffs()` at the end of `scheduler()`, after
every voice has fired). Measure what a synth hears per key (note-on to the next
note-off on that key), not what the page asked for.

## A clock that is reset on a change goes silent until it rejoins

Changing the percussion's stratification set `perc.pTime = null`, and the clock
then waited for voice 1's next downbeat: up to a whole cycle of silence, heard as
a stutter. **Rule:** when a running part changes metre, do not reset its clock.
Let the old metre run to the next shared boundary (here the beat) and swap the
new one in there (`perc.pend`), and measure the longest silence around a change
before and after.

## A selector by attribute misses the controls that lack the attribute

The slider menu matched `input[data-param]`, and eleven sliders of the Master tab
and voice 1 (evolve, the percussion sliders, octave …) have their own handlers and
no `data-param`, so the menu never opened on them. **Rule:** when a feature is
meant for every slider, list the sliders it does not reach
(`[...document.querySelectorAll('input[type=range]')].filter(e => !e.matches(MENU_SEL))`)
and decide about each; a new slider without `data-param` goes into `MENU_IDS`.

## A second function with the same name replaces the first without a word

A new helper `primeFactors()` was added beside the metre code, but the file already
had one, which `indig()` uses. In a classic script the later declaration wins, so
every harmonicity would have been wrong, with no error and a passing smoke test.
**Rule:** before adding a top-level function, `grep -n "function name"`. Use what is
there. After a change to the mathematics, compare numbers, not only errors (the
smoke test checks a few of Barlow's printed values).

### A level of a stratification is not always a number
Since additive metres, a level can be a list ([3, 2, 2] for "3+2+2"). Code that multiplies
the levels (`strat.reduce((a, b) => a * b, 1)`) or joins them (`strat.join(' ')`) gives NaN
or "3,2,2" for such a metre. Rule: use `stratQ(strat)`, `stratSize(level)` and
`stratText(strat)`; only the ranking code in `barlowSorted()` reads the levels itself.

### The metre a voice plays is in its state, not in its parameters
With a list of metres, `P.strat` / `params.strat` is only the first of the list; the one in
play is `state.strat` (index `state.li`). Code that asks "how long is the beat now" or "what
is drawn now" must read the state's metre. The parameter stays still on purpose: if it
followed the playing metre, a preset would look unsaved at every cycle.

### percSet() runs when the percussion joins, not only when its metre changes
`percSet(0)` is called each time the percussion's own clock (re)joins voice 1, at the start of
play among others, with `perc.indis` still holding the metre it stopped on. Anything tied to
"the metre changed" (the metre glide) started there by mistake: the first bar glided in from
the last metre of the previous run. Rule: a change of metre is the call in the scheduler's
loop; the join clears what a change would start (`perc.glide = null`).

### What frame() does stops when the page is hidden
`requestAnimationFrame` does not fire in a hidden page, so anything stepped only from
`frame()` freezes in the background while the scheduler's timer plays on: the LFOs and step
sequences stood still. Rule: what changes the sound must also be reachable from `scheduler()`
(`tickScore()` always was; `tickModulators()` is called there when `frame()` has been quiet
for 250 ms). Drawing belongs in `frame()` only.

### Voice 1's state does not hold every parameter
`firePulse()` reads a parameter as `S.x`, but for voice 1 some (synnefism, complexity) live
only in `P`; the main note choice falls back to `P.x`, the phrase loop's two picks did not
and got 0, so synnefism did nothing while the loop was on. Rule: a read of `S.x` that voice 1
may lack takes the fallback `S.x !== undefined ? S.x : P.x`, in every branch that picks a note.

### "running" does not mean the audio clock runs (iPad app)
After Stop, a visit to another app and Start, one note played and nothing more. The context's
state was "running" but `AC.currentTime` stood still, so `clockNow()` never reached the next
pulse; the first note came from the `scheduler()` call inside `startEngine()`. The earlier
background work only covered a context that says suspended or interrupted. Rule: inside the
app, judge the audio clock by whether it moves (the watchdog in `initAudio()`, `acStalled`),
not by `AC.state`; and a test for "does it start" must fire more than one pulse.

### An additive level can be nested
Since fission, a level can be a list of lists ([2, [3, 2]] for "2+(3+2)"). `x.join('+')`,
`x.length` or `x.reduce((a, b) => a + b)` on a level then give "2+3,2", 2 or "23,2". Rule: the
groups of a level are `stratFlat(level)`, its size `stratSize(level)`, its text
`stratText([level])`; ask `isFission(level)` before treating it as a flat list.
