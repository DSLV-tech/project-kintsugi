# Prompt per gli asset (Gemini)

Prompt usati per generare gli asset di Project Kintsugi con Gemini (Nano Banana).
Ogni prompt va inviato **nella stessa chat**, dopo aver allegato l'immagine di riferimento
dello stile (lo screenshot "LAB 03 - Reanimation Wing") e, per i personaggi, il foglio del
protagonista già approvato. Così stile, scala e luce restano coerenti.

Gli originali scaricati vanno in `assets/source/gemini/`; le versioni pulite per il gioco
(sfondo rimosso, palette ridotta, frame ritagliati) in `assets/sprites/`.

## Blocco di stile (da aggiungere in fondo a ogni prompt)

```text
Highly detailed modern pixel art for a 2D side-scrolling metroidvania, crisp hard pixels,
no anti-aliasing, no blur, limited palette. Dark biopunk clinical-industrial mood: rusted
steel, cracked concrete, damp tiles, dripping water, cold teal shadows, desaturated
grey-greens. Gold (#f2b84b) is reserved for the hero and his kintsugi repairs; hostile
things glow red-orange (#ff5a3c); electricity is pale cyan (#9fe8ff). Light from top-left.
No text, no labels, no UI, no watermark, no frames around the image.
```

Per gli sprite aggiungere anche:

```text
Side view. Same scale in every pose, feet on the same baseline, even spacing.
Plain flat solid #1a1f1e background, no scenery, no ground shadow.
```

Per i fondali aggiungere invece:

```text
16:9, 1920x1080. Background plate only: no characters, no enemies, no UI.
Keep the lower third and the middle band clear and darker so gameplay platforms read on top.
```

## Personaggi

### Protagonista (fatto)

```text
Use the man in the attached reference image as the protagonist design: same face, same short
spiky messy black hair, same olive green military bomber jacket, black t-shirt with the
glowing gold kintsugi crack in an X shape across the chest, dark grey torn cargo trousers,
black combat boots, glowing gold kintsugi seams on his face, neck and forearms. Sprite sheet,
facing right, 6 poses on one row: idle fighting stance, run, jump, falling, punch with gold
sparks, dash leaving a golden afterimage.
```

