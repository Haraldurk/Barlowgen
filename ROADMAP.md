# Roadmap

Open work on BARLOWGEN, most urgent first. One item per prompt / commit;
move an item to CHANGELOG.md when it lands.

## Bugs

- The ring itself is centred on the whole window (`CX = W/2`), not on the free
  area left of the panel, so on narrow windows its right side sits under the
  panel.

## Features

- Native iPad app (`ios/`, branch `claude/ipad-app`): first version written,
  needs a first build in Xcode. Then: remember the chosen instruments.
- Carry just intonation over MIDI: per-note pitch bend or MPE. Today external
  synths play the nearest ordinary note.
- Sound layers (requested): FM voice, stereo placement by ring position,
  percussion layer driven by indispensability, more than 3 voices.
- Echo: per-voice echo send (it is one shared echo for all voices), and
  tempo-synced echo time.
- Rename preset slot inline (double-click currently uses a browser prompt,
  which does not work in every embedded view).
- Touch: tooltips, MIDI learn and LFO assign still need hover or right-click.
  The tonality envelope and detached-panel dragging listen to mouse events
  only, and many tap targets (ⓘ, ⚄, ⤢, mute dots) are under 24 px.
- Morph controls layout too tight on smaller screens — consider moving to
  SCORE section or popover.

## Cleanup

- IBM Plex Mono is loaded from Google Fonts via `@import`; offline the
  instrument falls back to a default monospace font. Consider bundling it.
- `screenshot.png` shows an older version of the interface.
