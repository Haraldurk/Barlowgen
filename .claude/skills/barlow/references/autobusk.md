# Autobusk

Barlow's real-time probabilistic generator of pitch and rhythm: Pascal, Atari ST, 1986–2000 [AC 4; AB 4]. It is the
closest relative of Barlowgen. Source keys and page numbering: see `sources.md`. All page numbers are PDF pages.

## Structure
- **3 streams** (L, M, R), each with its own scale, metre, parameters and MIDI channel. More computers in parallel give
  more streams, kept in time by clock messages [AB 4, 19].
- **Material**: up to 6 scales and 6 metres loaded at once, chosen per stream by number [AB 10].
- **18 controls per stream** ("PREMs"): 4 material, 12 parameters, 2 routes [AB 9–11].
- Material: stream on/off, scale number, metre number, outset pulse (the pulse of the metre it starts on).

## The 12 parameters [AB 10–11, 46–47]

| # | Name | Range | What it does |
|---|---|---|---|
| 1 | metriclarity | 0–24 | metric field strength: 0 = all pulses equally probable |
| 2 | pulse length | 1–255 ms | length of the pulse. Streams may differ and can be latched together |
| 3 | eventfulness | 0–24 | density: 0 = silent, maximum = every pulse attacked |
| 4 | event length | in pulses, to 255 | length of each event: 1 is like staccato, large is legato |
| 5 | melody scope | 0–127 semitones | largest leap from one event to the next |
| 6 | tonic pitch | MIDI number | keynote, in one specific octave |
| 7 | chordal weight | 1–3 | most notes struck together |
| 8 | harmoniclarity | 0–12 | tonal field strength: 0 = all pitches equally probable |
| 9 | pitch centre | MIDI number | middle of the register |
| 10 | pitch range | 0–127 semitones | half the width of the register |
| 11 | dynamics | 0–127 | average velocity |
| 12 | attenuation | 0–127 | largest deviation from it. At low metriclarity random, at high it follows indispensability |

The 1989 version, in the booklet to *Orchideæ Ordinariæ*, lists 11 parameters with some other ranges [OO 22–25].

## How they interact
- Strong pulses get more harmonic pitches: harmoniclarity is lowered by the weakness of the pulse [AC 4; `metre.md`, 5].
- Attenuation matters most at full eventfulness. When nothing is left out, loudness must carry the metre [AB 11].
- Pitch range and melody scope both limit the scale; harmoniclarity chooses within what is left.
- Scales do not repeat at the octave unless they are written that way [AB 22].

## Ostinato, flashes, scores
- **Ostinato** per stream: freeze the rhythm only, or pitch and rhythm [AB 13].
- **Flash**: a stored configuration, up to 99 [AB 4, 15].
- **Score** (.PRM, compressed .PRK): time-tagged values for any control [AB 46–47]. Only parameters are quantities and can
  be interpolated; scale and metre numbers are labels [AB 34].
- Any control can be driven by MIDI input, scaled linearly from the input range [AB 18].

## Helper programs
- **HRM** (Harmonic Rationalisation Measures) compiles a scale in cents into ratios with harmonicities. Settings: tuning
  alternatives (up to 4) and tuning tolerance (default: half the smallest interval). At most 24 degrees; longer scales are made by
  copying a unit, with different ratios for a tritone, fifth or octave unit [AB 22–28].
- **IDP** (Indispensability Determination Program) compiles a metre [AB 28–29].
- **JST** makes the list of intervals, limited by primes, number size, indigestibility, harmonicity and range. The default
  (primes 2–11 with powers 9, 6, 2, 1, 1) matches a minimum harmonicity of 0.042 [AB 29–31].
- **Score tools**, a small algebra of parameter scores: FILL interpolates between two flushes, FUSE overlays scores, JOIN
  concatenates, PART splits by time, stream or value, TIDY removes redundancy, VARY shifts, spreads or slides
  values and time, PACK compresses, PICK selects files [AB 6, 33–44].

## Used in
Variazioni e un pianoforte meccanico (1986), documissa '87, Fruitti d'Amore, Orchideæ Ordinariæ, otodeblu (1990, 17-tone),
fLvXv$, Estudio Siete, Amaludus, Le loup en pierre, Septima de facto and others; later derived software made Für Simon
Jonassohn-Stein (2012) and )ertur( (2015) [DO 18; RB 6].

## What the sources do not give
The program sends MIDI. The manual says nothing of reverb or other sound settings.

The manual names the parameters and their ends, not the exact formula from parameter value to probability. The formulas
in `harmony.md` 4 and `metre.md` 4–5 are from the 1980 book on *Çoğluotobüsişletmesi*. The later texts describe the same
straight line, but do not say that Autobusk uses those exact expressions.