Animazioni complete (un'immagine per riga, stesso personaggio allegato):

```text
Same character as the attached sprite sheet, identical design and scale. One row of 8 frames
of a seamless RUN cycle, facing right, evenly spaced, feet on the same baseline.
```

Ripetere sostituendo la riga con: `6 frames of a breathing IDLE loop`, `4 frames of JUMP
(crouch, take-off, rising, apex)`, `3 frames of FALL and 3 frames of LANDING`, `5 frames of a
PUNCH combo with anticipation and follow-through`, `4 frames of DOWNWARD STRIKE while airborne`,
`4 frames of DASH`, `3 frames of HURT recoil`, `6 frames of DEATH collapse`,
`4 frames of kneeling REPAIR, gold seams brightening`.

### Nemico: Reject (fatto)

```text
Original enemy, the "Reject": a failed lab graft subject that crawls on the floor. A hunched,
cracked porcelain-white surgical mannequin torso fused onto a rusted four-legged medical
instrument chassis; it walks on four long spindly jointed surgical arms ending in scalpels and
clamps; its cracks are badly repaired with clotted dark red resin leaking orange-red fluid (the
opposite of the hero's clean gold seams); a single glowing red optic lens where the face should
be; trailing IV tubes and loose cables. About two thirds of the hero's height, wider than tall.
Facing left, 5 poses: idle, walk step A, walk step B, lunging scalpel attack, collapsed death.
```

### Nemico: Sentinella (drone)

```text
Original flying enemy, the "Warden": a hovering hospital security drone built from a surgical
operating lamp. A round cracked lamp head with a single red lens in the middle, a rusty
articulated arm hanging below holding a syringe-like charge emitter, two small rotor pods on
the sides, a dangling IV bag with glowing red fluid, cables and torn sterile plastic sheeting.
Smaller than the hero. Facing left, 6 poses on one row: hover A, hover B, charging shot
(lens and syringe glowing hot), firing a red energy bolt, hit recoil, falling apart.
Also draw the bolt projectile alone at the end of the row.
```

### Ritratti per i dialoghi

```text
Two dialogue portraits, square, side by side, same pixel art style. Left: FIRMWARE, the
implanted AI, shown as a calm abstract face made of teal (#7fd6c8) scan lines and medical
waveform glyphs on a dark monitor, clinical and cold. Right: ECO, the memory of the body, a
warm half-faded close-up of the hero's face lit amber (#e8b062), eyes closed, gold seams,
soft and nostalgic.
```

### Dott.ssa Irene Valli — Soggetto Zero

Ritratto per i dialoghi: chat nuova, allegato `hero.png` come riferimento di stile.

```text
Generate an image. Use the attached pixel art ONLY as the reference for style and palette.
A square dialogue portrait, chest up, same crisp pixel art: DOCTOR IRENE VALLI, the chief
surgeon who grafted herself. A woman in her fifties, calm and kind, a faint maternal smile,
dark hair pulled back tight. Her skin is lacquered smooth porcelain white, glossy and too
perfect; around the jaw and one temple hairline cracks show under the lacquer, filled with
black resin, barely visible. A clean white surgical coat buttoned to the neck. Soft warm light
from top-left, pale clinical background. Gentle, convincing and unsettling. No gold anywhere,
no text.
```

### Brando, il sabotatore — Soggetto 13 (C4)

Chat nuova, allegato `hero.png` come riferimento di stile, scala e sfondo.

```text
Generate an image. The attached picture is the hero sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, character scale, spacing and the flat background. Paint a NEW character sheet in the
same style: 4 poses on one row, evenly spaced, same scale as the hero but a head taller, feet on
the same baseline, facing RIGHT, plain flat solid #FF00FF magenta background, no ground, no
shadow, no text. The character is SUBJECT 13, the saboteur: a tall lean humanoid robot rebuilt
from a former mercenary, almost entirely mechanical. Scorched dark gunmetal armour plates over a
black cable musculature; old cracks closed with crude military field welds and steel staples,
NOT gold and NOT glowing; a narrow cracked visor with one faint cold white light; a torn
olive-drab tactical harness with empty pouches, a coil of detonator wire on the hip, a broken
glass shard of his tank still stuck in one shoulder. Calm, patient, dangerous. Poses: 1: standing
still, head slightly tilted, watching; 2: walking; 3: crouched, placing a small charge on the
floor; 4: looking back over his shoulder.
```

### Il proprietario dell'Aurea

Ritratto per i dialoghi: chat nuova, allegato `hero.png` come riferimento di stile.

```text
Generate an image. Use the attached pixel art ONLY as the reference for style and palette.
A square dialogue portrait, chest up, same crisp pixel art: the OWNER of the Aurea company, a
man in his sixties, silver hair combed back, clean-shaven, thin face, calm attentive eyes, an
impeccable charcoal suit with a dark tie, no jewellery. He is lit only from below and the front
by the cold blue-grey glow of CRT monitors, the rest of the face in shadow. Curious, polite,
detached: he is studying something, not angry. Dark plain background. No gold anywhere, no text.
```

Scena del suo ufficio (`[CARD]`, come `intro.png`): stessa chat, allegato anche `intro.png`.

```text
Generate an image, 16:9, same pixel art style as the attached intro card. A dark executive
office high above a flooded coastal city at night, seen through a wide rain-streaked window on
the right. On the left a whole wall of old CRT monitors, many showing static, some showing grainy
green-grey views of ruined underground clinic corridors; one monitor in the middle shows a tiny
figure of a man with glowing gold cracks standing in front of a terminal. The owner, a silver
haired man in a charcoal suit, stands with his back to us in front of the monitors, one hand in
his pocket. Cold blue light, deep shadows. No text, no labels.
```

Lo stesso ufficio con il monitor di Elia spento (`owner_office_off`): chat nuova, allegato `owner_office.png`. Del risultato si usa solo lo schermo, incollato sull'originale.

```text
Edit this image and generate the result, same size and framing, 16:9. Change ONLY one thing: the
monitor in the middle row that shows the man with the glowing golden cracks standing by a terminal
has just been switched off. Its screen is now dark, almost black glass with a faint grey-blue
reflection and one tiny fading white dot in the centre, like an old CRT that has just lost its
signal. Its plastic case stays exactly the same. Everything else stays identical: the other
monitors, the man in the suit, the desk, the window, the rain, the city. Same crisp pixel art. No text.
```

### Immagini dei finali (`ending_gold`, `ending_white`, `ending_crack`)

**Oro**: chat nuova, allegato `intro.png`.

```text
Generate an image, 16:9, a story card for my game in exactly the same pixel art style, palette
depth and layout as the attached card: the painting is a wide band with plain near-black bars above
and below, the bottom bar taller. Scene: dawn after a flood, outside a small old ceramics repair
shop in a sunken Italian coastal town, street half under still water reflecting a pale gold and pink
sky. On the right, worn stone steps climb to the shop door with a small brass bell above it; on the
third step sits a woman in her thirties, dark hair tied back, work apron, looking up at the man. On
the left, seen from behind, the man of the attached card, standing in the shallow water, black hair,
dark t-shirt, torn trousers, thin glowing gold cracks on his arms and neck, a scruffy grey dog with
one gold seam beside him. Repaired bowls with gold seams in the shop window. Quiet, tender. No text,
no letters.
```

Poi, in una chat nuova con quell'immagine allegata, il cane come Chiodo:

```text
Edit this image: change only the dog. Make it a lean, short-haired, dark brown mongrel with pointed
half-folded ears, a longer muzzle and a few thin gold seams on its flank. Keep everything else
identical.
```

**Bianco**, stessa chat:

```text
Edit this image into another card: same street, shop, woman on the steps and dark bars. Remove the
dog. Cold white overcast light, grey water, no gold anywhere. The man now wears plain white clothes,
has smooth porcelain-white skin with no cracks, and walks past the steps toward the right, in
profile, looking straight ahead, not noticing her.
```

**Crepa**, stessa chat:

```text
Generate a new image, 16:9, a third card in the same pixel art style with the same plain dark bars
above and below. Scene: inside the ceramics repair shop, close view of a worn wooden workbench at
night, one warm lamp. The hands and forearms of the same woman, sleeves rolled up, no face visible,
mend a porcelain cup that was broken into many pieces: with a fine brush she lays bright gold along a
crack shaped like an X on the cup. Some shards still wait on a cloth, beside a small dish of gold.
Behind, dark shelves and a window with rain. Quiet, sorrowful, tender. No text.
```

### Nemico: androide dell'Aurea (primo modello)

Chat nuova, allegato `reject.png` come riferimento di stile, scala e sfondo (come il Lavandaio).

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, size of each pose, spacing, framing and the flat #FF00FF magenta background. Paint a
NEW sprite sheet in exactly the same layout: 6 poses on one row, evenly spaced, same scale, feet
on the same baseline, all facing LEFT, plain flat solid #FF00FF magenta background, no ground, no
shadow, no text. The new enemy is the AUREA ANDROID, mark one: the first machine built AFTER the
clinic collapsed, sent down to test the hero. A slim humanoid as tall as the hero, smooth clean
off-white polymer shell plates with thin dark seams, matte grey joints, no rust, no damage, no
resin: it looks brand new and out of place in the ruins. A smooth faceless head with one
horizontal red-orange (#ff5a3c) optic slit; a small antenna on the back of the head (it is
transmitting). Precise and mechanical. Poses: 1: standing guard; 2, 3: a quick light run;
4: wind-up, one forearm folding open into a short blade; 5: lunging slash; 6: hit, shell plates
cracking, sparks of pale cyan.
```

**Secondo foglio**, file `android_b.png`: chat nuova, allegato `android.png` (le sei pose qui sopra).

```text
Generate an image. The attached picture is the approved sprite sheet of a boss from my 2D pixel-art side-scroller: the AUREA ANDROID, mark one, a slim faceless off-white polymer humanoid with grey joints, one horizontal red-orange (#ff5a3c) optic slit, a small antenna on the back of the head and a steel blade that folds out of its forearm. Paint 6 MORE poses of this SAME character on one new sheet: exactly the same design, size, proportions, colours, pixel density, light from top-left, facing LEFT as in the reference, and the same flat #FF00FF magenta background, so the new poses can be mixed frame by frame with the old ones. 6 poses on one row, evenly spaced, same scale as the reference, feet or lowest point on one shared baseline, each pose fully separated from the next by clear magenta space, no ground, no shadow, no text, no gold. Pose 1: standing guard, a second breathing pose of the reference's first pose. Pose 2: crouched very low like a compressed spring, both hands near the floor, optic flaring, about to leap. Pose 3: in the air, knees tucked, both arms raised over its head with the forearm blade pointing straight down. Pose 4: landed on one knee, the forearm blade driven down vertically at its feet, body bent over it, stuck. Pose 5: the blade arm drawn far back behind its shoulder, body twisted, about to slash. Pose 6: a wide horizontal slash at waist height, blade arm swept forward to the left, a short pale crescent trail right behind the blade.
```

**Terzo foglio**, file `android_c.png`, stessa chat (la prima richiesta, più lunga, si è persa: ricaricare la pagina e rimandarla più corta).

```text
Generate an image: a new sheet with 6 MORE poses of this SAME character, same rules, same scale, same style, facing LEFT, flat #FF00FF magenta background, one row, feet on one baseline, clear magenta space between poses, no ground, no shadow, no text, no gold. Pose 1: running, passing step: one straight leg under the body, the other knee lifted. Pose 2: running, opposite stride: the FAR leg stretched forward, the near leg kicked back. Pose 3: overreached after a missed lunge: bent far forward, front knee deep, blade arm low with the blade tip touching the floor in front. Pose 4: pulled off balance to the left, stumbling on one foot, both arms flung back. Pose 5: on both knees, head down, arms limp, chest shell cracked with pale cyan (#9fe8ff) sparks. Pose 6: switched off, lying flat face down, a few shell plates loose beside it, optic dark.
```

Le due pose di corsa sono venute quasi uguali: la corsa sta in un foglio suo, `android_run.png`, chat
nuova con allegato `android_c.png`.

```text
Generate an image. The attached picture is a sprite sheet of a robot character from my 2D pixel-art side-scroller. Paint a new sheet with a 4-frame RUN CYCLE of this SAME robot: exactly the same design, size, proportions, colours, pixel density and light, facing LEFT, flat #FF00FF magenta background, 4 poses on one row, feet on one baseline, clear magenta space between poses, no ground, no shadow, no text, no blade. The four silhouettes must be clearly different. Pose 1: legs together, standing tall on one straight vertical leg, the other knee lifted high in front of the hips. Pose 2: legs split wide like open scissors, front leg reaching far left, back leg reaching far right on its toes. Pose 3: legs together, on one vertical leg, the other foot tucked behind the standing knee. Pose 4: legs split wide, with the arms swapped compared to pose 2.
```

### Nemico: gatto da corsia

Chat nuova, allegato `reject.png` come per gli altri nemici.

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. The new
creature is the WARD CAT: an old pet-therapy robot cat left behind in the ruined clinic, a
little smaller than the reference creature, knee-high to the hero. A worn grey synthetic fur
skin torn in patches showing a dull steel frame and wires underneath, one ear missing its fur,
a cracked plastic collar tag, two round amber-green LED eyes, one flickering. Thin and feline,
long jointed tail. Poses: 1: sitting, tail curled; 2, 3: trotting; 4: arched back, hissing,
eyes turning red-orange (#ff5a3c); 5: leaping claw swipe; 6: hit, fur skin tearing, pale cyan
sparks.
```

### Nemico: cane da traccia dell'Aurea

Stessa chat del gatto, allegato `reject.png`.

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. The new
creature is the AUREA HOUND: a brand-new robot tracking dog sent down by the Aurea company,
the same clean design language as an off-white corporate android: smooth off-white polymer
plates with thin dark seams, matte grey joints, no rust, no fur. Lean and fast, as long as the
hero is tall, waist-high. A narrow faceless snout with a horizontal red-orange (#ff5a3c) sensor
slit and small sniffing vents; a short antenna on the neck (it is transmitting). Poses: 1:
standing, snout low, sniffing; 2, 3: galloping; 4: crouched, ready to pounce; 5: lunging bite;
6: hit, plates cracking, pale cyan sparks.
```

### Chiodo: secondo foglio, canile, pavimento lucido, fasci della Soglia

In uso: `dog_b`, `kennel`, `floor_polish`, `fx_soglia`. Account Pro, modello Neon.

**`dog_b.png`**, chat nuova, allegato `dog.png`:

```text
Generate an image: 6 new poses of the exact same dog as in the attached sprite sheet, for my 2D
pixel-art side-scroller. Same dog: scruffy grey-brown fur, folded ears, leather collar, rusty steel
back plate, steel hind leg, thin glowing gold seams. Same pixel art style, pixel size, scale, palette
and light. One single row, evenly spaced, clearly separated, feet on one shared baseline, all facing
RIGHT, plain flat solid #FF00FF magenta background, no ground, no shadow, no text, no sparks. Poses:
1: standing still, calm, exactly like the second pose of the attachment. 2: lying down flat on his
belly, front paws stretched ahead, muzzle resting on the paws, eyes open and sad, tail on the floor.
3: the same lying pose, eyes closed, ears lower. 4: standing with the head down, nose close to the
floor, sniffing, tail raised and wagging. 5: standing firm on four legs, head raised, mouth open,
barking upwards, tail straight. 6: recoiling: weight thrown back on the hind legs, one front paw
lifted off the floor, ears flat, head low, wary.
```

**`kennel.png`**, chat nuova, allegato `assets/art/bg_sfioratore.png`:

```text
Generate an image. The attached picture is a room of my 2D pixel-art side-scroller: use it ONLY as
the reference for pixel art style, pixel size, palette and mood. Paint ONE single prop, side view,
straight on, flat bottom, centred, on a plain flat solid #FF00FF magenta background, no ground, no
shadow, no text, no letters, no numbers. The prop is an OLD LABORATORY DOG KENNEL from an abandoned
clinic: a low, sturdy hutch of stained concrete and riveted rusty steel plates, about one and a half
times as wide as it is tall, with a slightly sloping sheet-metal roof. On its front one wide dark
arched opening; its solid steel door hangs open and bent on one hinge at the left side. Inside, a
worn grey blanket and a little dirty straw spilling out over the threshold. A dented steel water bowl
on the floor at the left. A short broken chain hangs from a ring beside the opening, its last link
snapped. A small blank enamel plate over the arch. Damp stains, a bit of moss, faint warm light from
the left. No dog, no bars, no grate, no gold.
```

**`fx_soglia.png`**, stessa chat del cane, nessun allegato. La pozza di luce ai piedi copriva Chiodo:
annerita nella copia di lavoro (l'originale è in `raw/`).

```text
Generate a new image, unrelated to the dog but in the same crisp pixel art style with hard-edged
pixels. An effects sheet for my 2D side-scroller on a flat pure black background: exactly 2 frames
side by side, widely separated by black, no text. Each frame is one tall perfectly vertical shaft of
blinding clinical white light, nearly the full height of the image and about one fifth as wide as it
is tall, straight parallel sides, same width from top to bottom. A bright white core, pale icy
blue-grey towards both edges, drawn as a few hard vertical bands with dithered pixels between them,
tiny bright dust specks floating inside, a flat bright pool of light where it lands at the very
bottom. The two frames are the same shaft with slightly different bands and specks, so they can
alternate and shimmer. No lamp, no floor, no colours other than white and pale blue-grey.
```

**`floor_polish.png`**, chat nuova senza allegati (nella chat del canile Gemini ha rifiutato due volte):

```text
Generate an image: a pixel art game prop for a 2D side-scroller, crisp hard-edged pixels, limited
palette, on a plain flat solid #FF00FF magenta background. The prop is one long horizontal strip of
mirror-polished steel floor, seen straight from the side, a clean rectangle about nine times as wide
as it is tall, centred. Cold blue-grey steel, a bright almost white line along the top edge, a few
crisp diagonal reflections of white ceiling lamps on its face, one flush screw near each end. Brand
new and spotless. No rust, no text, no shadow, nothing else in the picture.
```

### Compagno: il cane prototipo

In uso: `dog.png`, elaborato in `assets/art/dog.png` per Chiodo (vedi CONTINUARE.md).

Stessa chat del gatto e del cane da traccia, allegato `hero.png` (è un alleato: stile e oro dell'eroe).

```text
Generate an image. Use the attached hero sprite sheet ONLY as the reference for the pixel art
style, palette, light from top-left and scale. Paint a NEW sprite sheet: 6 poses on one row,
evenly spaced, same scale as the hero, feet on the same baseline, all facing RIGHT, plain flat
solid #FF00FF magenta background, no ground, no shadow, no text. The creature is the hero's
companion: an OLD PROTOTYPE DOG from the same reanimation project as the hero, a medium-sized
lean mongrel, waist-high to the hero, half real dog and half old machinery: patchy dark grey
fur, a rusted steel brace along the spine and one mechanical hind leg, and glowing GOLD (#f2b84b)
kintsugi crack seams across the muzzle, one shoulder and the flank, exactly like the hero's.
Warm, loyal, a little wary, one ear bent. Poses: 1: sitting, looking up; 2, 3: trotting;
4: crouched, growling, gold seams brighter; 5: leaping bite; 6: hit, yelping, gold sparks.
```

## Oggetti interattivi

```text
Sprite sheet of game props on one row, all at the same scale as the hero:
1) "Resin cradle": a medical bed-tank of rusted steel filled with glowing amber resin, tubes
   on both sides (checkpoint).
2) "Graft altar": a cracked concrete surgical pedestal with a hovering golden graft implant
   above it, gold light leaking from cracks.
3) "Wall terminal": an old beige-grey hospital computer terminal on a pedestal, teal-green
   CRT screen with scrolling lines, keyboard, cables.
4) "Arc barrier": two rusted electrode pylons with a vertical wall of pale cyan electricity
   between them.
5) "Conductive fragment": a small faceted shard of gold-amber metal, glowing (pickup), shown
   in 4 rotation frames.
