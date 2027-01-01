# Techniques beyond harmony and metre

Source keys and page numbering: see `sources.md`. All page numbers are PDF pages.

## Attitude
- The musical idea comes first; the computer is a tool. He did not accept "computer music" as a genre [KI 2, 6].
- He describes himself as a composer in search of techniques for particular pieces, not as a musicologist [RB 8].
- Algorithms range from verbal instructions to programs. About a quarter of his works since 1971 come from three text
  scores, a quarter from two programs (TXMS, Autobusk), a quarter from algorithms used once [AC 1].
- The result is judged by ear and the algorithm revised if needed [AC 9].

## From speech

**Synthrumentation** (1981, "synthesis by instrumentation") [AC 5; DO 5–6]. Speech played by instruments.
1. Fourier analysis of a recording on a chosen fundamental; a few time windows merge into one chord.
2. Each partial is a note, its amplitude the velocity. 49 Hz is his favourite analysis frequency.
3. **Calming**: round all velocities to multiples of a tolerance. Drop zeros. If a note has the same rounded velocity in
   the next chord, hold it instead of striking again.
4. Finding the right tolerance is the main work: high gives few, long notes; low gives a dense score that may hide the
   speech.
Works best with vowels, nasals, laterals and approximants, near-pure tones such as string harmonics, and the
fundamental in its own instrument. Lessons from the orchestra piece are in [OO 13]: short
texts, few fundamentals, only four dynamic steps, and each string keeping the same partial.

**Spectastics** ("spectral stochastics") [DO 7]. Same analysis, but the amplitudes, interpolated to every semitone, become
**probabilities** for a very fast melody of 20–200 notes a second. Louder partial = more frequent note.

**Sound wave surfing** (1987, program Samploop) [DO 6–7]. Play segments of a recording forwards or backwards, each given by
first sample, last sample and number of repeats. Shortening a loop moves from word to tone: 63 samples at 44.1 kHz = 700 Hz.

**ISIS** (Intra-Samplar Interpolation of Sinusoids, 2001) [IS 2; DO 16–17]. A sound wave as one sine tone of changing
frequency. Between successive samples S₁ and S₂ (within ±1) lies one sine segment close to a full period:

    f = R · ( n + 2^I ),   I = log( (arcsin S₂ − arcsin S₁) / 2π ) / log 2        R = sampling rate

n is the whole number that puts f nearest to R, so in practice f = R · (1 + (arcsin S₂ − arcsin S₁) / 2π). Equal samples
give exactly R [DO 17]. The result is a melody that can be transposed down and slowed. In reverse, any melody can be sped up into a waveform: melody, rhythm and timbre on one continuum.

## From text
- **Textmusic** (1971) [AC 1–2]: letters are laid out on the piano keys from the middle, separately for black, white and
  all keys. Play letters, syllables, words or sentences as notes and chords. Pedal, loudness and length change only at
  syllables, key colour only at words. The program TXMS drives each choice from probability curves over time.
- **Semantic composition** (Progéthal Percussian, 2003) [DO 8–10]: Roget's 1000 categories of meaning become five-digit
  codes, sentences are parsed, and a fixed grammar turns them into percussion bars.
- **Names as material**: DEB and AH as notes *and* as hexadecimal rhythms in "...or a cherish'd bard..." [AC 5–6].

## From images and places
- Picture contours as parameter curves (Textmusic version 8) [DO 12].
- Shape to vowel: wide objects sound like [i], squat ones like [u], made audible by spectastics (Estudio Siete) [DO 13].
- A photograph filtered onto the piano (Kuri Suti Bekar) [DO 13–14]; a church front as chords on a Bark scale
  (Le loup en pierre) [DO 15].
- Field recordings placed by map and clock: CCU, Zero Crossing [DO 10–12].

## From mathematics
- **Odd-bit negatives** [SA 9]: write 0, 1, 2, 3… in binary and make the odd-numbered bits negative: 0 −1 +2 +1, which is
  B-A-C-H in semitones, and every next group of four is B-A-C-H again at other transpositions.
- **Compressed harmonic series** [SA 8]: fₙ = f₁ · n^(log 1.5 / log 2), so the octave becomes a fifth.
- **Interval chains** `n : n±1` against a drone in ...until... [RI 1].
- **π as timbre** [AC 7]: the digits of successive approximations set the loudness of ten partials.
- **Pairs out of 13 tracks** [AC 7–8]: each period shares one track with the next, so a texture changes one thread at a time.
- **Moving probability field** [SA 6]: range and most frequent pitch of a melody follow separate curves (Cheltrovype V).

## Chorale synthesis (2012) [CS 3–5]
He retuned a Bach chorale to ratios, mapped its pitches by multidimensional scaling and watched the chords move. Two rules
came out:
1. The harmonicity of a chord is proportional to the indispensability of its pulse.
2. Each chord shares a note with the next.

Material for *Für Simon Jonassohn-Stein*: 79 just intervals, prime limit 7, minimum harmonicity 0.07, chords drawn at
random from the map, slow 3×2. Played in equal temperament, composed as if just.

## Texture and form (1980)
- Texture = **streams**. Each has its *consistency* (eight parameters); between them there is *conformity*, how far they share
  mode or metre [BJ 18, 20]. Four streams can be grouped in five ways; each got equal time [BJ 21].
- The eight parameters: harmonic and metric cohesion, melodic and rhythmic smoothness, chordal and tactile density,
  articulation, dynamics [BJ 18–19].
- Values are fixed at **stations** and move in straight lines between them [BJ 84].
- Limits keep it playable and clear: the densities of the streams have a maximum sum, and so has the product of chord
  density and attack density in one stream [BJ 85].
- **Shoveouts**: growing silences cut into a finished dense piece, later with loud one-second fragments put back
  [BJ 7–8, 86–87].
- Too many microtones at once make a soup. Use few, clearly set against the rest [BJ 13].
