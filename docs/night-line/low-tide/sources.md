# Low Tide · original art and score

The in-game architecture, kites, light rigs and character details are built in Godot. This page records the art direction and generation inputs for the illustrated inserts and the two new records. Both master loops have stereo 44.1 kHz Vorbis game copies.

## ImageGen · portraits

The built-in image generator produced [the nine crew portraits](../../../assets/nightline/tide/crew.png). The game selects tiles in reading order.

> Create a finished SQUARE 1:1 game asset sheet. EXACTLY nine separate close-up character portraits in a strict 3 by 3 grid, each square exactly one third of the width and height, full bleed edge to edge, no margins, no gutters, no text or panels or labels or borders. Each tile looks like a glorious vintage screenprinted cyberpunk graphic novel cover. One distinct adult from the same neon harbor city per square. Slight low angle, head and shoulders with big expressive eyes and faces, intimate candid expressions filling the frame, bold black brush ink contours, rich hand-drawn comic details and confident cel shadows, delicate hatching and paper grain, bright highlights. Behind EACH head a flat huge brightly colored circular moon, beyond it tiny silhouettes of cranes, glowing windows, rain streaks on deep navy harbor sky. Warm faces with strong teal or pink rim light, saturated inks. Production quality, cohesive and readable even as an icon.
> Top row left: Rook, charming woman techno DJ, 32, warm umber skin, sculpted bright coral red short asymmetrical undercut swept tall, large black and cyan headphones on ears, black and magenta bomber jacket, one eyebrow up with a conspiratorial half smile, turquoise moon. Top middle: Sena, wiry male South Asian aerial kite rigger, 40 with medium brown skin, tousled black hair under a mustard knit cap, round clear glasses, dark moustache, teal rain jacket with climbing rope over one shoulder, thoughtful wry smile, golden moon. Top right: Paz, Latina board courier in her twenties, chestnut skin, long electric teal braided hair swept to one side, orange wraparound goggles pushed up over forehead, orange and white racing jacket, big joyous grin, pink moon.
> Middle row left: Otis, elderly black tram electrician with a white beard, coveralls and flat red cap holding a small copper cable, yellow moon. Middle: Dove, tattooed muscular woman with pale skin, cropped lilac buzzcut, nose ring, faded green tank top, strong features, tiny shy smile, fuchsia moon. Middle right: Jin, slim young adult East Asian man with shaggy dark blue hair, freckles, pearl ear stud, cream hood, uneasy expression, aqua moon.
> Bottom row left: Orla, elderly woman with silver hair in a bun in dark green waterproof hood, deep brown eyes and warm creases, coral moon. Bottom middle: a friendly small retro repair robot shaped like a round teal diving bell, a single huge amber lens eye and two side fins, lemon moon. Bottom right: Mako, middle aged ginger man with stubble, weathered smiling face, shaved head, rain droplets, lime safety jacket, one metal ear, blue moon. No visible words or symbols. Keep eyes and chins completely within each individual square.

## ImageGen · venues

[The four venue tiles](../../../assets/nightline/tide/venues.png) supply the travel cards, printed club posters and tape imagery.

> A finished full-bleed square texture atlas of EXACTLY FOUR separate square graphic-novel paintings arranged in a precise 2 by 2 grid. Every picture runs right to its own edge touching the next on the exact central horizontal and vertical axes. No text, captions, letters, logos, UI, white, gutters or borders. Production-ready pictures for an original neon rain soaked cyberpunk harbor RPG; all four are vintage illustrated screenprint covers with thick confident brush pen contours, black shadows, saturated flat color and luminous neon highlights, subtle hatching, print wear and grain. Strong simple central silhouette in each panel even when very small.
> Upper LEFT square: a wide-angle view inside a nightclub carved out of a decommissioned subway station at night. Dramatic huge pink holographic jellyfish above stage and tiny silhouetted DJ with bright short red hair. Banks of speakers, violet laser fans over a crowd, cyan strips in the dance floor reflecting neon, dark arched girders.
> Upper RIGHT square: rain-streaked aerial view of a rooftop wildflower garden with a gorgeous enormous glowing golden manta ray shaped paper kite joyously streaming long orange tails over green vines, satellite dishes, string bulbs, bright turquoise harbor skyline far below, midnight sky.
> Lower LEFT square: a psychedelic iconic concert poster illustration, one enormous luminous graphic fuchsia CYBER JELLYFISH with translucent ribbed bell crown, long swirling cable tentacles circling a vinyl record on dark ink blue, two pale cyan electric arcs, a perfect round hot pink disc behind. No writing.
> Lower RIGHT square: a moody vintage signal room from a lost subway train, close-up of an analog reel-to-reel machine with TWO big shiny ivory tape spools, orange-lit analog meters, knobs, a pair of cyan waveform scopes side by side, a single yellow paper ticket, trailing patch cables, green and gold illumination and rich copper details, centered symmetrical composition.
> Square image. Keep the four images strictly independent. Treat as finished 2D illustrations with intense contrast, rich hand-drawn details and color separation. Do not depict vinyl sleeves, frames or mockups.