```

### Memoria di ECO (coccio della tazza, fatto)

Allegato `fragments.png` come riferimento di stile, scala e sfondo, in una chat nuova:

```text
... Use it ONLY as the reference for style, size of each object, spacing, framing and background.
Paint a NEW sprite sheet in exactly the same layout ... of a 'memory shard': a small curved
fragment of a broken white porcelain teacup, with a thin glowing gold kintsugi seam ...
The 6 frames show it slowly turning around its vertical axis, like the reference ...
```

Ridotto a 28 texel di altezza, l'oro sottile si mescola al bianco e diventa beige. Servono due
correzioni: prima "one bold blue line under the rim", poi "REMOVE all the gold seams and paint
just ONE single gold seam ... as thick as the blue rim line". Le tappe sono in
`raw/kintsugi_gemini_memory*.png`; la finale è `raw/kintsugi_gemini_memory_seam.png`.

## Tileset

```text
Pixel art tileset sheet for a side-scrolling platformer, 32x32 tiles on a strict grid with
1 px gaps, flat #1a1f1e background. Rows: (1) cracked clinical concrete wall/floor block set:
top-left, top, top-right, left, center, right, bottom-left, bottom, bottom-right, plus 3
center variants with stains and rebar; (2) the same blocks with white damp ceramic tiles and
rust streaks; (3) rusted steel grating catwalk: left end, middle, right end, plus truss
underside pieces; (4) electrified fluid pool surface, 4 animation frames, dark teal liquid
with pale cyan arcs; (5) small decor: pipe segments, cable bundles, drip stains, broken tiles.
Tiles must repeat seamlessly.
```

## Fondali (uno per stanza)

### Vasca di Risveglio (lab)

```text
Background of a reanimation lab where the hero wakes up: rows of tall cylindrical glass
reanimation tanks with murky yellow-green fluid, one broken and drained, surgical lamps, cable
bundles hanging from the ceiling, tiled walls with rust streaks, a red emergency alarm light,
cold teal shadows and one warm lamp.
```

### Condotti di Drenaggio (ducts)

```text
Background of flooded drainage ducts under the clinic: huge rusted pipes and valves, brick
sections exposed behind broken concrete, dripping water, puddles reflecting faint cyan light,
grates, dark tunnel depth in the distance.
```

### Sala di Contenimento (contain)

```text
Background of a containment hall: tall chamber with sealed specimen cells behind cracked
reinforced glass, warning stripes, a collapsed walkway, overgrown organic tissue creeping on
the walls like roots, pale cyan electrical arcs from damaged conduits, red warning lights.
```

### Officina di Saldatura (workshop)

```text
Background of a welding workshop used to repair grafts: workbenches with tools and prosthetic
limbs, a large furnace glowing warm gold, molds and crucibles of molten gold, sparks, chains
and hoists, soot-stained walls. The warmest room of the game but still dark.
```

### Archivio Clinico (archive)

```text
Background of a clinical archive: endless rows of rusted filing cabinets and server racks,
loose patient files scattered, a flickering teal monitor wall with corrupted data, dust in
light beams, quiet and melancholic.
```

### Correzione di scala dell'archivio (modifica in tre passaggi, fatta)

Allegato `bg_archive.png`, in una chat nuova. Ogni passaggio parte dall'immagine precedente:

```text
Edit the attached image. It is a background plate for a 2D pixel-art side-scroller; the player
character is only about 12% of the image height, so the furniture on this wall is far too big
for him. Make these objects HALF their current size (half the width and half the height), each
staying centred where it is now: (1) the big wall of filing-cabinet drawers ... (2) the cluster
of CRT monitors ... (3) the clipboards and pinned papers. Where the objects shrink, continue the
same tiled wall behind them. Keep everything else exactly identical: ... No new objects, no text.
```

```text
Good, the filing cabinet is right now. Edit your last image again: make the two clipboards and
the loose pinned papers HALF their current size ... and the whole monitor cluster two thirds of
its current size ... Also remove the green moss and slime you added, so the wall has the same
grey-teal colours ... as in my original image. Keep everything else exactly identical ...
```

```text
Much better, the colours and the monitors are right now. One last change: the paper sheets and
clipboards are still too big. Replace them with much smaller ones: every single sheet or
clipboard must fit inside ONE wall tile. Keep them in the same two spots ... Keep everything
else exactly identical to your last image ...
```

Gemini ignora "a metà" sugli oggetti piccoli. Funziona invece un riferimento concreto preso dall'immagine stessa ("dentro UNA piastrella").

### Correzione di scala dell'officina (modifica in tre passaggi, fatta)

Allegato `bg_workshop.png`, in una chat nuova:

```text
Edit the attached image. ... Make these objects HALF their current size ..., each staying
centred where it is now: (1) the pegboard ... together with everything hanging on it ...: once
halved, the whole pegboard should be about as wide as the glowing fire opening of the furnace
on the left; (2) the wooden shelf on the right together with the jars and oil cans ...
Keep everything else exactly identical: the brick furnace and its fire, chains and hooks, ...
```

Poi "about TWO THIRDS of their current size" per pannello e mensola, e infine solo la mensola:
"the whole shelf is only about two thirds as wide as the pegboard, clearly narrower".

### Serbatoi della Piena (cinque fondali, fatti)

Una sola chat, con allegato `bg_ducts.png` come riferimento di stile. Il primo prompt fissa le regole,
i successivi le ripetono ("same rules") e cambiano solo il tema. Ogni immagine è in
`raw/kintsugi_gemini_bg_<stanza>_wall.png`.

```text
Generate an image. The attached picture is a background plate from my 2D pixel-art side-scroller.
Use it ONLY as the reference for the pixel art style, palette, lighting, level of detail and 16:9
framing. Paint a NEW background plate in exactly the same style (...), strict flat side view,
orthographic, NO perspective, NO floor, NO ground, NO ledges, NO platforms, NO pillars in the
foreground, NO depth: only the vertical back wall seen straight on, filling the whole image edge to
edge. Scale: the player is only about 12% of the image height, so every object on the wall must be
small accordingly. Theme: ... The lower third of the image is plain darker ... wall, nothing
standing on any floor. No water surfaces, no people, no text, no numbers, no readable writing, no labels.
```

Temi:
- **Sfioratore:** cemento gettato, tre o quattro linee d'acqua orizzontali con alghe secche, una bocca di troppopieno sbarrata in alto al centro, due tubi di scarico, una lampada protetta in alto a sinistra.
- **Vasca di decantazione:** piastrelle bianco-grigie macchiate a fasce come strati di sedimento, quattro bocche di immissione in alto con colature di ruggine, un passo d'uomo rivettato, un neon freddo.
- **Sala pompe:** mattoni anneriti in basso, lamiere rivettate rosso sangue di bue in alto, un collettore con flange e tre saracinesche, tre manometri, un quadro elettrico con spie, un lampeggiante rosso.
- **Galleria dei serbatoi:** il fronte di tre grandi serbatoi d'acciaio rivettati, ognuno con un tubo di livello in vetro pieno d'acqua torbida a un'altezza diversa.
- **Cisterna:** mattoni bagnati con una fila di archi ciechi, molte linee d'acqua, una grata in alto al centro con un raggio di luce fredda che si spegne prima di metà parete.

L'asta graduata chiesta per Sfioratore e Cisterna, in gioco, sembrava una scala a pioli. Tolta con
una modifica ("Remove ONLY that vertical depth scale and continue the same brick wall ... Keep
everything else exactly identical"): Gemini ha cambiato solo quelle colonne. Le versioni finali sono
`raw/kintsugi_gemini_bg_sfioratore_nogauge.png` e `raw/kintsugi_gemini_bg_cisterna_noscale.png`.
Da evitare nei fondali: qualunque cosa a pioli o a gradini (aste, scale, grate verticali).

### Serra dei Tessuti (cinque fondali)

Una chat nuova sull'account Pro, con allegato `assets/source/gemini/bg_sfioratore.png` come
riferimento di stile. Stesso prompt dei Serbatoi qui sopra, con il tema al posto di «...».
Le immagini vanno in `assets/source/gemini/bg_<stanza>.png`. Niente a pioli o a gradini.

Temi:
- **Camera stagna:** una paratia d'acciaio rivettata con un portello rotondo chiuso al centro
  della parete, condensa che cola, due manometri, un pannello dell'umidità con una spia verde
  smorta, piastrelle che in basso diventano muschio, aria calda e velata.
- **Vivaio:** scaffali di vetro lungo la parete con vassoi di coltura da cui escono masse di
  tessuto rosa pallido, venato; filamenti di tessuto che strisciano sulle griglie di ventilazione;
  lampade da coltivazione bianche e fredde, una spenta.
- **Laboratorio delle colture:** file di barattoli cilindrici con campioni di tessuto in un
  liquido torbido, due incubatrici con oblò appannati, tubi di gomma, cappa aspirante, piastre
  di coltura impilate su una mensola alta.
- **Pozzo delle radici:** la parete di un pozzo di cemento, crepata, invasa da grosse radici
  carnose e irregolari che scendono dall'alto e da tubi spaccati; gocce; una luce fioca dall'alto.
- **Recinto:** parete di cemento armato di un recinto per primati, con graffi profondi, un murale
  sbiadito di alberi della giungla (arricchimento ambientale), uno sportello del cibo, palme in
  vaso morte, un cancello d'acciaio chiuso a sinistra, una lampada calda tremolante.

### Ala di Rianimazione (tre fondali, fatti)

Una chat nuova sull'account Pro, con allegato `assets/source/gemini/bg_sfioratore.png` come
riferimento di stile. Stesso prompt dei Serbatoi; il secondo e il terzo ripetono «same rules».
Originali in `raw/kintsugi_gemini_bg_<stanza>.png`. Niente oro, niente a pioli o a gradini.

Temi:
- **Varco di Sicurezza:** parete di un posto di controllo ospedaliero abbandonato: finestra
  blindata della guardiola con vetro scuro e veneziane piegate, sei piccoli monitor di
  sorveglianza con statica verde acqua, lettore di badge con una spia rosso-arancio, strisce di
  pericolo gialle e nere sbiadite su pannelli d'acciaio, un neon spento e uno freddo che sfarfalla.
- **Corsia dei Letti:** piastrelle grigio-verdi, cinque testate a muro uguali e distanziate (prese
  d'ossigeno, campanello, gancio, cartellino del nome con segni di pennarello illeggibili), binario
  delle tende con tende chiare strappate, neon quasi tutti spenti, cavi penzolanti.
- **Ala di Rianimazione:** la parete centrale: un grande monitor verde con la linea piatta e una
  firma scarabocchiata, cancellata e riscritta (solo anelli di luce, nessuna lettera), due armadietti
  dei defibrillatori, cavi arrotolati dal soffitto, una tenda strappata. Quieta, fredda, vuota.

### Centralino (sei fondali, fatti)

Una chat nuova sull'account Pro, con allegato `raw/kintsugi_gemini_bg_corsia.png` come riferimento di
stile. Primo prompt con le stesse regole dei Serbatoi; gli altri ripetono «same rules and same style».
Originali in `raw/kintsugi_gemini_bg_<stanza>.png`. Niente oro, niente a pioli o a gradini. Due
richieste si sono perse o fermate (Gemini ha risposto che aveva finito le chiamate allo strumento):
basta rimandarle più corte.

Temi:
- **Dorsale dei Cavi:** cemento e piastrelle grigio-verdi, tre canaline d'acciaio con fasci di cavi
  telefonici neri e grigi, qualche ansa che pende, tre scatole di derivazione aperte con fili colorati
  sfilacciati, una lampada in gabbia con luce calda.
- **Sala di Smistamento:** fila di armadi di relè grigi contro il muro, morsettiere e ponticelli
  colorati incrociati, piccole spie tonde, un orologio crepato senza numeri, un neon freddo in alto.
- **Studio di Valli:** boiserie scura sotto, carta da parati crema sbiadita sopra, una libreria di
  raccoglitori, due tavole anatomiche del sistema nervoso, un diploma con righe vuote, una bacheca di
  foto e appunti illeggibili, un telefono a muro con la cornetta che pende dal filo, un'applique calda.
- **Il Centralino:** un grande quadro da operatrice incassato nel muro, cornice di legno, griglia di
  jack con spie, cordoni che pendono ad anse, tre cuffie appese a ganci, poche spie ancora azzurre.
- **Sala delle Linee:** due file di scatolette di linea grigie identiche, ognuna con spia e cornetta
  appesa sotto, alcune cadute e penzolanti; poche spie azzurre accese, ragnatele.
- **Quadro Generale:** arena del Cantore. Due quadri elettrici ai lati (interruttori, coltelli,
  manometri), cavi che salgono e convergono in alto al centro; il centro più calmo e scuro, con una
  bruciatura a raggiera dove pende il nodo, poche scintille azzurre, due lampade rosse in gabbia in alto.

### Vasca di Bonifica e Deposito degli Scarti (fatti)

Prima usavano i fondali della Sala Pompe e dell'Officina. Una chat sull'account Pro: per la Bonifica
allegato `raw/kintsugi_gemini_bg_pompe_wall.png` con il prompt dei Serbatoi; per gli Scarti, nella
stessa chat, allegato `raw/kintsugi_gemini_bg_workshop_wall.png` con «same rules, but now use this
newly attached picture as the style reference». Originali in `raw/kintsugi_gemini_bg_<stanza>.png`.

Temi:
- **Vasca di Bonifica:** cemento corroso dall'acido, colature giallo-verdi da tre bocchette in alto,
  due vasche d'acido rivettate incassate nel muro con portelli tondi e spie verdi, tubi con volantini,
  un cartello di pericolo con solo il pittogramma, una lampada rossa in gabbia in alto a destra.
- **Deposito degli Scarti:** scaffali di parti di androidi scartate (braccia, mani, maschere bianche
  crepate, cavi), busti appesi a catene e ganci, cassette con una X rossa, una lampada rossastra in
  alto a destra, mattoni a vista dove l'intonaco è caduto. Niente figure umane intere.

### Camera di Calata (fatto)

Arena dell'Androide Modello 1, `bg_calata.png`: chat nuova, allegato `bg_pompe.png`, prompt dei
Serbatoi. Originale in `raw/kintsugi_gemini_bg_calata.png`. Tema:

```text
Theme: a lowering shaft in a flooded underground clinic: old stained concrete and riveted grey plates; at the top centre a wide square shaft opening with cold white light falling from above and fading before mid-wall, one new steel cable with a hook hanging from it; fixed to the wall just right of centre, a small clean off-white drop capsule, narrow, open and empty, with loose clamps and one tiny red-orange lamp, clearly brand new against the ruined wall; some water stains, two thin pipes, a caged dead lamp on the left. The lower third of the image is plain darker stained concrete, nothing standing on any floor. No ladders, no rungs, no gold, no water surfaces, no people, no text, no numbers, no labels.
```

Dal pavimento si vede solo la metà bassa del fondale: la capsula restava fuori. Modifica nella stessa
chat (versione finale `raw/kintsugi_gemini_bg_calata_low.png`):

```text
Edit this image: move ONLY the off-white drop capsule and the hanging hook lower on the wall. The capsule's centre must be at 65% of the image height, over the plain lower wall and across the horizontal riveted beam, same size, and the cable longer so its hook hangs at 60% of the image height. Continue the same wall where the capsule was. Keep everything else exactly identical.
```

### Atti IV e V (otto fondali, fatti)

Atto IV: una chat sull'account Pro con allegato `bg_varco.png` come riferimento, poi «same rules».
Atto V: Gemini ha rifiutato due volte il Reparto Bianco nella chat lunga («sono solo un modello
linguistico»); funziona chiamandolo «pristine all-white futuristic clinic» e, per le ultime due, in
una chat nuova con allegato `bg_atrio_bianco.png`. Due richieste si sono perse (nessuna risposta dopo
5 minuti, sparite ricaricando): basta rimandarle più corte. Originali in `raw/kintsugi_gemini_bg_<stanza>.png`.

- **Settori di Servizio:** il primo corridoio pulito: acciaio spazzolato, luci bianche a striscia, oblò blindati sul buio, uno schermo acceso con **il logo dell'Aurea** (esagono bianco: deciso dall'autore), telecamere.
- **Avamposto di Brando:** lo stesso acciaio ammaccato e bruciato: terminale sventrato con la nota, cariche disinnescate col nastro, casse di munizioni su una mensola, un telo, una lampada da lavoro calda.
- **Sala dei Moduli:** parete di cassettini d'archivio, alcuni aperti con moduli, due proiettori in alto, un braccio-timbro piegato.
- **Ascensore di Servizio:** parete della cabina: acciaio rivettato, luci d'emergenza rosse nel fumo, interfono, indicatore dei piani senza numeri.
- **Sala di Collaudo:** nicchie di ricarica vuote per androidi con morse e luce azzurra, due torrette spente, una finestra d'osservazione.
- **Atrio del Reparto Bianco:** pannelli bianchi lucidi senza una crepa, una fascia di luce, porta scorrevole, un sensore, il logo dell'Aurea in rilievo bianco su bianco.
- **La Soglia:** una fila di sensori tondi con lenti azzurre, tre pannelli di luce accecanti, una linea di scansione.
- **Sala Operatoria Centrale:** la grande lampada scialitica accesa, due bracci chirurgici piegati, un monitor con la linea piatta, crepe sottili nella lacca con resina nera sotto.

### Passerelle per ala (fatte)

Una chat con allegato `catwalk_strip.png` (la passerella arrugginita delle prime stanze). Prompt base:
«Paint a NEW version of this exact same catwalk: same size, same position in the frame, same
proportions and same structure (bolted end plates, grated deck, truss with evenly repeating bays),
same pixel style, flat pure magenta background around it and through the gaps. Only change the
material and dressing. Keep every bay identical so it can repeat.» Poi il tema:

- **Serbatoi della Piena** (`catwalk_serbatoi`): acciaio zincato macchiato d'acqua, alghe che colano dal traliccio, gocce sotto il piano.
- **Serra dei Tessuti** (`catwalk_serra`): tessuto rosa venato che avvolge il traliccio, radici pallide che pendono.
- **Centralino** (`catwalk_centralino`): passerella portacavi, fasci di cavi telefonici neri fascettati, anse che pendono, isolatori di porcellana sulle piastre.
- **Ala di Rianimazione** (`catwalk_rianimazione`): smalto verde ospedaliero scrostato, nastro bianco e rosso sulle piastre, tubicini da flebo lungo il traliccio.
- **Settori di Servizio** (`catwalk_settori`): acciaio canna di fucile nuovo, niente ruggine, una striscia LED bianca fredda lungo il piano.
- **Reparto Bianco** (`catwalk_bianco`): pannelli e traliccio laccati di bianco lucido, puliti, solo qualche crepa sottile con il nero sotto.

Le ali senza una voce in `CATWALKS` (Ala di Risveglio) usano ancora `catwalk_strip`.

### Volantino pubblicitario dell'Aurea (fatto, non ancora nel gioco)

Chat nuova sull'account Pro, allegato `raw/kintsugi_gemini_bg_settori.png` (stile e logo sul monitor).
Volantino verticale 3:4, visto dritto, palette bianco, grigio e azzurro freddo, niente oro.
**Tutte le scritte in un font bitmap a pixel**, dello stesso passo del disegno. Pubblicizza ciò che
l'Aurea vende, la rianimazione: una vasca di vetro con un paziente addormentato nel fluido azzurro, il
logo sul vetro, un'infermiera androide con una cartella. Scritte: AUREA; **UNA SECONDA VITA.**;
CONSENSO GARANTITO (la bugia della trama); ISTITUTO RICOSTRUTTIVO. Originale in
`raw/kintsugi_gemini_volantino_aurea_b.png`, copia in `volantino_aurea.png` (864 × 1152). La prima
prova (vaso bianco, «NESSUNA CREPA.», scritte non a pixel) è in `raw/kintsugi_gemini_volantino_aurea.png`.

### Galleggiante (fatto)

Nella stessa chat. Elaborato con larghezza fissa (`"width"` nel manifest): tre tile come ogni `ggg`.

```text
A single game prop sprite in the same pixel art style and palette as your images (...). A small
FLOATING PONTOON for the flooded reservoir, seen strictly from the side, orthographic, no
perspective, no top surface visible: a flat deck of rusty steel grating with a riveted edge on top,
and under it one long sealed riveted steel float tank with rounded ends, faded teal-grey paint
flaking off, rust blooms, lime crust, and a dark green algae line along its lower half where it
sits in the water. The whole object is about four times wider than tall, perfectly horizontal and
symmetrical, centered, filling about 80% of the image width. Plain flat solid #FF00FF magenta
background, no water, no shadow, no reflection, no other objects, no text.
```

### Nemico: Lavandaio (fatto)

Chat nuova, allegato `reject.png` (foglio su magenta) come riferimento di stile, scala e sfondo.
Elaborato a partire dalla prima posa di camminata (`"ref_frame": 0`): la lancia alzata della
carica sta sopra quell'altezza.

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art side-scroller.
Use it ONLY as the reference for the pixel art style, palette, light from top-left, size of each
pose, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet in exactly
the same layout: 7 poses on one row, evenly spaced, same scale, feet on the same baseline, all
facing LEFT, plain flat solid #FF00FF magenta background, no ground, no shadow, no text. The new
enemy is the WASHER, a hospital cleaning orderly that was badly repaired with resin: a hulking,
slightly hunched heavy body a little taller and much bulkier than the reference creature, wearing
a long stiff yellowed rubber apron stained with sickly yellow-green acid burns, tall black rubber
boots and thick rubber gloves; its head is an old gas-mask respirator with one dull red glowing
lens; a dented riveted steel acid tank is strapped on its back, with a rubber hose running to a
long brass spray lance held low in both hands in front of it; cracks in its bare arms are patched
with clotted dark red resin. Slow and heavy. Poses: 1, 2, 3, 4: a slow heavy walk cycle;
5: wind-up, the lance raised and pulled back, nozzle glowing yellow-green; 6: spraying, the lance
thrust forward and down with a small yellow-green burst right at the nozzle tip only (no long
spray); 7: flinching from a hit, leaning back. Keep every pose fully separated from the next with
clear magenta space between them.
```

