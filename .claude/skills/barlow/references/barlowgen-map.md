# Barlow's methods in Barlowgen

Function names are in `barlowgen.html`; find them with `grep -n "function name"`. Compared in January 2027. Check the code before relying on a row: it changes. Differences are listed, not judged; some may be wanted.

## Same as Barlow

| Method | Where | Checked |
|---|---|---|
| Indigestibility ξ | `indig` | N = 1–200, no difference |
| Size of harmonicity | `absHarm` | all ratios up to 64:64, no difference |
| Indispensability, prime factors | `barlowIndis`, `singleOrder` | 686 stratifications with primes up to 47, no difference (before January 2027, 5 and up were ranked otherwise) |
| Two fields of variable strength, 0 = all equal | `P.metricity`, `P.tonality` | see curves below |
| Density apart from metric strength | `P.density` | see curves below |
| Loudness follows indispensability | velocity in `firePulse` | his *attenuation* |
| Inter-temporal coordination, c' = c · (n − r)/(n − 1) | `P.coord` in `firePulse`: ton · (1 − coord·(1 − nr)) | at coord 1 his example (c = 0.4 in 6/8) comes out as printed: 0.40 0.00 0.16 0.32 0.08 0.24. The strength it scales feeds Barlowgen's own pitch curve (see Pitch probability), and coord between 0 and 1 is an adaptation. Above 1 (up to 2) the slider exaggerates the contrast, ton · (1+4x) · nr^(1+2x): Barlowgen's, not his |
| Scale, strat, tonic and timing per voice | `voiceExts` | he has 3 streams, Barlowgen 4 voices |

## Additive metres (built)
`parseStrat` reads "3+2+2" as one additive level, stored as the list [3, 2, 2] inside the stratification;
`sortedAdditive()` ranks it by Barlow's truncation [BJ 47]: the pulses of groups × 3, with the added third strokes
dropped. The five printed orders come out (2+3, 3+2, 2+2+3, 2+3+2, 3+2+2) and are in the smoke test.
Barlowgen's own, not in his text: groups other than 2 and 3 are refused; four or more groups are split by their prime
factors (4 groups rank as 2 × 2); the additive level may have levels above and below it ("3+2+2 2"); each stroke
lasts one beat of the tempo, as a pulse of "7" does.
Fission [BJ 47–50] is built too: brackets give the splits, "2+(3+2)" = [2, [3, 2]], ranked by `sortedFission()`.
His printed 15 0 14 1 9 13 3 comes out and is in the smoke test, and (2+2)+(2+2) and (3+3)+(3+3) rank like 2×2×2 and
2×2×3, as he says. Barlowgen's own: every split must be in two and written out; a fission metre takes no levels above
or below it. For metric coherence only, its pulses are split further in 2 or 3 (as 2+1).

## Different

| Method | Barlow | Barlowgen |
|---|---|---|
| Factors 4, 6, 8… | only primes: write 2×2 | `parseStrat` takes any whole number from 2; "4" gives 3 0 1 2, "2x2" gives 3 0 2 1 |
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
| Changing metre | modulation: each pulse's probability is interpolated from the old metre to the new over a common pulse speed, P = P₁ + (P₂ − P₁)·t/F; or insertion: 1 bar of the new metre, then 2, then 3 (`metre.md` 7) | metre glide (`P.metreGlide`, `glideNr`): the normalized rank of each pulse, which drives probability, velocity and length together, is interpolated the same way over at most one cycle of the new metre; the pulse speed may change at the switch (no helper tempo); at 0 the new metre takes over whole. Insertion is built for lists of metres (`P.metreInsert`, `cycleDone`): with N cycles per metre, old × N, new × 1, old × N−1, new × 2 … new × N; the counts are Barlowgen's reading of his one line |
| Several metres in succession | multimetre: the grouping changes constantly, to weaken the metre (`metre.md` 7) | percussion only: a list of metres (`P.percStrat` + `P.percSeq`), one cycle each in turn, or picked by the metre slider (`P.percPick`), which an LFO or the step sequencer can drive. Related in effect; the list and the slider are Barlowgen's Since then every voice takes such a list too (`stratSeq`, `metreTick`), with its own metre slider |
| Two metres at once | measured by metric coherence M (`metre.md` 8) | the percussion's metre runs against voice 1's on a shared beat (bpm = the beat, inner factors subdivide it), and each voice has its own metre; M against voice 1's metre is computed (`metricCoherence`) and shown under each diagram; it steers only the randomizers' choice of metre for voices 2–4 (slider ⚄ coherence, `cohereStrat`; Barlowgen's own use) |
| Percussion strokes | no percussion part in the texts read | `percHit`: the attack curve of the voices, (1 − metricity·(1−nr))^1.5, and density drops pulses from the weakest upward; the drum falls on the most indispensable pulse, so the ranking is his, the part is not |

## Not implemented
  The percussion's list "3, 2, 2" (commas) is still a look-alike: it plays three short metres in turn and every
  group head gets the top rank; "3+2+2" is his additive metre.
- Metric coherence is computed and shown (see Different) for metres on the shared beat, with the subdivision
  Barlowgen's voices already have; rotation is left out, and below the formula's range it shows 0. Not used to choose
  or change metres: `metre.md` 8.
- Harmonic modulation by crossfading probabilities: `harmony.md` 7. Metric modulation is built as the metre glide
  (see Different). His crossing over by insertion is built for lists of metres (see Different).
- Rubber band to the tonic, and consonance from partials: `harmony.md` 5–6.
- Markov chains, multidimensional scaling, chorale rules, synthrumentation, spectastics, sound wave surfing, ISIS, text
  and image sources: `techniques.md`.

## Barlowgen's own, not Barlow's
Not found in the texts read; do not credit them to him: Hold, Stepwise as a penalty, strum, echo probability, rest
cluster, synnefism, drift, swing, jitter, evolve, drone, percussion (its kits, its list of metres and the metre
slider), tonality envelope, LFOs, the instruments, Duration
as 1.4 + 1.2·nr, and `barlowRandomStrat` (it draws primes with a chance of 1/ξ: his function, but not his use of it).

## Turning a method into a feature
1. Read the method's section and its page in the PDF if a number matters.
2. Check the row here against the code.
3. Say which part is Barlow's and which is adaptation, in the tooltip and in `CHANGELOG.md`.
4. Follow the project rules in `CLAUDE.md`; old presets must keep their sound (a new control starts at the value that
   changes nothing).
