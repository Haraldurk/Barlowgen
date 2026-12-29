# Roadmap

Open work on BARLOWGEN, most urgent first. One item per prompt / commit;
move an item to CHANGELOG.md when it lands.

## Bugs

None known. Add new ones here as they are found.

## Features

- Native iPad app (`ios/`): runs on an iPad; AUv3 instruments play inside it,
  other apps receive its MIDI, and it keeps sending MIDI in the background.
  Next: chords on the audition keys.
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
- Touch: the long-press menu (MIDI learn, LFO) covers the 27 primary-voice
  sliders that carry `data-param`; Voice 2 and 3 sliders have no menu, with
  mouse or touch. Tooltips on controls other than those sliders still need hover.
- Morph controls layout too tight on smaller screens — consider moving to
  SCORE section or popover.

## Ideas from ImWeb

Read from `src/state/Preset.js` in imweb-project/ImWeb; the state fade is done.

- More recall locks: scale and tonic, the instrument (wave), percussion, the
  drone.
- Banks of presets, not one flat row.

## Cleanup

- IBM Plex Mono is loaded from Google Fonts via `@import`; offline the
  instrument falls back to a default monospace font. Consider bundling it.
