# Roadmap

Open work on BARLOWGEN, most urgent first. One item per prompt / commit;
move an item to CHANGELOG.md when it lands.

## Bugs

- Keyboard overlay renders at the top of the window, hidden behind the status
  bar: the global `canvas { top: 0 }` rule overrides `bottom: 0` set in
  `initKeyboard()`. Fix: set `top: 'auto'`.
- Once fixed, the keyboard at `bottom:0` sits underneath the state bar
  (z-index 15 vs 20). Move it to `bottom:30px` or raise the state bar.
- Stale comment in `initKeyboard()`: "38 (A0–C6)" — range is now MIDI 12–120.

- `randomizeHarmony()` picks tonics `Bb`, `Eb`, `Ab`, which are not in
  `TONICMAP` or the tonic dropdown (those use `A#`, `D#`, `G#`). The dropdown
  goes blank and the pitch falls back to A.
- `CLAUDE.md` / tooltips describe preset gestures wrongly: the code uses
  right-click = save to slot, shift-click = set morph target B.

- The `tonality` slider (and its randomizer, morph and score lane) has no
  effect on voice 1 while playing: `firePulse` overwrites `S.tonality` every
  pulse from the tonality envelope (`toneEnv`, flat 0.7 by default). Evolve
  therefore does not walk tonality. Decide: envelope scales the slider, or
  envelope only applies once edited.

- `randomizeTimbre()` picks wave `'saw'`, which is not a valid value
  (`'sawtooth'`): the dropdown goes blank and the oscillator stays on its
  default. It also never picks karplus, handpan or piano, and overwrites
  whichever of those the user chose.

- The MIDI section tooltip says tonic shift is sent as pitch bend. No pitch
  bend is sent anywhere in the code (the README said the same and has been
  corrected). Sending per-note pitch bend, or MPE, would carry the just
  intonation to external synths.

## Features

- Sound layers (requested): FM voice, stereo placement by ring position,
  percussion layer driven by indispensability, more than 3 voices.
- Echo: per-voice echo send (it is one shared echo for all voices), and
  tempo-synced echo time.
- Touch support for iPad: save preset and set morph B without right-click /
  shift-click.
- Rename preset slot inline (double-click to edit name on button)
- Morph controls layout too tight on smaller screens — consider moving to SCORE section or popover

## Cleanup

- `logVoiceSummary` prints debug `console.log` lines on every play press —
  remove or gate behind a debug flag.
- IBM Plex Mono is loaded from Google Fonts via `@import`; offline the
  instrument falls back to a default monospace font. Consider bundling it.
- Compress `screenshot.png` (1.4 MB).
