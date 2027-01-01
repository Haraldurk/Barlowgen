# Metre

Source keys and page numbering: see `sources.md`. All page numbers are PDF pages.

## Contents
1. Stratification · 2. Indispensability · 3. Additive metres · 4. Metric field strength ·
5. Inter-temporal coordination · 6. Ostinato · 7. Metric modulation and multimetre · 8. Metric coherence ·
9. Stochastic tools

## 1. Stratification
A metre is a product of primes, read from the top: 2×3 is two groups of three (6/8), 3×2 three groups of two (3/4).
Twelve pulses can be 3×2×2, 2×3×2 or 2×2×3, three different metres [AC 3; AB 28].
- *Prime* metres have one level. *Multiplicative* metres have several.
- Input is always primes: write 2×2, not 4 [AB 46].
- Autobusk limits: 9 divisors, 1000 pulses [AB 46].

## 2. Indispensability
How much each pulse is needed for the metre to be felt. Q pulses get the ranks Q−1 (most needed) down to 0. The first
pulse always has Q−1 and the second always 0 [MQ 48–49, 106].

**Prime metres** (Ψ), the basic series:

| p | Ψ for pulses 1…p |
|---|---|
| 2 | 1 0 |
| 3 | 2 0 1 |
| 5 | 4 0 3 1 2 |
| 7 | 6 0 4 2 5 1 3 |
| 11 | 10 0 6 4 9 1 7 3 8 2 5 |

2, 3 and 5 are printed in [AC 4]; 7 and 11 are computed here from the formula in [MQ 106]. The rule builds a prime p from the metre
with p − 1 pulses: p = 2 gives Ψ(n) = p − n; for larger p, pulse n = p − 1 gets ⌊p/4⌋, and every other pulse gets
⌊q + 2√((q+1)/p)⌋, where q = Ψ for p − 1 pulses (its factors in decreasing order) at position n − ⌊n/p⌋.

**Multiplicative metres** (ψ), stratification p₁×p₂×…×p_z, with p₀ = p_{z+1} = 1 [MQ 106]:

    ψ(n) = Σ_{r=0}^{z−1}  ( Π_{i=0}^{z−r−1} pᵢ ) · Ψ_{p_{z−r}}( 1 + ( ⌊ 1 + ((n−2) mod Q) / Π_{k=0}^{r} p_{z+1−k} ⌋ mod p_{z−r} ) )

Checked values:

| Metre | Indispensabilities |
|---|---|
| 2×2 | 3 0 2 1 |
| 3×2 (3/4) | 5 0 3 1 4 2 |
| 2×3 (6/8) | 5 0 2 4 1 3 |
| 2×2×2 | 7 0 4 2 6 1 5 3 |
| 2×2×3 (12/16) | 11 0 4 8 2 6 10 1 5 9 3 7 |
| 3×2×2 | 11 0 6 3 9 1 7 4 10 2 8 5 |
| 2×3×2 | 11 0 6 2 8 4 10 1 7 3 9 5 |
| 2×5 | 9 0 6 2 4 8 1 7 3 5 |
| 5×2 | 9 0 5 3 8 1 6 2 7 4 |
| 3×5 | 14 0 9 3 6 12 1 10 4 7 13 2 11 5 8 |

[CS 2] prints 2×5 with 3 twice; that is a misprint, the formula gives the row above.

**Rhythmic dilution**: remove attacks from the least indispensable upwards. The metre stays audible to the end
[AC 4; RB 7]. This is also the test he used to judge the formula [BJ 46].

**Evidence**: attacks counted in 27 Franconian dances in 2/4 follow nearly the same order [BJ 49].

## 3. Additive metres
His review of 1971–2021 leaves them out [AC 3], but the 1980 book has two methods [BJ 47–50]:

1. **Truncation** [BJ 47]. Add a third stroke to every two, take the values of the multiplicative metre, and drop the values
   of the added strokes, always the last of a group:

   | Metre | From | Values, added strokes in brackets | Ranked anew |
   |---|---|---|---|
   | 2+3 | 2×3 | 5 0 (2) 4 1 3 | 4 0 3 1 2 |
   | 3+2 | 2×3 | 5 0 2 4 1 (3) | 4 0 2 3 1 |
   | 2+2+3 | 3×3 | 8 0 (3) 6 1 (4) 7 2 5 | 6 0 4 1 5 2 3 |
   | 2+3+2 | 3×3 | 8 0 (3) 6 1 4 7 2 (5) | 6 0 4 1 3 5 2 |
   | 3+2+2 | 3×3 | 8 0 3 6 1 (4) 7 2 (5) | 6 0 3 4 1 5 2 |

   Only the order matters; the last column is computed here.
2. **Fission** [BJ 47–50]. Split the bar in two parts, those in two, and so on; a group of three splits as 2+1. On each
   level label the first part 0 and the second 1; a part that is not split carries its label on. Multiply level 1, 2, 3…
   by 1, 2, 4…, add them up, and move the last figure to the front. Rank the results. For 2+3+2 split as 2+5,
   then 5 as 3+2: 15 0 14 1 9 13 3.

