# Suoni e musica: i prompt di ElevenLabs

I suoni del gioco vengono da ElevenLabs (`text_to_sound_effects`, mp3 44,1 kHz; le musiche da
`compose_music`, music_v2). I file originali sono in `assets/source/elevenlabs/` (le alternative in
`alt/`, le musiche in `music/`); `tools/process_audio.py` li porta in `assets/audio/*.ogg` (vedi
CONTINUARE.md, *Pipeline dell'audio*). Le gocce dei Serbatoi non sono di ElevenLabs: sono
«water_drops.wav» di Mystikuum, freesound.org/s/377329, licenza CC0 (nessun obbligo di citarlo).

Lezione: chiesto «grande», «vasto», «rombo», ElevenLabs dà quasi solo frequenze sotto i 250 Hz, che dagli
altoparlanti di un portatile non si sentono. Funzionano consistenze precise e medie: «clearly audible»,
sibilo d'aria, ronzio di neon, griglie che vibrano. Ogni candidato è stato misurato (energia sopra i
250 Hz, salto alla giuntura del loop) e guardato come spettrogramma prima di sceglierlo.

## In uso

- **jump** (0.5 s): Jumping: a quick light whoosh of clothes and a soft boot scuff as a man jumps, close and dry, video game sound, no voice.
- **land** (0.5 s): Landing boots on a metal grate floor, short heavy thud with a faint metallic rattle, close, dry.
- **attack** (0.5 s): Swing of a fast bare-handed punch through the air, short whoosh, close, dry.
- **hit** (0.5 s): Punch impact: a solid bare-fist punch landing on a body, a crisp close-mic'd thwack with a brittle crack, video game hit.
- **kill** (1 s): Killing blow: a repaired humanoid body collapses, hardened resin cracking and shattering, pieces clattering on the floor.
- **hurt** (0.6 s): Hurt: a sharp electric crackle and a jolt through a cybernetic body taking damage, short, no voice.
- **dash** (0.5 s): Dash: a very fast electric whoosh, a sudden burst of speed, short.
- **pickup** (0.6 s): Pickup of a small gold shard: a bright crystalline chime, short and clean.
- **overdrive_on** (1.2 s): Overdrive engaged: a neural implant powering up, a rising electronic hum with a deep heartbeat, time slowing down.
- **overdrive_off** (0.8 s): Powering down: an electronic hum falling in pitch, time returning to normal speed.
- **overload** (1 s): Overload of a neural implant: a harsh static burst, crackling sparks, a short system failure.
- **shoot** (0.5 s): Shot of a small security drone: a short sharp energy bolt zap fired.
- **charge** (0.6 s): Charging: a small security drone charging an energy shot, a rising electronic whine.
- **death** (1.6 s): Death of a cybernetic man: an electronic shutdown, a heartbeat slowing into a flatline tone that fades out, brittle resin cracking.
- **repair** (1.2 s): Repair with liquid gold: molten gold resin poured into a crack and setting, a warm shimmering metallic chime.
- **unlock** (2 s): Unlocking a new ability: a deep resonant golden chime swelling up, a mechanism clicking open, a feeling of awe.
- **deny** (0.5 s): Denied: a short low muted electronic buzzer, access denied, user interface sound.
- **zap** (0.5 s): Zap: a short electric short circuit, a crackle and a pop.
- **wire** (0.5 s): Wire: a thin golden wire shooting out very fast, a bright metallic zip.
- **hook** (0.5 s): Hook: a metal hook catching a steel ring, a sharp ringing clink.
- **clank** (0.5 s): Metallic clang: a fist striking a thick steel armour plate, a bright hard ringing clang, close, video game deflect.
- **valve** (1 s): Valve: a rusty steel handwheel turned by hand, creaking and grinding metal, a clunk at the end.
- **flow** (1.5 s): Flowing water starting to rush through big pipes, a deep gurgle building up.
- **splash** (0.6 s): Splash: a body falling into deep water, a medium splash.
- **spray** (0.5 s): Spray of pressurized acid from a brass nozzle, a short wet hissing burst.
- **sizzle** (1 s): Sizzling acid eating into a stone floor, a bubbling fizz.
- **pressure** (0.7 s): Pressure building up inside a metal tank, a rising hiss that stops abruptly.
- **wreck** (1.5 s): Sputtering broken robot body after a short circuit: intermittent electrical crackles, small sparks and fizzing, dying down.
- **gurgle** (5 s, loop): Gurgling water rising inside a large steel tank, continuous bubbling and churning flow, seamless, no music.
- **amb_ala** (5 s, loop): Clinic hallway at night, clearly audible: buzzing flickering fluorescent tube lights, electrical hum, an air vent hissing softly, a slow water drip into a metal sink, distant machinery. Eerie, seamless loop, no music, no voices.
- **amb_serbatoi** (5 s, loop): Steady soft hiss of air leaking from a pressurised pipe, faint high electric whine of a pump motor, light rattle of a loose metal grate in a ventilation draft, all echoing in a large hollow tiled tank room. Constant, even, clearly audible midrange. No water drops, no dripping, no trickling. Seamless loop, no music, no voices.
- **forge** (5 s, loop): Crackling forge fire, close and clearly audible: steady soft roar of flames with frequent sharp crackles and small pops of burning coal and wood. Even and constant, no big bursts. Seamless loop, no music, no voices.
- **creak** (5 s, due varianti tagliate a 0,1 e 3,3 s): Rusty steel pontoon lifting on rising water: four distinct groaning metal creaks with dull hollow clunks, a pause of silence between each, close, dry, clearly audible. No music, no voices.
- **emerge** (1.2 s): Water streaming off a soaked body stepping out of a tank onto a metal floor: a short rush of falling water and splatter, quick drips. Close, dry, clearly audible, video game sound, no voice.
- **swing** (0.8 s): Whoosh of a body swinging fast through the air on a rope, a smooth rising and falling swoosh with a faint taut wire hum, close, clearly audible, video game sound.
- **monitor** (0.6 s, tenuto il primo dei due bip, 0,22 s): Single short hospital heart monitor beep, one clean electronic tone, close, clearly audible, no echo, no other sounds.
- **flatline** (2.5 s): Hospital heart monitor flatline: one continuous steady electronic tone, clean and constant, close, no other sounds.
- **power_on** (1.2 s, tenuto da 0,36 s: prima c'è un tonfo sotto i 50 Hz): Old CRT monitor powering on: a quick electric thump, then a rising high-pitched whine with a crackle of static, close, clearly audible, video game sound.

### Musiche

- **music_ala** (120 s, strumentale, 120 BPM, riparte da 16,15 s e finisce a 112,16 s): Instrumental dark cyberpunk action score for a 2D pixel-art metroidvania set in an abandoned high-tech clinic where a man wakes up with his body repaired with gold resin, like kintsugi. Driving tempo 120 BPM, D minor, steady and constant tempo throughout. Clinical industrial percussion: tight punchy kicks, metallic snares like surgical steel trays, clicking hi-hats, servo and hydraulic hits, pulsing analog bass arpeggio, tense staccato low strings, cold synth stabs, a sparse piano motif on top. Dark, tense, relentless, propulsive, clearly audible midrange. No vocals, no fade in, no fade out at the end, so it can loop.
- **music_serbatoi** (120 s, strumentale, 112 BPM, riparte da 12,64 s e finisce a 115,49 s): Instrumental dark cyberpunk action score for the flooded reservoirs level of a dark 2D pixel-art metroidvania: the hero fights through pumps and pipes while remembering drowning. Driving tempo 112 BPM, B minor, steady constant tempo with a heavy kick on every beat from start to end. Clinical industrial percussion: deep thudding kicks like a pounding heartbeat, clanging pipe and valve hits, metallic snares, hissing hydraulic hats, a pulsing distorted bass line, tense tremolo low strings, glassy watery synth arpeggios. Dark, tense, submerged, relentless and propulsive, clearly audible midrange. No vocals, no fade in, no fade out at the end, so it can loop.
- **music_serra** (120 s, strumentale, 126 BPM, riparte da 21,98 s e finisce a 113,40 s): Instrumental dark cyberpunk action score for the overgrown tissue-culture greenhouse level of a dark 2D pixel-art metroidvania, where living flesh grows on lab shelves and a caged primate prototype waits at the end. Driving tempo 126 BPM, E minor, steady constant tempo throughout. Clinical industrial percussion mixed with tribal jungle drums: punchy kicks, wooden and metallic hits, fast shakers and clicking hats, pulsing analog bass, aggressive marimba and kalimba ostinato, tense low cello, breathing organic synth textures, glassy lab shimmer. Dark, tense, feral, relentless and propulsive, clearly audible midrange. No vocals, no fade in, no fade out at the end, so it can loop.
- **amb_serra** (5 s, loop): Greenhouse lab interior, close and clearly audible: continuous hiss of a misting system spraying fine water vapour, steady whir of a ventilation fan, buzzing grow lamp ballasts, soft breathing pump of an incubator. Constant, even, loud and clear midrange and high frequencies. No water drops, no dripping, no trickling. Seamless loop, no music, no voices.
- **hiss** (1 s, tenuti 0,6 s, quanto la carica del gatto randagio): Angry robotic cat hiss: a sharp aggressive feline hiss mixed with a hissing burst of compressed air from a small pneumatic valve and a faint electric crackle, close, dry, clearly audible, video game sound. No music, no voices.
- **mew** (0.8 s): A small robotic cat gives one short startled meow, slightly synthetic and metallic like a toy voice chip, with a tiny servo whirr at the end. Close, dry, clearly audible, video game sound. One meow only, no music.
- **growl** (1 s): Robotic tracking dog low menacing growl: a rumbling canine snarl layered with a grinding servo motor and a rattling metal jaw, building for a moment, close, dry, clearly audible midrange, video game sound. No music.
- **bark** (0.6 s): Robotic attack dog lunging: one single harsh aggressive bark with a distorted metallic edge and the snap of steel jaws, close, dry, clearly audible, video game sound. One bark only, no music.
- **roar** (1.5 s): Huge enraged gorilla roar followed by fast heavy chest beating, the chest sounding hollow and slightly metallic like cracked armour plates, close, powerful, clearly audible midrange, video game boss sound. No music, no human voice.
- **lament** (tre prese da 1,6 s unite in `lament.mp3`, tagliate in `lament_1..3`; le bocche del Cantore, al posto delle frasi da tradurre). Misurati, non ascoltati: la 1 e la 2 sono tutte sopra i 250 Hz (centro a 490 e 560 Hz), la 3 ha solo il 37% sopra i 250 Hz e da un portatile si sentirà poco. **Decide l'autore ascoltando.**
  1. A single wordless human wail from a ghostly choir, several hollow voices moaning together in sorrow, falling in pitch, distant hospital reverb, eerie, no words, no music
  2. A short anguished human lament, a woman and men moaning one long vowel together, ghostly and thin like through an old telephone line, slight distortion, no words, no music
  3. A low eerie choir groan rising into a wailing cry, many sad wordless voices at once, hollow, echoing in a tiled hospital room, no words, no music
- **pound** (1 s): Giant gorilla slamming both fists onto a concrete floor: one massive heavy impact, cracking concrete and a short rattle of debris, with a brief electric crackle, close, punchy, clearly audible, video game boss sound. One impact only, no music.
- **grab**, **claw**, **punch**, **slash** (0,5 s ciascuno; i segni d'impatto di `HitFx` sopra Elia, suonano insieme a `hurt`). Misurati, non ascoltati: tutti con più del 75% sopra i 250 Hz e il colpo nei primi 100 ms. **Decide l'autore ascoltando.**
  - grab: Grab: a rusty mechanical hand clamping hard onto a body, a quick creaking metal grip with a sharp clench of fabric and a gritty rust scrape, close, dry, clearly audible midrange, video game sound. One grab only, no music, no voice.
  - claw: Claw slash: sharp steel robot claws raking across a body, three fast scratching swipes with a bright metallic scrape and torn fabric, close, dry, clearly audible, video game hit sound. No music, no voice.
  - punch (terza presa): Steel knuckles punching a body: a sharp crisp crack and a ringing metallic clank of steel on steel, snappy and bright like a hammer hitting a hollow metal plate, tiny electric spark crackle, close, dry, no bass boom, clearly audible, video game hit. One impact at the very start, no music, no voice.
  - slash (seconda presa): Slash impact: a hard resin-coated arm striking a body at the very start, a sharp cutting smack with a brittle crack, then a short airy swish trailing away, close, dry, clearly audible midrange, video game hit sound. No lead-in whoosh, no music, no voice.

## Scartati
- punch v1 (in `alt/`): quasi muto (-47 dB) e tutto sotto i 250 Hz: «Heavy robot punch: a steel android fist slamming into a body, a hard punchy thump with a dull metallic knock and a small electric crackle, close, dry, clearly audible midrange, video game impact. One hit only, no music, no voice.»
- punch v2 (in `alt/`): forte ma con solo il 5% sopra i 250 Hz: «Punch impact: a metal robot fist smacking hard into a body, a crisp sharp thwack with a bright clanking knock of steel knuckles and a short spark crackle, close-mic'd, dry, clearly audible midrange and highs, video game hit. One impact at the very start, no whoosh, no music, no voice.»
- slash v1 (in `alt/`): il colpo arriva a 0,35 s, dopo il fruscio, mentre il suono parte all'impatto: «Slash: a fast heavy sweep of a thick arm cutting through the air and striking a body, a sharp whoosh ending in a wet slap and a brittle crack of hardened resin, close, dry, clearly audible, video game hit sound. One slash only, no music, no voice.»
- amb_serra v1 (in `alt/`): quasi muto, -67 dB: «Humid greenhouse laboratory room tone, close and clearly audible: steady soft hiss of misting nozzles and warm humidifier steam, gentle whirring of a small ventilation fan, faint high buzz of grow lamps, and a soft wet organic creaking of living tissue slowly stretching. …»

- hit (prima versione): «Hitting a body patched with hardened resin: a dull punchy thud with a small brittle crack, close.»
- clank (prima versione): «Clank: a punch bouncing off a riveted steel breastplate, a hard metallic clank.»
- amb_ala v1: tutto sotto i 250 Hz: «Abandoned clinic corridor room tone: low electrical mains hum, distant ventilation, faint fluorescent buzz, an occasional water drip. Dark, calm, seamless ambience, no music, no voices.»
- amb_ala v3: «Laboratory ambience, clearly audible: a medical machine beeping slowly in the distance, fluorescent lights buzzing, ventilation hiss, electrical crackle now and then. Cold, eerie, seamless loop, no music, no voices.»
- amb_serbatoi v1: tutto sotto i 250 Hz: «Room tone of a huge underground water reservoir inside an abandoned clinic: deep low rumble of still water, gentle water lapping against riveted steel tanks, sparse echoing water drips, faint distant electrical hum. Dark, calm, seamless ambience, no music, no voices.»
- amb_serbatoi v2: «Reservoir ambience, close and clearly audible: water gently lapping and sloshing against steel tank walls close to the microphone, distinct echoing water drips plinking into a pool, soft trickling, a faint metallic creak. Calm, dark, seamless loop, no music, no voices.»
- amb_serbatoi v3: usato fino al 19 dicembre, scartato dall'autore (le gocce da vicino «sembrano uno che fa la pipì in un bagno minuscolo»): «Tank room ambience inside a flooded basement, close and clearly audible: soft water sloshing and lapping, small bubbles rising, water drips echoing in a big concrete and steel hall, pipes ticking. Seamless loop, no music, no voices.»
- amb_serbatoi v4: una goccia con eco lunga, ripetuta ogni 5 s: «Cavernous underground cistern, huge empty concrete and steel hall with long reverb: a few single heavy water drops falling from high above into a deep still pool, each drop far apart with a long echoing tail, a very low distant hum. No trickling, no pouring, no running water, no flowing stream. Seamless loop, no music, no voices.»
- amb_serbatoi v5, v6, v8, v11: solo rombo basso: «Deep reservoir hall ambience: slow heavy swells of dark water moving against huge steel tanks far away, occasional single drip echoing in a vast space, metal groaning softly in the distance. Wide, spacious, reverberant. No trickling, no splashing, no running water. Seamless loop, no music, no voices.»
- amb_serbatoi v10: troppo basso: «Old water treatment plant interior, close and clearly audible: buzzing fluorescent tubes, soft hiss of ventilation, gentle hollow metallic ticking of cooling pipes, distant faint slosh of a large tank behind a wall. Even and constant. No dripping, no trickling, no pouring. Seamless loop, no music, no voices.»
- goccia singola v2: fondo rumoroso: «A single heavy water drop falling from high above into a deep still pool inside a vast empty concrete cistern, clear plink followed by a long hollow echo fading out. One drop only.»
- forge v2: quasi solo rombo basso: «Hearth fire in a brick furnace: warm whooshing flames, gentle constant crackling and hissing embers, occasional tiny pops, clearly audible mid and high frequencies. Seamless loop, no music, no voices.»
- creak v1: un tintinnio fitto, non scricchiolii: «Several separate creaks and hollow knocks of a rusty metal float tank bobbing and rising on water, each one short with a small water lap, spaced apart with silence between them, close and clearly audible midrange. No music, no voices.»
- emerge v1: un rivolo continuo, troppo vicino al «bagno»: «Climbing out of water: a person pulls himself out of a pool, water pouring and streaming off wet clothes and splattering onto a stone floor, then a few drips. Close, clearly audible, no voice.»
- swing v2: «Swinging past on a taut thin metal wire: a quick airy swoosh and a soft singing twang of the wire under load, short, close, clearly audible. No music.»
- Le tre musiche calme (in `music/calma/`), sostituite su richiesta dell'autore da quelle d'azione:
  - **music_ala** (120 s, strumentale): Instrumental dark ambient score for a 2D pixel-art metroidvania set in an abandoned clinic where a man wakes up with his body repaired with gold resin, like kintsugi. Slow tempo around 60 BPM, D minor. Sparse felt piano motif, low cello, soft analog synth pad drones, faint tape hiss and distant metallic textures. Melancholic, intimate, cold but with a warm glimmer of hope. Steady mood with no big climax, no drums, no vocals, no fade out at the end, so it can loop.
  - **music_serbatoi** (120 s, strumentale): Instrumental underwater ambient score for the flooded reservoirs level of a dark 2D pixel-art metroidvania: the hero slowly remembers drowning. Slow, around 56 BPM, B minor. Deep sub pulses like a slow heartbeat heard underwater, muffled detuned piano notes, low bowed strings, glassy watery synth textures and soft bubbling, reverberant cavernous space. Uneasy, submerged, quietly tense but restrained, no big climax, no drums, no vocals, no fade out at the end, so it can loop.
  - **music_serra** (120 s, strumentale, riparte da 16 s e finisce a 116 s): Instrumental ambient score for the overgrown tissue-culture greenhouse level of a dark 2D pixel-art metroidvania, where living flesh grows on lab shelves and a caged primate prototype waits at the end. Slow, around 64 BPM, E minor. Warm humid pads, breathing organic textures, slowly swelling and receding like lungs, sparse marimba and kalimba notes with a soft jungle feel, low bowed cello, distant wooden percussion clicks, glassy lab synth shimmer. Eerie, alive, quietly menacing but restrained, no big climax, no drum kit, no vocals, no fade out at the end, so it can loop.
