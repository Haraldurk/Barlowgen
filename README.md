# Barlowgen

**A living algorithmic instrument built on Clarence Barlow's mathematics of rhythm and harmony.**

![Barlowgen playing four voices in raga bhimpalasi, voice 1 on a list of three metres, with the keyboard overlay and the panel of voice 1](screenshot.png)

> *"The degree to which a note is felt to belong to the metric structure of a piece."*
> — Clarence Barlow, on indispensability

---

## What it is

Barlowgen is a single-file browser instrument. No installation, no build step, no server. Open `barlowgen.html` in Chrome or Edge and it runs.

It implements three of Barlow's foundational theories as real-time, interactive controls:

**Indigestibility** measures the arithmetic complexity of a number. Prime 2 is simple (indigestibility ≈ 0.5), prime 7 is complex (≈ 8.2), composite 12 falls between its factors. The formula: `ξ(N) = Σ e · 2(p−1)²/p` across all prime factors p with exponent e.

**Harmonicity** measures the consonance of an interval P:Q as the reciprocal of the sum of indigestibilities of numerator and denominator. A perfect fifth (3:2) is highly harmonic; a tritone (45:32) is not. Barlowgen uses harmonicity to weight pitch selection in real time — the Tonality slider controls how strongly harmonic intervals are favored.

**Indispensability** ranks every pulse position within a metric structure by how essential it is to the perception of that meter. In 4/4, beat 1 scores highest, beat 3 next, beats 2 and 4 lower, and the subdivisions lowest of all. Barlowgen uses these ranks to shape note probability, velocity, duration, and legato — strong beats are louder, longer, more likely to sound; weak beats are shorter, quieter, passing.

The result is generative music that breathes with mathematical intentionality rather than uniform randomness.

---

## How to run

Open the live site, <https://haraldurk.github.io/Barlowgen/>, and press **▶ START**. Or:

1. Clone or download this repository
2. Open `barlowgen.html` in **Chrome** or **Edge** (needed for MIDI out)
3. Press **▶ START**

No internet connection required after the initial load (IBM Plex Mono font is fetched from Google Fonts on first open; subsequent loads work offline).

---

## Four voices, one engine

Barlowgen runs up to four simultaneous voices, each with its own stratification, scale, tonic, and MIDI channel:

- **VOICE 1** (the primary voice) — the full engine, plus the bass shadow voice
- **VOICE 2** — its own stratification, harmonic field, timing, chords, rotation, tonic shift, echo probability and phrase loop; MIDI-routable
- **VOICE 3** — the same as voice 2
- **VOICE 4** — the same again, on the innermost ring; off until you enable it

The panel has five tabs, marked **M · 1 · 2 · 3 · 4**. **M** (master) holds what belongs to the whole piece: tempo, master volume, evolve, stereo width, the settings for lists of metres (metre glide, cycles per metre, insert next metre, ⚄ coherence), percussion, drone and echo. **1** to **4** hold each voice's own rhythm, harmony and timbre, with a dot in the voice's colour. M is the tab open at start. A preset or session saved before the fourth voice existed loads with that voice switched off. The lock on the M tab (and beside every scale and tonic field) gives all voices the same scale and tonic.

Each voice is visualized as a concentric ring on the canvas. Particles spawn at pulse positions and carry the harmonicity color of the note fired — amber for inharmonic intervals, blue-violet for consonant ones.

---

## Scales

Barlowgen uses **just intonation** throughout. Scales are stored as P:Q ratios, not equal-temperament semitones.

Included scale library:

| Category | Scales |
|---|---|
| Western JI | major, natural minor, harmonic minor, melodic minor |
| Pythagorean | pythagorean major, pythagorean minor |
| Pentatonic | major pentatonic, minor pentatonic |
| Modal | dorian, phrygian, lydian, mixolydian, locrian |
| Symmetric | whole tone, octatonic (dim), augmented |
| East Asian | hirajoshi, insen, iwato, yo |
| Indian (directional ↑↓) | bhairav, bhimpalasi, yaman, kafi, bhairavi, todi, purvi, marwa, khamaj, asavari |

Indian ragas use separate ascending (aroha) and descending (avaroha) note sets — marked ↑↓ in the scale dropdown.

Custom scales can be imported via the **Tuning panel**: enter cents values or drag a `.scl` (Scala) file onto the drop zone. Barlowgen will rationalize each cent value to the nearest JI ratio using a Gaussian-weighted harmonicity search.