Con la palette condivisa a 64 colori il verde dell'acido alla punta della lancia diventa giallo
pallido. Il globo e la pozza sono disegnati in codice, nel verde giusto.

### Nemico: Coro

Chat nuova, allegato `reject.png` come per gli altri nemici.

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. The new enemy is
the CHOIR: three failed graft subjects networked together, one creature. Three cracked
porcelain-white mannequin torsos with bald heads hang side by side from a rusted rolling
hospital frame on squeaky wheels, a little taller than the hero; thick bundles of cables and
IV tubes join the backs of their skulls to each other and to an old intercom box on top of the
frame. Each mouth is replaced by a small round speaker grille; their eyes are sewn shut, cracks
patched with clotted dark red resin. Poses: 1, 2: idle, heads swaying out of step; 3: rolling
forward; 4: all three heads tilted back, speakers glowing red-orange (#ff5a3c); 5: "singing"
attack, red-orange sound rings bursting from the three mouths; 6: hit, one torso cracking, pale
cyan sparks from the cables.
```

### Boss: il gorilla Kintsugi (Serra dei Tessuti)

Chat nuova, allegato `reject.png` come per gli altri nemici. Proposta di boss, non ancora
nella storia scritta.

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. The new creature
is a BOSS, the KINTSUGI GORILLA: an old primate prototype from the lab, revived like the
hero. A huge silverback gorilla about twice the hero's height, heavy and hunched, walking on
its knuckles. Its body is cracked like broken pottery and every crack is sealed with bright
gold (#f2b84b) seams, kintsugi style, on the face, chest, shoulders and forearms; patches of
fur are missing and show grey-black skin and a few riveted steel plates; an old lab ID collar
with a broken chain hangs from its neck. Calm, sad dark eyes, not a monster. Poses: 1: idle,
sitting on its knuckles, breathing; 2: knuckle-walk; 3: beating its chest, gold seams glowing;
4: both fists raised for a ground pound; 5: ground pound impact with a small burst of dust and
pale cyan (#9fe8ff) sparks at the fists; 6: stunned, hands and feet glued to the floor by
blobs of amber resin.
```

## Boss (fogli generati; foglio di confronto in `docs/boss_gemini.png`)

Chat nuova per ciascuno, allegato `reject.png` (foglio su magenta) come riferimento di stile,
scala e sfondo, come per i nemici. La Soglia del Reparto Bianco non ha un foglio: è la stanza.

### Reazioni ai colpi di Elia (generato ed elaborato, nel gioco)

File: `hero_hurt.png`, chat nuova, allegato `hero.png`.

```text
Generate an image. The attached picture is the hero sprite sheet of my 2D pixel-art side-scroller.
Paint 8 MORE poses of this SAME character, exactly the same young man, same face, same black messy
hair, same olive green jacket, black t-shirt with the glowing gold (#f2b84b) kintsugi cracks on the
chest, same torn dark trousers and boots, same pixel art style, palette, light from top-left, same
scale as the reference, all FACING RIGHT like the reference, 8 poses on one row, evenly spaced, feet
or lowest point on one shared baseline, each pose fully separated by clear magenta space, flat solid
#FF00FF magenta background, no ground, no shadow, no text, no effects except where asked. These are
HIT REACTIONS, the blow always comes from the RIGHT (in front of him). Pose 1: the instant of the
hit, flinching, head snapped back, eyes shut in pain, one arm up to shield, knees bent. Pose 2:
knocked backwards into the air, body arched back, both feet off the ground, arms thrown forward.
Pose 3: falling backwards, about to land, arms flailing, legs bent under him. Pose 4: landed hard on
one knee, one hand on the ground, head down, gold cracks flaring brighter. Pose 5: getting back up,
half standing, one hand pressed on the glowing gold crack on his chest, teeth gritted. Pose 6:
electrocuted, body rigid and straight, arms stiff away from the body, mouth open, a few small pale
cyan (#9fe8ff) sparks around him. Pose 7: collapsing, falling forward onto both knees, arms limp,
head dropping. Pose 8: lying face down on the ground, unconscious, the gold cracks dim.
```

### Saracinesca dei boss e valvola della Piena (generate, nel gioco)

Chat nuove, allegato `terminal.png` come riferimento di stile. `shutter.png`: due fotogrammi,
spia accesa e spenta, faccia liscia senza appigli. `valve.png`: quattro fotogrammi, volantino a
0, 30, 60 e 90 gradi (tre raggi: si ripete ogni 120).

```text
... Paint a NEW prop: a heavy steel blast shutter that drops from the ceiling to seal a doorway ...
2 frames ... tall narrow vertical slab, 1 wide by 3 tall ... red and white diagonal warning stripes
only on the bottom lip ... small round warning lamp: frame 1 lit red-orange (#ff5a3c), frame 2 off.
NO handles, NO rungs, NO steps, NO ladder-like bars ... No gold, no yellow.
```

```text
... Paint a NEW prop: an old cast-iron water valve ... riser pipe on a flanged foot, valve body,
round handwheel with exactly THREE spokes, chipped dull teal-green paint ... 4 frames, identical
EXCEPT the handwheel turned 0, 30, 60, 90 degrees clockwise. No gold, no yellow, no red.
```

### Filo d'oro: posa appesa, anello, asta; piastra del Rigetto (generati, nel gioco)

`hero_hang.png`: chat nuova, allegato `hero_jump.png`. La prima posa serve solo per la scala.

```text
Generate an image. The attached picture is the hero sprite sheet of my 2D pixel-art side-scroller.
Paint 2 poses of this SAME character, same face, same messy black hair, same olive green jacket,
black t-shirt with the glowing gold (#f2b84b) kintsugi cracks, same torn dark trousers and boots,
same pixel art style, palette and light, same scale, both FACING RIGHT, on one row, far apart, on a
flat solid #FF00FF magenta background. Pose 1: exactly the last pose of the attached sheet, standing
in his stance. Pose 2: hanging in the air by his hands from a rope above him (do NOT paint the
rope): both arms stretched straight up over his head, the two fists closed tight together one just
above the other, directly above his head, shoulders pulled up by his weight, face looking up to the
right, body long and slightly arched, legs dangling loose with the knees bent and the feet trailing
behind to the left. No rope, no ground, no shadow, no text, no effects.
```

`wire_props.png` → `ring`, `ring_aim`, `ring_held`, `ring_rod`: chat nuova, allegato `reject.png`. La
corazza anatomica venuta con questo prompt era illeggibile a 18 texel: è cancellata dalla copia di
lavoro (resta in `raw/`).

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art side-scroller.
Copy ONLY its pixel art style, chunky pixels, palette and light from top-left. Paint 5 separate small
objects on one row, far apart, on a flat solid #FF00FF magenta background, no robot. 1) a heavy
riveted steel breastplate armour ... 2) a thick round metal ring, a plain open circle seen exactly
from the front, magenta showing through the hole, dull dark brass, dark outline. 3) the same
identical ring, same size, now glowing warm gold (#f2b84b). 4) the same identical ring, same size, now
blazing bright pale gold (#ffe2a1). 5) a very long thin straight vertical iron rod, twenty times as
tall as wide, as tall as the whole picture, bolted at its top to a small flat square ceiling plate,
dark grey-green steel. No glow halo, no text, no shadow, no ground.
```

`plate.png`: stessa chat, due richieste. Per oggetti così piccoli conviene chiedere la griglia esatta:
la prima piastra era larga 14 pixel e portata a 18 si sfocava.

```text
Generate a new image: ONLY ONE object, large in the centre, on a flat solid #FF00FF magenta
background, same style. A crude flat steel chest plate bolted onto a robot, seen from the front: like
a small heater shield, slightly wider than tall, a shallow notch in the middle of the top edge,
tapering to a blunt narrow bottom. Painted as if it were only 18 pixels wide and 16 pixels tall, with
VERY big chunky square pixels: thick dark outline, one straight vertical ridge down the middle, flat
dark grey steel (#525c5a), lighter left and top edges (#a9b2ad), darker right edge (#343c3b), four big
round rivets near the corners, one small patch of brown rust. No anatomy, no muscles, no breasts, no
neck, no arm holes, no text, no shadow.
```

```text
Generate the image again: the same steel plate, same style, same big flat square pixels, on flat solid
#FF00FF magenta, but with a finer pixel grid: the plate must be exactly 18 square pixels wide and 16
square pixels tall, on a canvas of 24 by 24 square pixels, so each half of the plate is 8 pixels wide
with the ridge in the middle. Closed dark outline (#141717) one pixel thick all around, four small
rivets, a small rust patch on each half.
```

### Muro crepato dell'osteotomo (generato, nel gioco)

`cracked_wall.png`: chat nuova, allegato `terrain.png`. Largo due tile e alto quattro; i muri più
bassi ne mostrano la parte alta. L'oro è tenuto sulla rampa del gioco (`"gold": True`).

```text
Generate an image. The attached picture is the terrain sprite of my 2D pixel-art side-scroller. In
exactly the same pixel art style, same chunky pixels, same dark grey-green stone, same light from
top-left, paint ONE narrow vertical piece of wall that plugs a passage: a plain upright rectangle
exactly twice as tall as wide, filling the picture's full height, on a flat solid #FF00FF magenta
background. Big bricks, only 2 bricks across and 10 rows of bricks from top to bottom, with a thin
rough stone edge on the left and right sides, and NO lip, NO cap, NO base: the bricks are cut flat at
the top and at the bottom. The wall is broken and badly cracked, and was repaired with kintsugi: two
thick branching cracks run all the way from the top edge to the bottom edge, filled with bright
glowing gold (#f2b84b, highlights #ffe2a1), at least two chunky pixels wide, crossing bricks and
mortar, with a few short gold side branches and small chipped stone along them. It must look weak and
ready to break. No glow halo, no plants, no text, no shadow, no floor.
```

### Pistola a resina: goccia, gradino, schizzo (generato, nel gioco)

Chat nuova, allegato `fragments.png` come riferimento di stile. `resin.png`, tre oggetti in fila
(`resin_drop`, `resin_step`, `resin_glue`). Il primo tentativo, con il prompt lungo, si è
bloccato; questo è passato al secondo "Riprova".

```text
... Paint 3 small objects made of glowing amber resin (honey-like, translucent orange-amber with pale
highlights and brown edges), on one row, far apart on the magenta: 1) a round resin drop flying right,
with a short tapering streak behind it on the left; 2) a lump of hardened resin shaped like a small
shelf, flat on top, widest on its right end, thinning to a rounded tip on the left, two small drips
hanging below, three times as wide as tall; 3) a round splat of sticky resin with a few droplets
around it. No text, no shadow, no ground.
```

### Icone HUD del Filo d'oro e della pistola a resina (generate, nel gioco)

Chat nuova, allegato `ui_icons.png`. `ui_icons_b.png` → `ui_grapple`, `ui_resin`. Arrivata al
secondo "Riprova", dopo circa quattro minuti.

```text
... Paint 2 NEW icons in exactly that style and at the same size as the dash arrow ...
1) FILO D'ORO: a thin glowing gold (#f2b84b) wire coiled once, ending in a small gold grappling hook
with a curved claw, diagonal bottom-left to top-right, a tiny spark at the hook. 2) PISTOLA A RESINA:
a single fat drop of glowing amber resin, a pale highlight top-left, darker brown-amber edge, a small
drip under it. Compact and readable at 16 pixels. No text, no frame, no slot, no shadow.
```

### Icone HUD di Guanto, Sintonizzatore e Innesco (generate, nel gioco)

Chat nuova, allegato `ui_icons_b.png`. `ui_icons_c.png` → `ui_glove`, `ui_tuner`, `ui_trench`.

```text
Generate an image. The attached picture holds two HUD icons of my own pixel art game. Paint 3 NEW
icons in exactly that style, pixel size and gold palette, side by side with wide empty gaps, all the
same height, on a plain flat #FF00FF magenta background. 1) GUANTO D'ACIDO: a heavy dark rubber
gauntlet standing upright, palm open, its cracks repaired with bright gold (#f2b84b) seams, one gold
ring at the cuff. 2) SINTONIZZATORE DI SOGLIA: a gold tuning fork standing upright inside a small
curved gold mirror arc, a tiny pale spark between its prongs. 3) INNESCO DI TRINCEA: a clenched fist
seen from the side punching to the right, dark steel knuckle plate, gold seams, two short gold speed
lines behind it. Bold simple silhouettes, compact and readable at 16 pixels. No text, no numbers, no
frame, no slot, no shadow.
```

### Acido dei Lavandai: sputo, pozza, getto, onda (generato, nel gioco)

Chat nuova, allegato `fx_water.png`. `fx_acid.png` → `acid_glob`, `acid_puddle`, `acid_beam`
(segmento ripetuto lungo il getto del Capo), `acid_wave`. Il primo invio, col prompt lungo, si è
perso senza creare la chat; il secondo, più corto, ha impiegato circa sei minuti.

```text
Generate an image. Copy ONLY the pixel art style of the attached sheet, on a flat #FF00FF magenta
background. Paint 4 effects made of toxic yellow-green ACID (#b5c93a mid, #5d6b1d dark, #e7f38a
highlights), on one row, far apart: 1) a round flying glob of acid; 2) a flat puddle of acid, six
times as wide as tall, flat bottom; 3) a horizontal jet of acid, a seamless repeatable segment, four
times as wide as tall; 4) a low wave of acid running right, high crest at its right front with drops
over it, thin tail on the left, flat bottom. No text, no shadow, no ground.
```

### Custode Primario (Archivio Clinico, Atto I)

File: `custode.png` e `custode_b.png` (generati ed elaborati, nel gioco: `scripts/entities/custode.gd`).

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. Keep every pose
fully separated from the next with clear magenta space between them.
The new creature is a BOSS, the PRIME WARDEN: the archive's head security drone, a much
larger cousin of the small operating-lamp drones. A heavy hovering cluster of three cracked
surgical operating lamps fused into one armoured head, about twice the hero's height, one big
red-orange (#ff5a3c) lens in the middle lamp; two long rusty articulated arms ending in
clamps; a hanging bundle of filing drawers and torn sterile plastic below it; four small
rotor pods. It obeys with no memory: cold, precise. Poses: 1, 2: hovering, rotors blurred;
3: lenses charging, red-orange glow; 4: swooping charge, arms forward; 5: clamps slamming
down with pale cyan (#9fe8ff) sparks; 6: hit, one lamp shattering.
```