## Sound · Afterimage

[Game loop](../../../assets/audio/music/afterimage.ogg) · 128 BPM · 36 bars · 67.5 s. The club's mixer can cue the break. The visual puzzle has its own eight-beat transcription for silent play.

> Original instrumental underground cyberpunk techno, 128 BPM, 4/4. The nightly set at a secret club in a decommissioned subway station beneath the bay. Tight powerful four-on-the-floor analogue kick from beat one, rubbery rolling sub with crunchy midbass audible on a phone, precise shuffled hats and crisp mechanical offbeats, an irresistible syncopated acid synth line; a high, haunting glassy bell motif flickers above the groove like a lost train signal. Minor harmony, dark yet euphoric, warm and physical. A short filtered breakdown halfway reveals glistening dub chords, then a huge clean return. Leave a pocket for game dialogue. Polished spacious stereo studio master with consistent tempo, smooth top, no clipping. No voices, no samples of people, no room or crowd. Continuous DJ loop. Start clean on a downbeat already in groove and carry the same groove through the final bar straight into the first kick, no silence or fade.

## Sound · Skywire

[Game loop](../../../assets/audio/music/skywire.ogg) · 120 BPM · 44 bars · 88 s.

> Original instrumental cyberpunk game score. A solitary hacker rides a maglev board through neon rain to an abandoned rooftop aerial garden. Driving late-night electro techno at a steady 120 BPM. Tight low punchy kick and syncopated breakbeat percussion, dark growling pulsing analog bass sequence, quiet crisp digital ticks like an old relay, a luminous minor-key arpeggio with a wistful distant answering glass bell, lush wide suspended synth chords. Builds from a propulsive muted groove into a soaring but restrained melodic middle then strips back to the original groove. Nimble, secretive and hopeful. Detailed studio stereo, deep clean mix with space for dialogue, controlled treble and low end with a clear midrange for mobile speakers. No vocals or speech, no sound effects or field recordings. Seamless gameplay loop, start in rhythm and continue on the exact same pulse at the end for the next downbeat, no fade or silence.

The original instrumental renders were trimmed to whole bars by ear and by examining kick transients. The loop transitions use a 180 ms overlap with the following phrase and a short edge fade. Gain adjustments were −0.65 dB and +0.25 dB respectively. The game uses its existing music volume and mute controls.

After decoding the stereo 44.1 kHz game loops, the peak and RMS levels measured −5.70 and −16.05 dBFS for Afterimage, and −5.18 and −16.18 dBFS for Skywire. Listen across the loop boundary as well as the first downbeat when changing the masters.

### The four channels

The [mixer](../../../scripts/nightline/tide/soundcheck.gd) cues Afterimage at 36.8 seconds. Four sounds cut from the same original master add a layer the player can change. They start 0.7 seconds into the cue. At 128 BPM, eight beats repeated three times fill 11.25 seconds. The record carries on after the preview ends.

| Channel | Master offset | Length | Edit |
| --- | --- | --- | --- |
| [Floor](../../../assets/audio/tide/floor.wav) | 37.492 s | 325 ms | Low pass at 390 Hz, speed 85% |
| [Tunnel](../../../assets/audio/tide/tunnel.wav) | 43.145 s | 355 ms | 190–1,900 Hz, speed 72% |
| [Door](../../../assets/audio/tide/door.wav) | 39.857 s | 227 ms | High pass at 160 Hz |
| [Rain](../../../assets/audio/tide/rain.wav) | 46.657 s | 215 ms | High pass at 4 kHz, speed 109% |

Keep the four imports as mono, uncompressed 16-bit PCM at 24 kHz. Each beat holds 11,250 samples. The same [strip patterns](../../../scripts/nightline/tide/instrument.gd) drive the lamps and the audio buffers. Each running channel has its own gain on the synchronized stream. The player’s Music slider applies to the whole preview.