---

## Key controls

| Control | Effect |
|---|---|
| **Stratification** | Metric structure as space-separated prime factors. `2 3 2` = 12 pulses felt as two groups of three pairs. |
| **Metricity** | How strongly indispensability gates note probability. 0 = all pulses equally likely; 1 = only high-rank pulses fire. |
| **Tonality** | How strongly harmonicity weights pitch selection. 0 = uniform; 1 = maximally tonal. |
| **Chords / chord notes** | How often a melody note brings a chord with it (strong pulses first), and how many notes are added (1–3). The added notes are the scale notes most harmonic with the melody note by Barlow's harmonicity, which gives open chords of fifths and fourths; **chord type** triad stacks thirds in the scale under the melody note instead. **Strum** strikes the notes one after another, like a hand passing over strings (up to 80 ms apart; upwards on strong pulses, downwards on weak ones). One set per voice. |
| **Hold** | Chance that a note is held over the following 1–4 pulses instead of a new note being struck, which mixes long notes among the short ones. Not part of Barlow's system. One per voice. |
| **Coordination** | Barlow's inter-temporal coordination: strong pulses get the notes most harmonic with the tonic, weak pulses freer ones. 0 = tonality is the same on every pulse; 1 = full tonality on the strongest pulse, none on the weakest (Barlow's formula); up to 2 the contrast is exaggerated, which is Barlowgen's addition. One per voice. |
| **Stepwise** | How much the melody moves by step. 0 = each note is chosen without regard to the last one; towards 1 the next note is drawn to the neighbours of the last and leaps become rare. Not part of Barlow's system. One per voice. |
| **Density** | Fraction of scheduled pulses that actually sound. |
| **Velocity depth** | 0 = flat dynamics; 1 = full Barlowian dynamics (strong beats loud, weak beats soft). |
| **Gate** | Note length, 0.05–3. Around 1 the notes run into each other; towards 3 they sound on over the next pulses, strong pulses longest. One per voice. |
| **Gate min / max** | Duration range: weakest pulses get gate-min, strongest get gate-max or true legato. |

---

## Keyboard shortcuts

| Key | Action |
|---|---|
| `Space` | Play / Stop |
| `R` | Randomize (constrained, musically coherent) |
| `L` | Toggle phrase loop |
| `V` | Toggle probability display |
| `Cmd/Ctrl + 1–9` | Load preset slot |
| `Cmd/Ctrl + Shift + 1–9` | Save to preset slot |

---

## Morph and Score automation

**Morph:** Load any preset as A, shift-click another as B, then drag the A↔B fader or set a timed morph duration. All numeric parameters crossfade; discrete parameters (scale, tonic, waveform) snap at the midpoint.

**Score:** Each of 12 parameters has a lane in the SCORE section. Tap a lane to open it, then tap to add a point, drag to move it, and hold (or right-click) to remove it; a playhead crosses the lanes while the score runs, and changes are heard at once. The **text** button shows the stored form, where each parameter accepts a breakpoint string: `0:0.3  30:0.9  60:0.5` (time in seconds, value 0–1). Parameters interpolate linearly. The row **drives voice 1 2 3 4** above the lanes chooses which voices the score drives: metricity, tonality, density, tonic shift, swing, rest cluster and drift rate go to every voice lit there, tempo and morph belong to the whole piece, and gate min, gate max and velocity max are voice 1's. Useful for composing longer arcs — a piece can breathe from sparse to dense to sparse over minutes.

---

## MIDI

Connect a MIDI interface before opening the page. Select your output device in the **MIDI** panel. Each voice routes to its own channel. By default notes are sent as plain note numbers, rounded to the nearest note. Set **tuning over midi** to *pitch bend* or *MPE* to carry the just intonation to the synth; see [MANUAL.md](MANUAL.md).

On a touch screen, long-press a slider's name instead of right-clicking. The menu is on every slider of the master tab and of all four voices.

**MIDI learn:** right-click any slider → MIDI Learn → move a CC on your controller. Mappings are kept between launches.
**Several metres in turn:** type more than one metre in a stratification field with commas between them, `3 2, 5 2, 3+2+2`, and they play in turn, one cycle each, on the same beat. A **metre** slider then appears under the field: 0 plays them in turn, 1, 2, 3 … stays on one; put an LFO or the step sequencer on it to jump between metres. The `+` beside a row of the pick-list adds that metre to the list.