### Lavandaio Capo (Serbatoi, opzionale, Atto II)

File: `lavandaio_capo.png` e `lavandaio_capo_b.png` (generati ed elaborati, nel gioco: `scripts/entities/lavandaio_capo.gd`). In elaborazione i gialli oro del grembiule e dei cannoni sono girati verso il giallo-verde dell'acido (`shift_gold`): l'oro è solo di Elia.

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. Keep every pose
fully separated from the next with clear magenta space between them.
The new creature is a BOSS, the HEAD WASHER: a giant decontamination unit, the master of the
acid-tank orderlies. A hulking machine-man about two and a half times the hero's height,
wide as a doorway: a long stiff yellowed rubber apron stained with yellow-green acid burns,
huge black rubber boots and gloves, a gas-mask head with three dull red lenses, two riveted
steel acid tanks on its back feeding a pair of brass spray cannons on its forearms; cracks in
its bare shoulders patched with clotted dark red resin. Slow, methodical, obsessed with
cleaning. Poses: 1, 2: heavy walk; 3: wind-up, cannons raised, nozzles glowing yellow-green;
4: spraying, a short yellow-green burst at both nozzles only; 5: stomping, a small splash
wave at its feet; 6: hit, leaning back, a tank dented and hissing.
```

### Il Cantore del Coro (Quadro Generale, Atto III)

File: `cantore.png` (generato ed elaborato: `assets/art/cantore.png`, nel gioco).

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, all centred on the same horizontal line, plain
flat solid #FF00FF magenta background, no ground, no shadow, no text. Keep every pose fully
separated from the next with clear magenta space between them. The new creature is a BOSS,
the CANTOR OF THE CHOIR: the core of an old hospital telephone switchboard that swallowed the
networked patients. It hangs in the air, no legs: a round dark drum of brass phone jacks and
rusted switchboard panels, as wide as the hero is tall, with a cluster of three cracked
porcelain-white mannequin faces fused on its front, eyes sewn shut, each mouth replaced by a
round speaker grille; torn cables and coiled phone cords hang from it, plugged into nothing.
Poses: 1: hanging still on four taut black cables (only the cable tops visible, cut by the
frame edge); 2: cables cut and dangling, faces waking; 3: singing, the three speakers glowing
red-orange (#ff5a3c); 4: singing harder, small red-orange sound rings at the mouths;
5: a pale cyan (#9fe8ff) ripple pulsing out of its base; 6: dark and silent, cracked, falling.
```

