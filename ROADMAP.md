# Roadmap

Open work on BARLOWGEN, most urgent first. One item per prompt / commit;
move an item to CHANGELOG.md when it lands.

## Bugs

- **Karplus is unstable and out of tune.** Measured with an offline render:
  a 330 Hz note sounds at about 140 Hz, and its level grows without limit
  (peak 12 after 0.47 s, 15 800 after 0.87 s, where full scale is 1). Two
  causes: a `DelayNode` inside a feedback loop gets an extra 128-sample block
  of delay in Chrome, so the loop is longer than `1/freq`; and the lowpass
  (`Q = 0.5` dB) lifts the loop gain above 1 near its cutoff. Fix: compute the
  plucked string sample by sample into an `AudioBuffer` (exact delay length,
  loop gain below 1) instead of building it from nodes.

## Features

- Native iPad app (`ios/`, branch `claude/ipad-app`): first version written,
  needs a first build in Xcode. Then: remember the chosen instruments.
- Tuning over MIDI, next steps: in MPE mode all three voices share one zone
  and so one instrument; in pitch-bend mode the bass is not tuned.
- Sound layers (requested): percussion layer driven by indispensability, more
  than 3 voices.
- Stereo, next steps: place the echo repeats in stereo too (ping-pong), and a
  per-voice width.
- FM voice, next steps: a choice of modulator (tonic, octave, fifth) and a
  control for how fast the brightness decays.
- Echo: per-voice echo send (it is one shared echo for all voices), and
  tempo-synced echo time.
- Rename preset slot inline (double-click currently uses a browser prompt,
  which does not work in every embedded view).
- Touch: tooltips, MIDI learn and LFO assign still need hover or right-click.
  Many tap targets (ⓘ, ⚄, ⤢, mute dots) are under 24 px.
- Morph controls layout too tight on smaller screens — consider moving to
  SCORE section or popover.

## Cleanup

- IBM Plex Mono is loaded from Google Fonts via `@import`; offline the
  instrument falls back to a default monospace font. Consider bundling it.
- `screenshot.png` shows an older version of the interface.