**Metre glide** (GLOBAL): when a metre changes, the strength of each pulse glides from the old metre to the new over up to one cycle instead of switching at once, after Barlow's metric modulation.

**Cycles per metre:** a slider in GLOBAL, 1–4: how many cycles each metre of a list plays before the next takes over. More cycles let a metre settle, which helps when metre glide is high. With **insert next metre** ticked, a list crosses over by insertion, after Barlow: at 3 cycles it plays old old old, new, old old, new new, old, new new new.

**⚄ coherence** (GLOBAL): steers the metres the randomizers give voices 2–4. To the right they get metres that stress the same moments as voice 1 (high metric coherence), to the left metres that pull against it; in the middle the choice is free.

**Coherence with voice 1:** under the diagram of voices 2 to 4 and of the percussion's own metre stands Barlow's *metric coherence* of that metre with voice 1's: a higher number means the two metres stress the same moments more (2×2×2 with itself 0.464, with 2×2×3 0.246).

**Additive metres:** write the groups with plus signs, `3+2+2`, for a bar of seven with unequal groups (groups of 2 and 3). The pulses are ranked by Barlow's truncation method; `3 2 2` without plus signs is still 3 × 2 × 2 = 12 pulses. Brackets choose how the bar is split, Barlow's *fission*: `2+(3+2)` is seven felt as 2 + 5, `3+(2+2)` as 3 + 4, `(2+2)+3` as 4 + 3; such a metre stands alone in its field (no further levels).

**Stratification diagram:** under the stratification field of each voice, one bar per pulse shows how strong each pulse is, and the lines below show the grouping (`3 2` = three groups of two, `2 3` = two groups of three). It previews what you type and lights the pulse that is playing. The ▾ button beside the field opens a list of common stratifications, each with its pulse count, a short description and a small diagram; choosing one applies it.

**LFO assign:** right-click any slider → Assign LFO → set rate (0.2–50 s per cycle), Min and Max (the range it sweeps, in the slider's own units) and shape (sine, triangle, sawtooth, ramp down, square, sample + hold). Choosing **Step sequencer (draw)** as the shape gives a row of 2–16 bars to draw with the mouse or a finger; the slider steps through them, once per LFO cycle, with optional glide between steps and a chance for each step to sound (a missed step holds the previous value). Sync locks it to the primary voice's loop instead of Rate: one LFO cycle per 1/4 to 16 loops, starting on the downbeat. On the tempo slider a synced LFO keeps even time instead (the loop length at the middle of its range), because the loop it would follow is the thing it changes. The LFO moves the slider itself; moving the slider by hand shifts the range. Clear returns the slider to the value it had. LFOs and step sequencers are saved with presets and sessions; a preset saved before they were stored leaves the running ones as they are.

---

Playing other synth apps and AUv3 instruments on an iPad: see
[MANUAL.md](MANUAL.md).

## Sessions and presets

Sessions save to `.barlo` files — a JSON snapshot of all parameters, all four voices, all preset slots, and score inputs. Drag a `.barlo` file onto the page or use the SESSION panel to load.

Preset slots export individually (⬇P / ⬆P buttons in the state bar), also as `.barlo` files.

---

## About Clarence Barlow

Clarence Barlow (1945–2023) was a composer, theorist, and pioneer of computer-assisted composition. His 1980 paper *"On the Quantification of Harmony and Metre"* introduced the mathematical frameworks this instrument implements. He taught at the Institute of Sonology at the Royal Conservatory in The Hague, the University of California Santa Barbara, and elsewhere. His works include *Çoğluotobüsişletmesi* (1975–79) and *Orchideæ Ordinariae* (1989).

Barlowgen was built as a personal homage by Haraldur Karlsson, who studied under Barlow at the Institute of Sonology in the early-to-mid 1990s.

---

## Status

**Work in progress — active development.** The core engine is stable and musically complete. The interface is being refined. Testers welcome; please open issues for anything confusing or broken.

**Browser:** Chrome or Edge for MIDI out (Web MIDI API). The built-in sounds do not need MIDI; Firefox has not been tested.
**Touch screens:** the interface works on an iPad, with larger touch targets, and has a phone layout. A native iPad app that hosts AUv3 instruments and sends MIDI to other apps is in [`ios/`](ios/README.md); it is built from source with Xcode.

Open work: see [ROADMAP.md](ROADMAP.md). History: see [CHANGELOG.md](CHANGELOG.md).

---

## License

MIT — use freely, credit kindly. See [LICENSE](LICENSE).