### Il Cantore del Coro, secondo foglio

File: `cantore_b.png` (generato ed elaborato, nel gioco: la coerenza col primo foglio regge). Chat nuova, allegato **`cantore.png`** (il primo foglio approvato) come
riferimento: è la prova per allungare le animazioni dei boss con fogli corti.

```text
Generate an image. The attached picture is the approved sprite sheet of a boss from my 2D
pixel-art side-scroller: the CANTOR OF THE CHOIR, a hanging round drum of brass phone jacks and
rusted switchboard panels with three cracked porcelain-white mannequin faces fused on its front,
eyes sewn shut, round speaker grilles for mouths, torn cables dangling below. Paint 6 MORE poses
of this SAME character on one new sheet: exactly the same design, size, proportions, colours,
pixel density, light from top-left and the same flat #FF00FF magenta background, so the new
poses can be mixed frame by frame with the old ones. 6 poses on one row, evenly spaced, all
centred on the same horizontal line, each pose fully separated from the next by clear magenta
space, no ground, no shadow, no text. Poses 1, 2, 3: an idle loop while hanging still on four
taut black cables going straight up (like pose 1 of the reference, only the cable tops visible,
cut by the frame edge): the faces breathe slightly, mouths a little open then closed, tiny
red-orange (#ff5a3c) indicator lights on the jacks blinking in a different place in each pose,
the dangling cables swaying a little. Pose 4: the tell before singing, no cables above: the
three faces tilt back and inhale, speakers dim, a faint red-orange glow starting inside.
Pose 5: hit reaction, no cables above: the drum jolts sideways, faces wincing, pale cyan
(#9fe8ff) sparks bursting from a panel. Pose 6: beaten, lying broken on the floor on its side,
dark and silent, panels cracked open, cables limp around it.
```

### L'Archivista del Consenso (Atto IV)

