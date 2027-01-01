# Barlow's methods in Barlowgen

Function names are in `barlowgen.html`; find them with `grep -n "function name"`. Compared in January 2027, at commit
b338388. Check the code before relying on a row: it changes. Differences are listed, not judged; some may be wanted.

## Same as Barlow

| Method | Where | Checked |
|---|---|---|
| Indigestibility ξ | `indig` | N = 1–200, no difference |
| Size of harmonicity | `absHarm` | all ratios up to 64:64, no difference |
| Indispensability with factors 2 and 3 | `barlowIndis` | 29 stratifications, no difference |
| Two fields of variable strength, 0 = all equal | `P.metricity`, `P.tonality` | see curves below |
| Density apart from metric strength | `P.density` | see curves below |
| Loudness follows indispensability | velocity in `firePulse` | his *attenuation* |
| Scale, strat, tonic and timing per voice | `voiceExts` | he has 3 streams, Barlowgen 4 voices |

## Different

| Method | Barlow | Barlowgen |
|---|---|---|
| **Indispensability with factor 5, 7 or more** | Ψ series: 5 → 4 0 3 1 2; 7 → 6 0 4 2 5 1 3 | `singleOrder` gives 5 → 4 0 1 2 3; 7 → 6 0 1 2 3 4 5. All 83 stratifications tried with 5, 7 or 11 differ, e.g. 2×5: 9 0 2 4 6 8 1 3 5 7, not 9 0 6 2 4 8 1 7 3 5 |
| Factors 4, 6, 8… | only primes: write 2×2 | `parseStrat` takes any whole number from 2; "4" gives 3 0 1 2, "2x2" gives 3 0 2 1 |
| Additive metres | 3+2+2 is a bar of 7 | `parseStrat` ignores the plus signs: "3+2+2" becomes 3×2×2, 12 pulses |
| Sign of harmonicity | minus = upper note is the root; ranks the fourth below weaker positive intervals | unsigned, so the fourth ranks high |
| Rationalising cents | all degrees together, highest harmonicity among **all** intervals | `gaussBellRationalize`: each degree alone, from a fixed list (`ODD_LIMIT_15`) |
| Pitch probability | straight line over priority **rank**; weak pitches reach 0 | `weightedPick`: power curve over harmonicity, nh^(3·tonality) + 0.05; never 0 |
| Attack probability | straight line; the average stays Λ when strength changes | `firePulse`: dens · (1 − metricity·(1−nr))^1.5; higher metricity also means fewer notes |
| Leaps | hard limit (melody scope / smoothness) | `P.stepwise`: a distance penalty, no limit |
| Chord notes | tonal priority combined with consonance to the previous chord note | `chordNotes`: harmonicity to the notes already in the chord; `triadNotes`: thirds in the scale |
| Density of chords | fixed number per stream, capped against attack density | chance = chord × nr, so strong pulses get chords |
| Ostinato | frozen random numbers, repeated by the bar; rhythm alone or with pitch | `phraseLoop`: notes kept, repeated by count (80 %), independent of the bar |
| Tonality over time | follows each pulse's indispensability | `toneEnv`: a drawn curve over the loop, voice 1 only |
| Stations and interpolation | parameter scores | Score lanes (`scoreAuto`, `tickScore`), morph, preset fade: related, not the same |

## Not implemented
- **Inter-temporal coordination** (strong pulse → more harmonic pitch). `weightedPick` receives the pulse's rank as
  `normRank` but does not use it. Formula in `metre.md` 5. His c and the tonality slider are different scales (see pitch
  probability above), so the idea carries over but not the exact numbers.
- Additive metres (3+3+2), by truncation or fission: `metre.md` 3.
- Metric coherence between voices: `metre.md` 8.
- Metric and harmonic modulation by crossfading probabilities: `metre.md` 7, `harmony.md` 7.
- Rubber band to the tonic, and consonance from partials: `harmony.md` 5–6.
- Markov chains, multidimensional scaling, chorale rules, synthrumentation, spectastics, sound wave surfing, ISIS, text
  and image sources: `techniques.md`.

## Barlowgen's own, not Barlow's
Not found in the texts read; do not credit them to him: Hold, Stepwise as a penalty, strum, echo probability, rest
cluster, synnefism, drift, swing, jitter, evolve, drone, percussion, tonality envelope, LFOs, the instruments, Duration
as 1.4 + 1.2·nr, and `barlowRandomStrat` (it draws primes with a chance of 1/ξ: his function, but not his use of it).

## Turning a method into a feature
1. Read the method's section and its page in the PDF if a number matters.
2. Check the row here against the code.
3. Say which part is Barlow's and which is adaptation, in the tooltip and in `CHANGELOG.md`.
4. Follow the project rules in `CLAUDE.md`; old presets must keep their sound (a new control starts at the value that
   changes nothing).
