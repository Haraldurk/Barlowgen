# Harmony

Source keys and page numbering: see `sources.md`. All page numbers are PDF pages.

## Contents
1. Indigestibility · 2. Harmonicity · 3. Rationalising a scale · 4. Tonal field strength ·
5. Harmonicity is not consonance · 6. Melodic smoothness and chords · 7. Modulation ·
8. Primes, limits, intonation · 9. Ragas · 10. Maps of harmony

## 1. Indigestibility
How hard a whole number is to "digest": small is easy, divisible is easy, large primes are hard.
Found in 1978 [MQ 42; RB 10].

    ξ(N) = 2 · Σ nᵣ (pᵣ − 1)² / pᵣ        N = product of primes pᵣ to the powers nᵣ   [MQ 96]

- ξ(1) = 0, and ξ(a·b) = ξ(a) + ξ(b).
- Values: 1→0, 2→1, 3→2.667, 4→2, 5→6.4, 6→3.667, 7→10.286, 8→3, 9→5.333, 10→7.4, 11→18.182,
  12→4.667, 13→22.154, 14→11.286, 15→9.067, 16→4 [RB 11].
- Order for 1–16: 1 2 4 3 8 6 16 12 9 5 10 15 7 14 11 13 [MQ 42].
- About 10 looks like a cultural barrier: only numbers below it are common in classical ratios [RB 10].
- The exponent 2 is the "prime enmity factor". Lower it and large primes become friendlier; he tried 1.2
  for asteroid-belt gaps and for stretching pitch grids [RB 10, 18, 28].

## 2. Harmonicity

    H(P:Q) = sgn(ξ(Q) − ξ(P)) / (ξ(P) + ξ(Q))      sgn(x) = −1 for x < 0, otherwise +1   [MQ 96]

- P:Q is written lower note first, so 2:3 is a fifth up. Some texts write it as the fraction 3/2.
- The size is the strength of the interval. The sign is its **polarity**: plus means the lower note is the
  root, minus the upper note [RB 11; AC 3].
- Values: 1:2 = +1, 2:3 = +0.273, 3:4 = −0.214, 4:5 = +0.119, 3:5 = +0.110, 5:6 = −0.099,
  8:9 = +0.120, 5:8 = −0.106, 4:7 = +0.081, 15:16 = −0.077 [RB 11; BJ 6].
- "Harmonic intensity" = the absolute value [AB 54].
- Terminology: the 1980 book calls this *tonality* of an interval. In 1984 he renamed it *harmonicity* and kept
  *tonality* for the strength of a field [BJ 8].

To list every interval above a minimum harmonicity h within ω octaves, the highest power needed of a prime p is
⌊(ω + 1/h) / (1 + log 256 / log 27)⌋ for p = 2 and ⌊(ω + 1/h) / (ξ(p) + log p / log 2)⌋ for the others [MQ 96]. A minimum of 0.05 gives 37 intervals in an octave [MQ 42–43];
0.107 leaves only a pure Mixolydian scale [RB 27].

## 3. Rationalising a scale
A scale given in cents is a set of *places*. The ear bends each one to a nearby ratio that makes sense in
context, so the ratios must be found for the whole set together [MQ 44–47; TE 1–12; RB 13–16].

1. List all ratios above a minimum harmonicity.
2. Put a Gaussian bell on each scale degree and multiply the harmonicities by it. *Nominal tolerance* is where the
   bell reaches 1/20 of its height. He usually takes half the smallest interval of the scale [RB 16; AB 24].
3. Keep the 2–4 best candidates per degree ("tuning alternatives"). Two are mostly enough [AB 23].
4. Try **every combination**. For each, take the harmonicity of **all intervals between the degrees**, not only
   those to the tonic.
5. Choose the combination with the smallest sum of inharmonicities (1/|H|). *Specific harmonicity* = n(n−1) divided by
   that sum, n = number of degrees [MQ 45]. The major scale gets 0.2252 [MQ 46]. The 1987 text and the Autobusk manual
   scale it differently (the major scale is 0.2575 in 1987), so compare values only within one text [TE 5; AB 25].

Work grows as alternatives^degrees: a major scale with 4 alternatives has 65,536 combinations [AB 25].

Results he prints:
- 12-tone: 1:1 15:16 8:9 5:6 4:5 3:4 32:45 2:3 5:8 3:5 then 9:16 [RB 16] or 5:9 [AC 3], 8:15 1:2
- 13-tone: 1:1 128:135 8:9 6:7 4:5 16:21 35:48 56:81 160:243 5:8 7:12 5:9 128:243 1:2 [RB 16]
- 17-tone: 1:1 24:25 25:27 8:9 27:32 9:11 25:32 3:4 18:25 25:36 2:3 16:25 11:18 16:27 9:16 27:50 25:48 1:2 [RB 16]
- Dorian (50 ct tolerance): 1/1 10/9 32/27 4/3 3/2 5/3 16/9 2/1 [AB 26]

Too much tolerance becomes implausible; zero tolerance contradicts experience [AB 24]. Leading notes may be heard
melodically rather than as ratios [MQ 11].