File: `archivista.png` (generato, in `assets/source/gemini/`; elaborato con process_gemini insieme a `archivista_b.png`).

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. Keep every pose
fully separated from the next with clear magenta space between them.
The new creature is a BOSS, the CONSENT ARCHIVIST: a bureaucratic surgical automaton built
after the clinic collapsed, clean and new. A tall thin humanoid about one and a half times the
hero's height, smooth off-white polymer shell like the Aurea androids, long multi-jointed
arms ending in a scanner scalpel and a rubber stamp; on its chest a slot that spits paper
forms; its head is a slide projector with one wide lens that throws a cone of red-orange
(#ff5a3c) light. Precise, polite, merciless. Poses: 1: standing, hands folded; 2: gliding step;
3: projecting a red-orange light cone forward from its head; 4: stamping down with the rubber
stamp; 5: scalpel slash with a thin pale cyan (#9fe8ff) scan line; 6: hit, forms flying out of
its chest slot, shell cracking.
```

### L'ultimo modello dell'Aurea (Ascensore, Atto IV)

File: `ultimo_modello.png` (generato, in `assets/source/gemini/`; elaborato con process_gemini insieme a `ultimo_modello_b.png`).

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. Keep every pose
fully separated from the next with clear magenta space between them.
The new creature is a BOSS, the AUREA'S LATEST MODEL: the company's finished product, a copy
of the hero with no cracks. Exactly the hero's size and build, as if cast from the same mould:
a seamless glossy off-white porcelain-and-polymer body, perfect and smooth, no scars, no gold,
no resin anywhere; a faceless smooth head with a thin red-orange (#ff5a3c) visor line; small
turret pods on both shoulders. It moves like the hero. Poses: 1: idle, mirroring a fighting
stance; 2: running; 3: a dash with a short white afterimage; 4: punch; 5: shoulder turrets
firing small red-orange bolts; 6: hit, a first crack appearing across its chest.
```

### Dott.ssa Irene Valli, boss finale (Sala Operatoria Centrale, Atto V)

File: `valli_boss.png` (generato, in `assets/source/gemini/`; elaborato con process_gemini insieme a `valli_boss_b.png`).

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. Keep every pose
fully separated from the next with clear magenta space between them.
The new creature is the FINAL BOSS, DOCTOR IRENE VALLI, Subject Zero: the chief surgeon who
grafted herself. A woman a little taller than the hero, standing upright, dark hair pulled
back tight, a white surgical coat; her skin is lacquered smooth porcelain white, glossy and
too perfect, hairline cracks under the lacquer filled with black resin; from her back unfold
four long jointed surgical arms of white lacquered steel, each ending in a scalpel, a clamp,
a resin nozzle and a suture needle. No gold anywhere. Calm, maternal, terrifying. Poses:
1: standing, hands clasped; 2: arms unfolding behind her; 3: a sweep with the scalpel arms;
4: spraying black resin from the nozzle arm (short burst only); 5: lunging, all arms forward;
6: hit, a crack splitting the white lacquer across her cheek.
```

### Eco-0, il doppio di resina (segreto)

File: `eco_zero.png` (generato, in `assets/source/gemini/`; elaborato con process_gemini insieme a `eco_zero_b.png`).

```text
Generate an image. The attached picture is an enemy sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, spacing, framing and the flat #FF00FF magenta background. Paint a NEW sprite sheet:
6 poses on one row, evenly spaced, same scale, feet on the same baseline, all facing LEFT,
plain flat solid #FF00FF magenta background, no ground, no shadow, no text. Keep every pose
fully separated from the next with clear magenta space between them.
The new creature is a secret BOSS, ECHO-0, the resin double: the hero's shape made of what
was thrown away. Exactly the hero's size and silhouette, but its whole body is translucent
dark amber-red resin with shards of broken porcelain cups and pottery floating inside it;
no face, only a darker hollow; it drips slowly. No gold. Poses: 1: idle, swaying; 2: running;
3: jump; 4: punch; 5: a dash leaving a trail of resin drops; 6: hit, a chunk of resin
splitting off.
```

### Secondi fogli dei boss

Stessa ricetta del secondo foglio del Cantore: chat nuova, allegato il primo foglio approvato del
boss (`<nome>.png`), che fa da riferimento. Il testo comune, poi la descrizione e le pose di ognuno.

```text
Generate an image. The attached picture is the approved sprite sheet of a boss from my 2D pixel-art
side-scroller: {desc} Paint 6 MORE poses of this SAME character on one new sheet: exactly the same
design, size, proportions, colours, pixel density, light from top-left, facing the same direction as
in the reference, and the same flat #FF00FF magenta background, so the new poses can be mixed frame
by frame with the old ones. 6 poses on one row, evenly spaced, same scale as the reference, feet or
lowest point on one shared baseline, each pose fully separated from the next by clear magenta space,
no ground, no shadow, no text. {poses}
```

**Custode Primario**, file `custode_b.png`, allegato `custode.png`.

```text
{desc}: the PRIME WARDEN, a heavy hovering cluster of three cracked surgical operating lamps fused into one
armoured head, one big red-orange (#ff5a3c) lens, two long rusty articulated arms with clamps, a
hanging bundle of filing drawers and torn sterile plastic below, four small rotor pods.
Pose 1: hovering idle, rotors in a different blur phase, lens dimmer, drawers swaying (to loop with
the reference's hovering poses). Pose 2: the tell before the clamp slam: both arms raised high,
clamps wide open, lens flaring. Pose 3: pulling up after a swoop, tilted back, arms trailing. Pose
4: dazed, tilted, lens flickering, a rotor sputtering. Pose 5: falling, rotors failing, grey smoke,
arms limp. Pose 6: wrecked on the floor, lamps cracked and dark, arms sprawled.
```

**Lavandaio Capo**, file `lavandaio_capo_b.png`, allegato `lavandaio_capo.png`.

```text
{desc}: the HEAD WASHER, a hulking decontamination machine-man in a stiff yellowed rubber apron with acid
burns, black rubber boots and gloves, a gas-mask head with three dull red lenses, two steel acid
tanks on its back feeding brass spray cannons on its forearms, cracks in its shoulders patched with
dark red resin.
Pose 1: standing idle, cannons lowered, chest heaving. Pose 2: a third walk pose, the passing step
between the reference's two walk poses. Pose 3: the tell before the stomp: one huge boot raised
high, arms out for balance. Pose 4: overheated and open to attack: kneeling on one knee, tanks
venting white steam. Pose 5: collapsing forward onto both knees, cannons dragging. Pose 6: beaten,
lying on its back, tanks dented and leaking yellow-green fluid.
```

**L'Archivista del Consenso**, file `archivista_b.png`, allegato `archivista.png`.

```text
{desc}: the CONSENT ARCHIVIST, a tall thin automaton with a smooth off-white polymer shell, long multi-
jointed arms ending in a scanner scalpel and a rubber stamp, a chest slot that spits paper forms, a
slide-projector head with one wide lens.
Pose 1: standing idle, head tilted politely to one side (to loop with the reference's standing
pose). Pose 2: a second gliding step. Pose 3: the tell before the light cone: lens warming with a
small red-orange (#ff5a3c) glow, head lowered. Pose 4: the tell before the stamp: stamp arm raised
high above its head. Pose 5: staggering, forms spilling from the chest slot, one arm hanging. Pose
6: beaten, collapsed on the floor, projector lens dark, papers scattered around it.
```

Terzo foglio, file `archivista_c.png`, allegato `archivista.png` (stesso testo comune, «6 MORE poses»):

```text
{desc} as above.
Pose 1: a third gliding step, between the reference's two steps. Pose 2: a fourth gliding step, the
other leg forward. Pose 3: leaning forward into the light, head pushed out, lens blazing red-orange
(#ff5a3c), NO beam or cone painted. Pose 4: the stamp arm stuck in the floor, the body pulling at it,
shoulders strained. Pose 5: the scanner scalpel arm fully extended forward at chest height, reaching
further than the reference's slash. Pose 6: standing idle, head turned to look behind it.
```

**L'ultimo modello dell'Aurea**, file `ultimo_modello_b.png`, allegato `ultimo_modello.png`.

```text
{desc}: the AUREA'S LATEST MODEL, a copy of the hero with no cracks: a seamless glossy off-white porcelain-
and-polymer body, faceless smooth head with a thin red-orange (#ff5a3c) visor line, small turret
pods on both shoulders. No gold, no resin.
Pose 1: idle, a second breathing pose of its fighting stance. Pose 2: a second running pose. Pose 3:
jumping, knees tucked. Pose 4: the tell before the punch: fist drawn far back, visor flaring. Pose
5: cracks spreading across its body, kneeling on one knee. Pose 6: shattered on the floor, broken
white shards and a dark visor.
```

**Dott.ssa Irene Valli**, file `valli_boss_b.png`, allegato `valli_boss.png`.

```text
{desc}: DOCTOR IRENE VALLI, the final boss: a woman in a white surgical coat, dark hair pulled back, glossy
lacquered porcelain-white skin with hairline cracks filled with black resin, four long jointed white
surgical arms unfolding from her back ending in a scalpel, a clamp, a resin nozzle and a suture
needle. No gold.
Pose 1: standing idle, hands clasped, the surgical arms swaying slowly behind her in a new position
(to loop with the reference's standing pose). Pose 2: a calm walking step. Pose 3: the tell before
the lunge: crouched low, all arms coiled back. Pose 4: the tell before the resin spray: the nozzle
arm aimed forward, a drop of black resin hanging from it. Pose 5: staggered, more cracks in the
lacquer, one arm broken and limp. Pose 6: beaten, kneeling, arms limp on the floor around her, a
crack across her face.
```

**Eco-0**, file `eco_zero_b.png`, allegato `eco_zero.png`.

```text
{desc}: ECHO-0, the resin double: the hero's silhouette made of translucent dark amber-red resin with shards
of broken porcelain floating inside, no face, only a darker hollow, slowly dripping. No gold.
Pose 1: idle, a second swaying pose. Pose 2: a second running pose. Pose 3: falling, arms up, drips
trailing upwards. Pose 4: the tell before the punch: arm drawn back, resin stretching. Pose 5:
melting, sinking to its knees. Pose 6: beaten, a puddle of resin on the floor with porcelain shards
in it.
```

**il gorilla Kintsugi**, file `gorilla_b.png`, allegato `gorilla.png`.

```text
{desc}: the KINTSUGI GORILLA, a huge hunched silverback whose cracked body is sealed with bright gold
(#f2b84b) kintsugi seams, missing fur patches showing grey skin and riveted steel plates, an old lab
ID collar with a broken chain, calm sad dark eyes.
Pose 1: idle, sitting on its knuckles, breathing in, shoulders raised (to loop with the reference's
idle pose). Pose 2: a second knuckle-walk pose, the other arm forward. Pose 3: roaring, head thrown
up, mouth wide open. Pose 4: leaping in the air, arms spread, about to land. Pose 5: hit, flinching
back, gold seams flashing. Pose 6: beaten, lying on its side, eyes closed, gold seams dim, calm.
```

### Secondi fogli dei nemici (`ward_cat_b`, `hound_b`, `warden_b`)

Per i nemici con solo due pose in movimento: chat nuova, allegato il primo foglio (`<nome>.png`).
Fatti tutti: `ward_cat_b`, `hound_b` (scalato sulla posa 1, naso a terra, come la prima del primo
foglio), `warden_b` (Gemini l'ha dipinto rivolto a destra: `"mirror": True` gira ogni posa) e il terzo
foglio dell'Archivista `archivista_c`. Gemini li ha rifiutati più volte («posso solo generare testo»,
«per interessi di fornitori di contenuti terzi»): sono passati con il testo corto, una chat alla volta,
e con l'utente che sblocca la richiesta. Un testo lungo può arrivare tagliato: controllare che sia intero.
Nel gioco i frame 6-11 di `Art.draw_pose` sono quelli del secondo foglio; senza il foglio ricadono
su pose del primo. Gemini ne dipinge uno alla volta: tre chat insieme ne perdono due.

```text
Generate an image. The attached picture is the approved sprite sheet of an enemy from my 2D pixel-art
side-scroller: {desc}. Paint 6 MORE poses of this SAME {kind} on one new sheet: exactly the same design,
size, proportions, colours, pixel density, light from top-left, facing the same direction as in the
reference, and the same flat background colour, so the new poses can be mixed frame by frame with the
old ones. 6 poses on one row, evenly spaced, same scale as the reference, paws or lowest point on one
shared baseline, each pose fully separated by clear background space, no ground, no shadow, no text.
{poses}
```

- **gatto** (`a scrawny grey ward cat`): seduto con la coda che scatta; seduto, testa girata verso
  chi guarda; terzo e quarto passo di trotto; atterraggio dal balzo, accucciato; in caduta dopo il balzo.
- **cane** (`a pale lean guard hound`): naso a terra; testa alta, orecchie dritte; terzo e quarto passo
  di galoppo; frenata dopo l'affondo; ringhio, testa bassa, denti scoperti.
- **drone** (`a hovering warden drone`; ridato più corto quando la prima richiesta è fallita):
  inclinato in avanti; inclinato indietro, frena; dritto, la luce dell'occhio guarda di lato; rinculo
  del colpo; schiantato su un fianco, occhio spento; si rialza, l'occhio sfarfalla.

### Getto del Lavandaio e luce dell'Archivista (`fx_acid_jet`, `fx_archivista`)

Nella chat dei getti, allegato `fx_shock.png` come riferimento di stile su nero (per l'acido il
riferimento era il foglio della pozza). Cinque pezzi in fila, lontani tra loro, niente testo:

- acido: due segmenti ripetibili del getto, lo schizzo che si rompe su un muro a destra, la vampata
  alle bocche che si apre verso destra, il gocciolio d'avviso;
- Archivista (rosso #ff5a3c, centro rosa-bianco #ffd8cc): due varianti del cono di luce a scansione,
  punta luminosa a sinistra, quattro volte più largo che alto, a righe orizzontali; un segmento di
  laser a puntini, otto volte più largo che alto; due varianti del punto caldo con scintille.

### Effetti dei boss (generati ed elaborati, nel gioco)

Chat nuova, allegato `fx_shock.png` (il foglio dei fulmini già nel gioco) come riferimento di
stile e sfondo nero. Gli effetti si fondono in additivo come `ShockFx`, quindi sfondo nero pieno.
Ora sono disegnati in codice sulla griglia dei texel (`Gorilla.Shockwave`, `Gorilla.Ring`,
`Cantore._cable`, `Cantore.Column`, `Cantore.LatencyWave`): i fogli li sostituirebbero.

**`fx_gorilla.png`**, impatto del gorilla.

```text
Generate an image. Use the attached pixel art ONLY as the reference for style, pixel density and
the flat pure black background. Paint a NEW effects sheet for my 2D pixel-art side-scroller, side
view, 6 frames on one row, evenly spaced, each fully separated by black space, no text. Frames 1,
2, 3: a ground-pound impact on a concrete floor, growing: a flat burst of grey concrete dust and
broken floor chunks flying up and out to both sides, a few pale cyan (#9fe8ff) sparks at the
centre. Frames 4, 5: a low travelling shockwave seen from the side: a rolling crest of small
grey floor chunks hopping forward, a thin dark crack opening behind it, dust trailing, its front
edge glinting red-orange (#ff5a3c). Frame 6: a round flash of bright gold (#f2b84b) sparks, like
cracked pottery seams lighting up as a blow is parried.
```

**`cantore_mouth.png`**, bocche del coro del Cantore (allegato `cantore.png`, sfondo magenta). Prima presa di fronte (in `raw/cantore_mouth_front.png`); poi, nella stessa chat, l'autore le ha chieste in prospettiva: in uso quella di tre quarti.

```text
Generate an image. The attached picture is the sprite sheet of a boss from my 2D pixel-art
side-scroller: the CANTOR OF THE CHOIR, a hanging switchboard drum with three cracked
porcelain-white mannequin faces fused on its front. Use it ONLY as the reference for the pixel
art style, palette, pixel density, light from top-left and the flat #FF00FF magenta background.
Paint a NEW small sprite sheet: 5 frames on one row, evenly spaced, same scale in every frame,
all centred on the same horizontal line, each frame fully separated from the next by clear
magenta space, plain flat solid #FF00FF magenta background, no ground, no shadow, no text. The
subject is a disembodied HUMAN MOUTH, a projectile the boss sings into the room: the mouth of
one of the patients it swallowed, wailing without words. Seen from the front, about twice as
wide as it is tall: pale porcelain-white lips like the boss's mannequin faces, thin hairline
cracks, a dark outline and a faint red-orange (#ff5a3c) glow around the edge. Only the lips
float: no face, no nose, no chin, no skin around them. Frame 1: lips shut, a thin dark line
between them. Frames 2, 3, 4: opening wider and wider in a long wail, a dark throat inside, a
row of upper teeth showing, a dark red tongue, the lips stretching. Frame 5: wide open,
screaming, a red-orange glow deep in the throat. Hard-edged pixels, no anti-aliasing, no blur.
```

Seconda richiesta, nella stessa chat:

```text
Generate an image. Repaint the SAME 5-frame sheet of this wailing porcelain mouth (same design,
colours, cracks, teeth, tongue, red-orange throat glow, pixel density, same 5 opening steps from
shut to screaming, same flat #FF00FF magenta background, one row, evenly spaced, each frame
separated by clear magenta space, no text, no shadow), but in PERSPECTIVE: a three-quarter view,
the mouth turned about 45 degrees towards the RIGHT, as if it were flying to the right through a
side-view game level. The near (left) corner of the lips is larger, the far (right) corner is
foreshortened and narrower, the lips curve around a rounded volume, and in the open frames we see
the depth of the throat and the inside of the far cheek. Still only the floating lips: no face,
no nose, no chin. Hard-edged pixels, no anti-aliasing, no blur.
```

**`cantore_socket.png`**, prese a terra dei cavi (allegato `cantore.png`, sfondo magenta).

```text
Generate an image. The attached picture is the sprite sheet of a boss from my 2D pixel-art
side-scroller: a hanging switchboard drum of brass jacks and rusted panels. Use it ONLY as the
reference for style, palette, pixel density, light from top-left and the flat #FF00FF magenta
background. Paint a NEW small prop sheet, side view, 4 frames on one row, evenly spaced, same
scale in every frame, all standing on one shared baseline, each fully separated by clear magenta
space, no ground, no shadow, no text. The prop is a FLOOR SOCKET of the same switchboard: a low,
wide, heavy cast-iron junction box bolted to the floor, about three times as wide as it is tall,
rusted riveted panels, a brass collar on top where one thick black rubber cable is plugged in and
leaves straight UP out of the top edge of the frame (only a short stub of cable visible, cut by
the frame top). Frame 1: plugged in, a small pale cyan (#9fe8ff) indicator lamp lit on the front,
faint cyan glow at the collar. Frame 2: the same, lamp dimmer (to blink with frame 1). Frame 3:
the cable just severed: a short torn stub with frayed copper wires spraying pale cyan sparks, lamp
flaring. Frame 4: dead: the torn stub limp and dark, lamp off, a thin wisp of smoke.
```

**`fx_cantore.png`**, corrente del Cantore.

```text
Generate an image. Use the attached pixel art ONLY as the reference for style, pixel density and
the flat pure black background. Paint a NEW effects sheet for my 2D pixel-art side-scroller, side
view, 6 frames on one row, evenly spaced, each fully separated by black space, no text. Frames 1,
2: a straight vertical column of pale cyan (#9fe8ff) electric current coming down from the top
edge to a bright splash on the floor, crackling, two variations. Frame 3: the warning before it:
a thin dotted red-orange (#ff5a3c) plumb line from the top to a glowing mark on the floor.
Frames 4, 5: a low pale cyan ripple running along the floor, a sine wave of light about knee
high with a faint trail, two variations. Frame 6: a short burst of cyan sparks and a broken
cable end whipping, for a cable being cut.
```

### Fiamma della forgia (provata, scartata dall'autore)

Riferimento allegato: il ritaglio della forgia da `bg_workshop`. Risultato buono e pulito (8 fiamme
in griglia 4×2, `assets/source/gemini/raw/fx_forge.png`), ma l'autore preferisce la fiamma
procedurale di `FireFx`, che resta nel gioco.

```text
Create an image: a pixel art sprite sheet of a looping forge-fire animation for a 2D game, 8 frames
arranged in a grid of 4 columns and 2 rows, every frame the same size, evenly spaced, read left to
right then top to bottom. Flat solid magenta background (#FF00FF) everywhere around and between the
frames. Draw ONLY the flames: no coals, no logs, no fireplace, no bricks, no floor, no glow or halo
on the background, no loose sparks. Each frame is a wide bed of fire with a flat bottom edge and
three or four tall licking tongues, dark red at the outer edges, then orange, yellow, and a pale
yellow-white core near the base. The tongues rise, split and flicker from frame to frame so frame 8
flows back into frame 1. Hard-edged pixels, limited warm palette, no anti-aliasing, no smooth
gradients, no blur. Match the fire in the attached painting: same colours and the same painterly
pixel-art style.
```

### Strati di parallasse (opzionale, per ogni stanza)

Per ogni fondale si possono chiedere tre livelli separati, con lo stesso prompt della stanza:

```text
Same room as the attached image. Output only the FAR layer: distant walls and silhouettes,
very dark and low contrast, no foreground objects.
```

```text
Same room as the attached image. Output only the MID layer: pipes, tanks, machines and pillars
on a plain flat #ff00ff magenta background so it can be cut out.
```


## Moretti, boss finale, e il suo ufficio

Quattro immagini fatte il 23 dicembre 2026 dal connettore ElevenLabs (modello `gemini-3-pro-image`), in
via eccezionale: **le prossime si fanno con Gemini**, come tutte le altre. Originali in
`assets/source/gemini/raw/kintsugi_eleven_*.png`; le pose sono state rimesse in una riga sola, rivolte a
sinistra, in `moretti_uomo.png`, `moretti_modello.png`, `moretti_versioni.png`. Brando usa il foglio
`saboteur.png` già presente. Il segno di C4 (`mark_c4.png`) è disegnato in codice.

```text
Pixel art character sprite sheet for a dark 2D side-scrolling metroidvania, crisp hard pixels, no
anti-aliasing, limited palette, light from top-left, thin dark outline. Exactly 6 poses in ONE
single row, evenly spaced with wide empty gaps between them (no pose touches or overlaps another),
same scale, feet on the same baseline, side view, ALL FACING LEFT. Plain flat solid #FF00FF magenta
background, no ground, no shadow, no text, no frames. Character: ETTORE MORETTI, owner of a medical
robotics company, a tall thin man in his sixties, silver hair combed back, clean-shaven, thin pale
face, impeccable charcoal suit, dark tie, black shoes. He is secretly a machine. Poses left to
right: 1: standing upright, both hands behind his back, calm. 2: walking calmly, one hand in his
pocket. 3: right forearm raised and drawn back, sleeve split open, a long thin steel blade like a
fountain-pen nib unfolding from the wrist. 4: thrusting that long blade straight forward to the left
in a deep fencing lunge. 5: standing, one arm extended pointing to the left, two fingers, giving an
order. 6: staggering back, the skin of half his face and chest torn away showing smooth white
android shell and steel underneath, suit ripped. No gold anywhere.
```

```text
Pixel art character sprite sheet for a dark 2D side-scrolling metroidvania, crisp hard pixels, no
anti-aliasing, limited palette, light from top-left, thin dark outline. Exactly 6 poses in ONE
single row, evenly spaced with wide empty gaps between them (no pose touches or overlaps another),
same scale, feet on the same baseline, side view, ALL FACING LEFT. Plain flat solid #FF00FF magenta
background, no ground, no shadow, no text, no frames. Character: a sleek athletic combat ANDROID
that a moment ago looked like an old executive: smooth porcelain-white armour shell over black
joints, tatters of a charcoal suit jacket and a dark tie still hanging from the shoulders and waist,
silver combed-back hair, half of the face is still an old man's pale skin and the other half is a
blank white faceplate with one thin red-orange glowing eye slit; both forearms end in long thin
steel blades. Poses left to right: 1: fighting stance, blades low. 2: running fast to the left. 3:
crouched very low, coiled, about to spring. 4: in mid-air, knees up, both blades pointing down. 5:
horizontal dash to the left, blades stretched forward. 6: staggering, the white shell cracking open,
pieces falling off, on the chest a single thin glowing GOLD seam shows through. Gold nowhere else.
```

```text
Pixel art boss sprite sheet for a dark 2D side-scrolling metroidvania, crisp hard pixels, no anti-
aliasing, limited palette, light from top-left, thin dark outline. Exactly 6 poses in ONE single
row, evenly spaced with wide empty gaps between them (no pose touches or overlaps another), same
scale, feet on the same baseline, side view, ALL FACING LEFT. Plain flat solid #FF00FF magenta
background, no ground, no shadow, no text, no frames. Character: a hulking hunched COLOSSUS
assembled from many discarded copies of the same man: porcelain-white android torsos and limbs,
black cables, charcoal suit rags and broken CRT monitors fused together; four long mismatched arms,
thick legs; on its shoulders and chest several identical blank pale faces of an old silver-haired
man, like masks, eyes closed; one main head bent forward with red-orange glowing eyes. In the middle
of its chest a closed steel plate. Poses left to right: 1: standing hunched, arms hanging. 2: two
huge arms raised high above its head, about to smash. 3: both fists smashed down on the floor in
front of it, body bent low. 4: one long arm sweeping low and flat to the left just above the floor.
5: exhausted, slumped on one knee, arms limp, the chest plate split wide open revealing one bright
glowing GOLD kintsugi seam. 6: collapsed on the floor in a broken heap of torsos, masks and cables,
eyes dark, the thin gold seam still faintly lit. Gold only on that chest seam.
```

```text
Pixel art background plate, 16:9, for a dark 2D side-scrolling metroidvania, crisp hard pixels, no
anti-aliasing, limited palette. ONLY THE BACK WALL of an executive office at the top of a tower,
seen perfectly flat and frontal (orthographic, no perspective, no floor, no ceiling, no furniture in
front, no people, no text). The wall fills the whole image edge to edge: dark charcoal steel and
dark wood panels. In the centre a very wide floor-to-ceiling window with thin black mullions and
rain on the glass, showing a flooded coastal city far below just before dawn, low clouds, a faint
pale line of light on the horizon over the sea. On the left and on the right of the window, built
into the wall, tall racks of old CRT monitors, most of them dark, a few with grey static or dim
grey-green views of empty hospital corridors. Cold blue-grey light, deep shadows, darker towards the
bottom and the middle band so that game characters read on top. No gold, no warm lamps.
```
