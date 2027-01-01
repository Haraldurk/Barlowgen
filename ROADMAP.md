# Roadmap

Open work on BARLOWGEN, most urgent first. One item per prompt / commit;
move an item to CHANGELOG.md when it lands.

## Bugs

None known. Add new ones here as they are found.

## Features

- Native iPad app (`ios/`): runs on an iPad; AUv3 instruments play inside it,
  other apps receive its MIDI, and it keeps sending MIDI in the background.
  It also sends to MIDI devices connected by USB (confirmed with a digital piano).
  A connected keyboard plays the AUv3 instrument of one voice (not yet tried with a keyboard).
  The audition keys take several fingers (chords; not yet tried on a device). Next: a screen for pairing Bluetooth MIDI devices (one
  paired in another app is listed already).
- Tuning over MIDI, next steps: in MPE mode all voices share one zone
  and so one instrument; in pitch-bend mode the bass is not tuned.
- Voices: there are four. A fifth is one more line in `VOICE_DEFS`, but the tab strip and
  the ring radii are laid out for four. Not yet checked: the load of four voices with chords
  and echo on the iPad. In pitch-bend tuning each voice needs its own MIDI channel.
- Percussion, next steps: more sounds by rank (five bands), ghost notes and
  fills, stereo placement and an echo send, MIDI out on channel 10, tap pads
  and a mute per sound.
- Stereo, next steps: a per-voice width.
- FM voice, next steps: a choice of modulator (tonic, octave, fifth) and a
  control for how fast the brightness decays.
- Echo: per-voice echo send (it is one shared echo for all voices), and
  tempo-synced echo time.
- The slider menu (MIDI learn, LFO) covers the 27 primary-voice sliders that
  carry `data-param` and all sliders of voice 2 to 4. Not yet: evolve, the
  percussion sliders, primary octave / ambitus / level / FM depth, drone jivari.
  CC mappings are kept between launches (localStorage) but are not part of presets or
  sessions (LFOs and step sequencers are).
- Step sequencer: skipped steps, direction and evolve (as in ImWeb) are not
  built; only forward stepping with glide and chance.
- Stratification: the diagram and the pick-list exist for the four voices,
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
- Voices: the score acts on voice 1 only (evolve walks every voice that is on). The `L` key and the loop
  mark in the status bar toggle voice 1's phrase loop only.
