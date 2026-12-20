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

### Il sabotatore — Soggetto 11

Chat nuova, allegato `hero.png` come riferimento di stile, scala e sfondo.

```text
Generate an image. The attached picture is the hero sprite sheet from my 2D pixel-art
side-scroller. Use it ONLY as the reference for the pixel art style, palette, light from
top-left, character scale, spacing and the flat background. Paint a NEW character sheet in the
same style: 4 poses on one row, evenly spaced, same scale as the hero but a head taller, feet on
the same baseline, facing RIGHT, plain flat solid #FF00FF magenta background, no ground, no
shadow, no text. The character is SUBJECT 11, the saboteur: a tall lean humanoid robot rebuilt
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

### Compagno: il cane prototipo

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
