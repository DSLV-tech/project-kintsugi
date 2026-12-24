# Project Kintsugi — vertical slice

Metroidvania 2D biopunk in Godot 4 (testato su **4.7.2**, renderer Compatibility).
Personaggi, nemici, oggetti, fondali, copertina e intro sono pixel art generata con Gemini e
ridotta alla sua griglia da `tools/process_gemini.py`; i fondali sono animati in gioco
(luci, allarmi, gocce, scintille, archi elettrici, polvere, nebbia, parallasse).
Tile e alcuni effetti restano procedurali; l'audio è sintetizzato.

## Avvio

Apri la cartella in Godot 4.7 e premi **⌘B** (su Mac; F5 su Windows/Linux) o il pulsante ▶ in alto a destra, oppure:

```sh
GODOT=~/Downloads/Godot-4.7.2-standard/Godot.app/Contents/MacOS/Godot
$GODOT --path .
```

## Comandi

| Azione | Tastiera | Pad |
|---|---|---|
| Muovi | A/D o frecce | stick / croce |
| Salta (giù + salto: scendi dalla passerella) | Spazio | A |
| Attacca (in aria, giù + attacco: pogo) | J / X | X |
| Scatto dorato (dopo l'innesto) | K / Shift | B |
| Neural Overdrive | L / Q | RB |
| Filo d'oro | U | RT |
| Pistola a resina | I | LT |
| Osteotomo (tieni e lascia) | J | X |
| Parata dei coni di luce | O | levetta destra |
| Interagisci | E | Y |
| Ripara (tieni premuto, 10 frammenti) | R | LB |
| Aiuto | F1 / Tab | Back |

Tutti i tasti tranne direzioni e pausa si cambiano nel gioco, dalla pagina Comandi (F1 o Pausa).

## Cosa c'è (roadmap MVP del GDD)

- **Movimento**: coyote time, buffer del salto, salto variabile, gravità di caduta, passerelle attraversabili.
- **Integrità**: 5 schegge. Danni da nemici, proiettili, fluido elettrico (ti riporta sull'ultimo terreno sicuro) e sovraccarico.
- **Overclock / Neural Overdrive**: il mondo rallenta al 40%, i colpi fanno il doppio, l'Overclock si consuma. A zero va in sovraccarico (−1 Integrità). Si ricarica colpendo i nemici, lentamente da solo fino al 30%, e del tutto nella culla di resina.
- **Saldatura kintsugi**: con 10 frammenti tieni R per saldare una frattura (+1 Integrità).
- **5 stanze collegate**: Vasca di Risveglio → Condotti → Sala di Contenimento → Officina di Saldatura (innesto *Saldatura d'oro* = scatto), poi ritorno alla Vasca per attraversare la barriera ad arco verso l'Archivio Clinico.
- **Narrativa**: tre terminali e l'innesto mettono in dialogo FIRMWARE (l'IA) ed ECO (la memoria del corpo).
- **HUD**: Integrità, barra Overclock con soglia Overdrive, frammenti, minimappa delle stanze visitate, prompt contestuali.
- **Feedback**: hit-stop, screen shake, squash & stretch, scie dorate dello scatto, glitch a schermo sui danni, filtro Overdrive.

## Documenti

- [docs/narrativa.md](docs/narrativa.md) — trama, mondo, personaggi, struttura e finali
- [docs/script.md](docs/script.md) — tutti i testi del gioco in ordine di apparizione
- [docs/art-prompts.md](docs/art-prompts.md) — prompt Gemini per sprite, oggetti, tileset e fondali

## Struttura

```
autoload/game_state.gd   stato globale, input map, Overdrive, hit-stop
autoload/sfx.gd          suoni e ambiente sintetizzati
scripts/rooms_data.gd    stanze in ASCII + dialoghi  ← il level design si fa qui
scripts/room.gd          costruisce collisioni ed entità dalla griglia, disegna i fondali
scripts/entities/        player, nemici, interagibili, pericoli
scripts/ui/hud.gd        HUD, minimappa, dialoghi, dissolvenze
shaders/post.gdshader    vignettatura, filtro Overdrive, glitch
scripts/sprites.gd       carica gli sprite, dimensioni e offset dei frame
tools/make_sprites.py    genera assets/sprites/*.png (sprite di riserva e tile)
tools/process_gemini.py  assets/source/gemini/*.png -> assets/art/*.png
scripts/art.gd           carica l'arte di Gemini e la disegna sui piedi delle entità
scripts/backdrop.gd      fondale dipinto con parallasse ed effetti animati
scripts/ui/title.gd      schermata del titolo e scena d'intro
```

## Arte da Gemini

Le immagini originali di Gemini stanno in `assets/source/gemini/` (`raw/` contiene i download
così come sono). Lo script toglie lo sfondo agli sprite, divide le pose, riporta tutto alla
griglia di pixel e a una palette limitata, e scrive `assets/art/`:

```sh
uv run tools/process_gemini.py
```

Cosa diventa ogni file è nel `MANIFEST` in cima allo script. Gli effetti animati di ogni stanza
(posizioni in coordinate 0–1 sul dipinto) sono in `scripts/rooms_data.gd`, chiavi `backdrop`
e `fx`. Se manca un file in `assets/art/` il gioco usa gli sprite procedurali qui sotto.
I prompt usati sono in `docs/art-prompts.md`.

## Sprite procedurali

I PNG in `assets/sprites/` sono generati: per modificarli cambia le mappe di pixel in
`tools/make_sprites.py` e rigenera (serve [uv](https://docs.astral.sh/uv/), che installa Pillow da solo):

```sh
uv run tools/make_sprites.py
```

Le crepe d'oro del player stanno in un livello separato (`player_cracks.png`), colorato e fatto pulsare dal codice.
Se cambi dimensioni o ordine dei frame, aggiorna anche `scripts/sprites.gd`.

Legenda della griglia: `#` cemento, `=` passerella, `^` fluido elettrico, `B` barriera ad arco,
`P` spawn, `K` culla (checkpoint), `T` terminale, `A` altare innesti, `f` frammento,
`C` crawler, `D` drone, cifre = porte (collegate in `doors`).

## Test

Playtest automatico che pilota il gioco vero con input simulati (stanze, porte, salti, combattimento,
innesto, scatto, pericoli, riparazione, Overdrive, morte/respawn):

```sh
$GODOT --headless --path . res://tests/smoke_test.tscn
```

`tests/screenshot.tscn` apre una finestra e salva alcuni screenshot nella cartella dati del progetto (`user://screenshots`, il percorso viene stampato).