Truncation makes 2+2+3 feel like 4+3, and both 2+3+2 and 3+2+2 like 5+2. To get 2+5 or 3+4 he needed fission, where you
choose the first split [BJ 47]. Fission also gives the right ranks for 2×2×3 and 2×2×2 [BJ 49–50]. He used truncation in the
piece, where the only additive group is 2+3 [BJ 48].

## 4. Metric field strength
Ametric and metric are two ends of one scale. At strength 0 all pulses have the same probability of attack; as it
rises, indispensable pulses gain and the others lose, along a straight line [AC 4; RB 6–8].
Autobusk calls it *metriclarity*; the 1980 book *rhythmic smoothness* (its opposite is syncopation).

The 1980 formula keeps the average probability Λ (the density) while s changes the slope [BJ 50]. With metric priority r
(1 = strongest of n) and V = s(1 − Λ):

    Λ ≥ V:            P(r) = Λ + V · (n − 2r + 1) / (n − 1)
    V/(n−1) ≤ Λ ≤ V:  P(r) = (Λ + V) · (Λ(2n − r) − rV) / (Λ(2n − 1) − V)          negative values → 0

Example, n = 8 (2/4), Λ = 0.665, s = 1: 100, 33, 71.3, 52.1, 90.4, 42.6, 80.9, 61.7 % [BJ 49].

- **Density and clarity are separate controls.** Average probability follows a wanted number of attacks per second, so
  density stays constant when tempo or subdivision changes [BJ 82].
- High density exposes the regular pulse, so jerky rhythm needs low density [BJ 85].
- **Accents**: when every pulse is played, clarity can move to loudness. Autobusk's *attenuation* makes dynamics follow
  indispensability at high metriclarity and chance at low [AB 11].

## 5. Inter-temporal coordination
The bridge from metre to harmony: strong pulses get more harmonic pitches, weak pulses freer ones [AC 4; RB 8–9].
This gives room for passing notes between structural notes (Schenker's terms).

    c' = c · (n − r) / (n − 1)        r = metric priority of the pulse, n = pulses in the bar   [BJ 80]

n − r is the pulse's indispensability, so this is c' = c · ψ/(n − 1), or c · nr in Barlowgen's terms.

Example, c = 0.4 in 6/8: 0.40 0.00 0.16 0.32 0.08 0.24. The full strength holds on the first pulse only; on the weakest
pulse every pitch is equally probable.

## 6. Ostinato
Keep the random numbers of one bar and use them again in the next bars: the same rhythm returns, and the metre becomes
unmistakable [BJ 53]. Blending frozen and fresh numbers, R = (1−c)·fresh + c·frozen, moves from chance to ostinato
[BJ 55]. The frozen numbers must be evenly spread: rank the n random numbers and divide the ranks by n [BJ 54].
Autobusk offers two kinds per stream: rhythm only, or pitch and rhythm [AB 13].

## 7. Metric modulation and multimetre
- **Modulation** needs a common pulse speed on both sides, such as quintuplets at MM 80 = quadruplets at MM 100.
  Interpolate each pulse's probability from the old metre to the new: P = P₁ + (P₂ − P₁)·t/F [BJ 55–57]. If no common
  pulse exists, go through a helper tempo [BJ 57–58].
- **Multimetre**: weaken metre by changing the grouping constantly [BJ 23].
- **Crossing over by insertion**: put in one bar of the new metre, then 2, then 3, while the old shrinks [BJ 25].

## 8. Metric coherence
How alike two metres feel when they run together (1987 name: metric *affinity*) [MQ 50–51, 107; TE 14–17; RB 20].
Subdivide both until their pulses coincide (extend with divisors, largest first), then over one common period of Ω₀ pulses:

    M = −1 / ( 2 · ln[ ( 18 · Σ (Π ψ)² / ( Ω₀ · Π(Ω − 1)² ) − 2 ) / 7 ] )

ψ = indispensability of the coinciding pulses, Ω = number of pulses in each metre.

| Pair | M |
|---|---|
| 2×2×2 with itself | 0.46382 |
| 3×2×2 with itself | 0.41454 |
| 2×2×2 with 2×2×3 | 0.24638 |
| 2×2×2 with 3×2×2 at tempo 1:2 | 0.19808 |

Treating ratios like 2:3 as polymetres gives a curve surprisingly like the harmonicity curve [RB 21]. He asks whether
harmony might be a special case of polymetre [MQ 50–51].

## 9. Stochastic tools
- Choice: lay the probabilities end to end from 0 to 1, throw a random number, take the zone it lands in [BJ 39–40; MQ 53].
- Crossfade by chance: choose between A and B with the chance of B rising over time [BJ 25].
- Markov chains, including fractional orders: order 2.2 means order 2 in 80 % of the choices and order 3 in 20 % [MQ 52–53].
- Short random series can cluster by accident, so small sets need spread-out numbers [BJ 25–26, 53].
