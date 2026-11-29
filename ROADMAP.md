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

## Features

- Rename preset slot inline (double-click to edit name on button)
- Morph controls layout too tight on smaller screens — consider moving to SCORE section or popover

## Cleanup

- `logVoiceSummary` prints debug `console.log` lines on every play press —
  remove or gate behind a debug flag.
- IBM Plex Mono is loaded from Google Fonts via `@import`; offline the
  instrument falls back to a default monospace font. Consider bundling it.
- Compress `screenshot.png` (1.4 MB).