### Radio performances

Sound generated six original readings of [the in-game script](../../../scripts/nightline/tide/dialogue.gd). The table gives the keys in `TAKES` and the final files. Auditioned takes were trimmed and level matched. The 24 kHz mono MP3s measure −22.58 to −22.45 dBFS RMS after decoding. The existing Radio control, automatic music attenuation and replay button apply to every recording.

| Role | First recording | Second recording |
| --- | --- | --- |
| Rook | [opening](../../../assets/audio/voice/rook_intro.mp3) | [mix](../../../assets/audio/voice/rook_mix.mp3) |
| Paz | [courier](../../../assets/audio/voice/paz_board.mp3) | [kite](../../../assets/audio/voice/paz_reply.mp3) |
| Sena | [garden](../../../assets/audio/voice/sena_string.mp3) | [ray](../../../assets/audio/voice/sena_ray.mp3) |

### Board motor

The [induction loop](../../../assets/audio/sfx/induction.wav) combines a dry Sound effect with a filtered layer of the project’s existing [harbor rain](../../../assets/audio/sfx/quay.wav). Both sides of the 4.94125 s seam overlap for 310 ms. The result is mono 24 kHz PCM at −17.5 dBFS RMS. The player runs it below the music and adjusts pitch and gain with speed.

> Isolated looping sound effect for a small levitating skateboard motor at steady cruising speed. Our ears ride on the deck next to the motor. A smooth compact magnetic induction whirr with a hint of liquid electric buzz and soft rushing air from two tiny ducted fans. Warm low-mid body clearly audible on a small speaker. Sleek, silky and understated, with a little high-frequency air. Stable low pitch and texture like a very small electric turbine running continuously. Already running in frame one, a constant soft loop, same sound and level at both ends. Dry clean close-up. No revving, no pass-by, no beeps, no pulses, no music, no people, no room noise, no start or stop.

## Second Helpings

Built-in ImageGen, original sheet. The game reads four inset regions from [kitchen.png](../../../assets/nightline/tide/kitchen.png). Teo and Aya work at the two ends of the run. Kettle and the ferry bowl fill the lower row.

> Create one finished SQUARE 1:1 game art sheet for an original hand-inked neon harbor city RPG. EXACTLY FOUR independent illustrations arranged in a precise 2 by 2 square grid. Each of four complete pictures is exactly half of the width and height, square full bleed edge to edge, no gutters, no borders, no text, no writing or watermark. The first three are striking close-up portrait icons from a glorious vintage screenprinted cyberpunk graphic novel. Slight low angle, head and shoulders with expressive faces filling the square, candid intimacy, bold black brush ink contours, rich hand-drawn comic details and confident cel shadows, delicate hatching and paper grain, bright highlights. Behind EACH head a flat huge brightly colored circular moon, beyond it tiny silhouettes of cranes, glowing windows, rain streaks on deep navy harbor sky. Warm faces with strong turquoise and pink rim light, saturated inks. Production quality, cohesive and readable even as an icon.
> Upper LEFT portrait of Teo, male Latino ferry cook aged 25 with warm chestnut brown skin, tousled dark teal curls, a white hat folded like a paper boat, laugh lines, big dark eyes, a red chef scarf and cream apron over a teal work shirt. Crooked affectionate smile, golden moon.
> Upper RIGHT portrait of Aya, a spirited weathered Japanese woman nightshift cleaner in her early 60s with silver bob haircut and blunt bangs, deep smile lines, narrow red cat-eye glasses, one amused eyebrow raised, an orange and navy high-visibility work coat and one old gold earring. Hot pink moon.
> Lower LEFT portrait icon of Kettle, a charming little retro copper and yellow Japanese noodle vending machine robot, a plump rounded cylindrical RED ORANGE cooking pot, a round metal lid for a hat with round brass knob, two brass handles like ears, a glossy horizontal black visor with two large glowing cyan circular eyes. Two little curls of steam escaping from under the lid. Turquoise moon.
> Lower RIGHT a gorgeous close-up illustration of one steaming bowl of ramen on the counter of a night ferry, rich golden broth, three round soft-boiled egg halves, toasted yellow corn and curly noodles, in a deep red enamel bowl with a glowing ivory rim, wooden chopsticks. Through the window behind it, rainy harbor, city lights and a dark turquoise sky. Make the bowl a strong individual icon, a cozy loving moment. No frames. Perfect square 2 by 2 game asset sheet.
