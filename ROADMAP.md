# Roadmap

Open work on BARLOWGEN, most urgent first. One item per prompt / commit;
move an item to CHANGELOG.md when it lands.

## Bugs

None known. Add new ones here as they are found.

## Features

- Native iPad app (`ios/`, branch `claude/ipad-app`): first version written,
  needs a first build in Xcode. Then: remember the chosen instruments.
- Tuning over MIDI, next steps: in MPE mode all three voices share one zone
  and so one instrument; in pitch-bend mode the bass is not tuned.
- Sound layers (requested): more than 3 voices.
- Percussion, next steps: more sounds by rank (five bands), ghost notes and
  fills, stereo placement and an echo send, MIDI out on channel 10, tap pads
  and a mute per sound.
- Stereo, next steps: a per-voice width.
- FM voice, next steps: a choice of modulator (tonic, octave, fifth) and a
  control for how fast the brightness decays.
- Echo: per-voice echo send (it is one shared echo for all voices), and
  tempo-synced echo time.
- Touch: slider tooltips, MIDI learn and LFO assign still need hover or
  right-click. Preset slots show only their number; the name is in the
  tooltip and flashes in the top bar on load. Many tap targets (ⓘ, ⚄, ⤢,
  mute dots) are under 24 px.
- Morph controls layout too tight on smaller screens — consider moving to
  SCORE section or popover.

## Ideas from ImWeb

Read from `src/state/Preset.js` in imweb-project/ImWeb; the state fade is done.

- Show when the live sound differs from the active preset (ImWeb compares by
  value, not with an "edited" flag that every code path must remember to clear).
- Locks: let a recall skip chosen groups, for example tempo or the voices, as
  the scale lock does for scale and tonic.
- Keep session-level settings (volume, MIDI, fade time) out of presets
  altogether; today volume is stored in every preset.
- A fade should not override a parameter that an LFO or MIDI controller is
  driving.
- Soft pickup for MIDI controllers after a recall, so a fader does not make
  the value jump.
- Banks of presets, not one flat row.

## Cleanup

- IBM Plex Mono is loaded from Google Fonts via `@import`; offline the
  instrument falls back to a default monospace font. Consider bundling it.
- `screenshot.png` shows an older version of the interface.