## 4. Tonal field strength
Tonal and atonal are two ends of one scale. At strength 0 every pitch is equally probable; as it rises, the pitches
most harmonic with the tonic become more probable, along a **straight line** of probability against priority.
The gradient of the line is the strength [AC 4; RB 8].

Procedure: harmonicity to the tonic → **priority** rank r (1 = best of n pitches) → probability.
The 1980 formula, with cohesion c from 0 to 1 [BJ 42]:

    c ≥ 1/(n−1):   P(r) = (1 − c(r−1)) / ( (1 + ⌊1/c⌋) · (1 − (c/2)·⌊1/c⌋) )
    c ≤ 1/(n−1):   P(r) = (1 − c(r−1)) / ( n · (1 − (c/2)(n−1)) )          negative values → 0

- c = 0: all pitches 1/n. c = 1: only the tonic. For n = 6, c = 0.3: 45.45 %, 31.82 %, 18.18 %, 4.55 %, 0, 0.
- Ranks are used, not harmonicity values; the signed values order them, so the fourth ranks *below* weaker positive
  intervals. Major scale priorities: C 1, C' 2, G 3, D 4, E 5, A 6, B 7, F 8 [BJ 80; RB 9].
- Small values change the music fast, so his input was rescaled: x' = x^2.5 (0.5 → 0.177) [BJ 81].
- A major scale keeps some key feeling even at strength 0, because of its own notes [AB 11].

**Coupling to metre:** see "Inter-temporal coordination" in `metre.md`. The strength sinks on weak pulses.

## 5. Harmonicity is not consonance
- *Harmonicity*: clarity of the ratio, made in the brain, nearly independent of timbre and register.
- *Consonance*: smoothness of the sound, made in the ear, dependent on timbre, register and loudness [MQ 65; RB 9].
- In the lowest piano octave a fourth can be rougher than a tritone [MQ 65]. A melody has harmony but no consonance
  [BJ 64].
- Model: Plomp and Levelt (1965). Two sines are roughest about 0.25 Bark apart. Parncutt's approximation, which
  Barlow prefers: d = (4e·b·e^(−4b))², b in Bark. Sum d over all pairs of partials, weighted by loudness in
  sones [MQ 64–65].

## 6. Melodic smoothness and chords
From *Çoğluotobüsişletmesi* (1980 book):
- **Melodic smoothness** s: the next note may be at most ⌊1/s⌋ scale steps from the last one. s = 1 allows only
  neighbours, s = 0.2 five steps, s = 0 any leap [BJ 61]. In Autobusk this is *melody scope*, in semitones [AB 11].
- Problem he met: pitches above the tonic have better priorities, so a smooth line floats upwards. Cure: weight the
  random numbers by how far the recent average pitch is from the tonic, a rubber band back to it [BJ 61–64].
- **Chords**: the first note is chosen by tonal priority. Each further note combines its tonal priority with its
  consonance to the previous chord note: index = c·ρ(T) + (2s − 1)·ρ(ρ(C)). Below s = 0.5 dissonance is favoured,
  above it consonance [BJ 79–80].
- Density works against clarity: many notes of the mode at once weaken the contrast between strong and weak harmony,
  so he capped the density of weakly tonal music [BJ 85].

## 7. Modulation
- **Change of tonic**: make the probability list for each key, then interpolate from one to the other note by note
  [BJ 58–60].
- **Change of mode**: a statistical transition. For each unit choose the old or the new mode, the chance of the new
  rising with time [BJ 25–26, 60].
- Nothing changes suddenly: every change gets a transition zone [BJ 22].

## 8. Primes, limits, intonation
- Large primes inhibit harmonicity. Each new prime needs its own musical grammar; he would not try 11 before
  mastering 7 [RI 5; MQ 43].
- A speech analogy: intonation is phonetics, the understood ratio is semantics, tonal practice is grammar. This is
  why Bach makes sense in equal temperament [MQ 24–25].
- How scales may have grown: sung speech → consonant resting places → deliberate colouring by detuning → the coloured
  note is rationalised anew, in a spiral. He calls it speculative [MQ 10–11].
- Octaves need not repeat: Autobusk scales may have any range [AB 22].
- A scale cannot be found by drawing a circle on a grid of fifths and thirds. Better: a harmonicity threshold within a
  prime limit, perhaps with a Gaussian curve over the range. He presents this as unfinished [RB 25–27].

## 9. Ragas
- What distinguishes a raga is more than its scale: **one-way streets** in the melodic motion. Behag and Kedar have
  the same notes and different paths [RB 23].
- He modelled this with Markov chains (1976). Some ragas were recognisable at order 1, some at order 2, Gaursarang only
  at order 3, as tested on musicians in Calcutta [RB 24].

## 10. Maps of harmony
Read harmonicity as nearness and feed the matrix of all intervals of a scale to multidimensional scaling: related
pitches lie close together. Used for modulation maps [MQ 47] and for chorale synthesis
[CS 3–4; `techniques.md`].
