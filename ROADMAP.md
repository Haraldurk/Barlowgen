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
- Sound layers (requested): more than 3 voices, aiming at four with tabs M · 1 · 2 · 3 · 4.
  Steps 1 to 3 are done (the code loops over `voiceExts`; panels, mute dots, rings and
  colours come from `#voice-tpl` and `VOICE_DEFS`). Left: the fourth entry in `VOICE_DEFS`,
  off by default, its tab, and a check of the load on the iPad. Was: rings, colours, keyboard overlay and MIDI channel for any number
  of voices (`VOICE_RING_SCALES`, `VOICE_HUE_OFFSETS`, `VCOL` hold three); then the fourth
  voice itself, off by default.
- Percussion, next steps: more sounds by rank (five bands), ghost notes and
  fills, stereo placement and an echo send, MIDI out on channel 10, tap pads
  and a mute per sound.
- Stereo, next steps: a per-voice width.
- FM voice, next steps: a choice of modulator (tonic, octave, fifth) and a
  control for how fast the brightness decays.
- Echo: per-voice echo send (it is one shared echo for all voices), and
  tempo-synced echo time.
- The slider menu (MIDI learn, LFO) covers the 27 primary-voice sliders that
  carry `data-param` and all Voice 2 and 3 sliders. Not yet: evolve, the
  percussion sliders, primary octave / ambitus / level / FM depth, drone jivari.
  CC mappings are kept between launches (localStorage) but are not part of presets or
  sessions (LFOs and step sequencers are).
- Step sequencer: skipped steps, direction and evolve (as in ImWeb) are not
  built; only forward stepping with glide and chance.
- Stratification: the diagram and the pick-list exist for the three voices,
  not for percussion.
- Touch: tooltips on controls other than the menu sliders still need hover.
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
- Voices: voice 2 and 3 have no echo prob, rotation, tonic shift or phrase
  loop of their own, and evolve and the score act on voice 1 only.
