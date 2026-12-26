# Project Kintsugi: come continuare

Note di passaggio per chi (persona o modello) riprende il lavoro. Aggiornate al 24/12/2026.

## Il progetto in breve

- Metroidvania 2D in **Godot 4.7.2**: renderer GL Compatibility, GDScript, interfaccia e dialoghi in italiano.
- Protagonista: **Elia**, uomo, "Frankenstein moderno" a cui hanno innestato un'IA.
- Trama e testi: `docs/narrativa.md` e `docs/script.md`. Prompt d'arte: `docs/art-prompts.md`.
- **Non usare mai il numero 7**: l'autore ha già un progetto "Interno 7". Si usano Soggetto 12, Vasca 12, "nove anni".
- Obiettivo dei test: build HTML5 su una pagina privata di itch.io, caricata dall'autore. L'export è pronto: vedi "Export web" sotto.
- Si committa solo quando l’autore lo chiede.

## Avvio e test

```bash
G=~/Downloads/Godot-4.7.2-standard/Godot.app/Contents/MacOS/Godot
# Test e catture senza audio: aggiungere --audio-driver Dummy, es. $G --headless --audio-driver Dummy --path . res://tests/smoke_test.tscn
$G --headless --import --path .                      # dopo ogni nuova immagine
$G --headless --path . res://tests/smoke_test.tscn   # deve dare RESULT: PASS
$G --headless --path . res://tests/flow_test.tscn    # titolo, pausa, Torna al titolo, Continua
$G --headless --path . res://tests/partita_test.tscn # tutta la partita dal titolo ai crediti, due volte (minima e completa): vedi «Partita intera»
$G --headless --path . res://tests/touch_test.tscn   # comandi a schermo: levetta, due dita, pulsanti, menu e dialoghi col tocco
$G --headless --path . res://tests/options_test.tscn # opzioni, crediti, tutti i menu da tastiera e gamepad, grilletti
$G --headless --path . res://tests/cracks_test.tscn  # le crepe caricano i colpi: quanto, quando no, la spiegazione, dopo la saldatura
$G --headless --path . res://tests/save_test.tscn    # salvataggio: boss, innesti e memorie subito, file danneggiato mai sovrascritto
$G --headless --path . res://tests/doors_test.tscn   # tutte le porte: collegamenti, punti d'arrivo, e lo scatto all'indietro durante la dissolvenza
$G --headless --path . res://tests/grapple_test.tscn # Filo d'oro nelle stanze di prova, e le porte fra loro
$G --headless --path . res://tests/flood_test.tscn   # acqua della Piena, valvole, galleggiante
$G --headless --path . res://tests/serbatoi_test.tscn # i Serbatoi dall'Archivio alla Cisterna, salto per salto
$G --headless --path . res://tests/ala_test.tscn       # Ala di Rianimazione: dal Quadro al «No.», Coro neurale, memorie 12 e 13
$G --headless --path . res://tests/innesti_test.tscn   # Guanto, Sintonizzatore, Innesco, Saldatura completa, e il salvataggio
$G --headless --path . res://tests/atti_test.tscn      # Atti IV e V: dall'Ala alla Sala Operatoria, memorie 14-16
$G --headless --path . res://tests/bosses_test.tscn    # boss degli Atti IV e V: Archivista (cono, timbro, nodi, sbarre), ultimo modello (copia, guardia, spalle), Valli (spazzata, resina, crepa), Moretti (i tre corpi)
$G --path . res://tests/bosses_capture.tscn           # i boss posa per posa (user://bosses; BOSSES_ONLY=_moretti solo Moretti); la finestra deve essere visibile
$G --headless --path . res://tests/placement_check.tscn   # ogni nemico di ogni stanza: piedi sul pavimento, fuori dai muri, lontano dagli ingressi
$G --path . res://tests/placement_check.tscn          # lo stesso, più un ritaglio per nemico (user://placement); poi uv run tools/placement_sheet.py <dir> <out.png>
$G --path . res://tests/hits_capture.tscn             # ogni nemico e boss che colpisce Elia, impatto e contraccolpo (user://hits); HITS_ONLY=2,5 rifà solo quelle scene;
                                                      # poi uv run tools/hits_sheet.py <dir> <prefisso> scrive <prefisso>_nemici.png e <prefisso>_boss.png
$G --headless --path . res://tests/beasts_test.tscn   # gatti da corsia (Condotti, Contenimento) e cani da traccia (Sfioratore)
$G --path . res://tests/beasts_capture.tscn           # fotogrammi di gatti e cani in gioco (user://beasts); la finestra deve essere visibile
$G --headless --path . res://tests/chiodo_test.tscn   # Chiodo: incontro nello Sfioratore, segue, recupera, morde, si tiene lontano dai boss, ogni stanza da ogni porta
$G --path . res://tests/chiodo_capture.tscn          # Chiodo in gioco: attende, incontro, trotto, seduto, ringhio, morso, davanti al boss, Vasca (user://chiodo)
$G --headless --path . res://tests/chiodo_atto4_test.tscn # Chiodo negli Atti III-IV: letto, vetro blindato, pavimento lucido, carica di Brando, ascensore
$G --headless --path . res://tests/soglia_test.tscn   # il filtro della Soglia: bruciature da ogni lato, Overdrive, passaggio guardando solo Chiodo, e senza Chiodo
$G --path . res://tests/chiodo_atto4_capture.tscn    # canile, reazioni e Soglia in gioco (user://chiodo, 10-20)
$G --headless --path . res://tests/gorilla_test.tscn  # il gorilla Kintsugi: onda d'urto, resina sui pugni, seconda fase, uscita
$G --path . res://tests/gorilla_capture.tscn          # fotogrammi del combattimento: cuciture colpite, pugni alzati, onda, resina, petto, ruggito, saracinesca, a terra (user://gorilla)
$G --headless --path . res://tests/serra_test.tscn    # la Serra dei Tessuti dalla Cisterna al Recinto, salto per salto
$G --path . res://tests/serra_capture.tscn            # un fotogramma per stanza della Serra (user://serra)
$G --path . res://tests/mosse_capture.tscn            # pellicola di una mossa, MOVE=dog|cat|resin|gorilla|plate (user://mosse)
$G --headless --path . res://tests/resin_test.tscn    # pistola a resina in prova_resina: altare, gradini sul muro, nemici bloccati
$G --path . res://tests/resin_room.tscn               # gioca la stanza di prova della pistola a resina
$G --headless --path . res://tests/chisel_test.tscn   # osteotomo in prova_osteotomo: altare, colpo caricato, muro incrinato, Rigetto
$G --path . res://tests/chisel_room.tscn              # gioca la stanza di prova dell'osteotomo
$G --path . res://tests/chisel_capture.tscn           # muro, lama in carica, colpo, passaggio aperto (user://chisel)
$G --headless --path . res://tests/centralino_test.tscn # Centralino salto per salto: cancello, osteotomo, switchboard, memorie 10-11
$G --headless --path . res://tests/cantore_test.tscn   # boss del Centralino: cavi, colonne, bocche alte e basse, latenza, sconfitta
$G --headless --path . res://tests/firmware_test.tscn  # FIRMWARE dopo il «No.» e l'oro che lascia l'HUD nel Reparto Bianco (prova_bianco)
$G --path . res://tests/centralino_capture.tscn       # un fotogramma per stanza del Centralino (user://centralino)
$G --path . res://tests/grapple_room.tscn            # gioca le tre stanze di prova (filo, nemici, acqua)
$G --path . res://tests/serbatoi_room.tscn           # gioca i Serbatoi dallo Sfioratore, come a fine Atto I
$G --headless --path . res://tests/sfx_dump.tscn     # elenca i suoni da file; i soli sintetizzati li scrive in WAV (user://sfx)
$G --path . res://tests/fire_capture.tscn            # 12 fotogrammi della forgia (user://fire); la finestra deve essere visibile
$G --headless --path . res://tests/culle_test.tscn   # rete delle culle: riposo, pagina, viaggio, salvataggi vecchi; con finestra e -- --capture salva in user://culle
$G --headless --path . res://tests/comandi_test.tscn # tasti riassegnati (tastiera e gamepad), colpo e scatto anticipati, spigoli; con -- --capture salva in user://comandi
$G --path . res://tests/perf_test.tscn               # prestazioni stanza per stanza (user://perf.txt); vedi docs/prestazioni.md
```

Il flow test gira con `main` come scena principale, come il gioco vero, e salva in un file di prova che poi cancella.
Due cose da sapere per scrivere test così:
- in headless i fotogrammi corrono molto più veloci del tempo reale, quindi le dissolvenze si aspettano in secondi;
- un tasto va premuto all'inizio del fotogramma, altrimenti conta come "appena premuto" per un fotogramma che nessuno legge.

Nell'editor su Mac il gioco parte con ⌘B.

Catture per controllare il risultato visivo. Finiscono in `~/Library/Application Support/Godot/app_userdata/Project Kintsugi/<cartella>`:

| Scena | Cosa fa |
|---|---|
| `tests/room_capture.tscn` | ogni stanza da tre posizioni (`rooms/`) |
| `tests/water_capture.tscn` | 72 fotogrammi dell'acqua nei Condotti (`water/`) |
| `tests/shock_capture.tscn` | il fulmine del Cantore, dal preavviso alla scia (`shock/`) |
| `tests/fx_capture.tscn` | ogni effetto disegnato dal codice in cinque istanti (`fx/`) |
| `tests/fire_capture.tscn` | 12 fotogrammi della forgia dell'officina (`fire/`) |
| `tests/anim_capture.tscn` | animazioni del personaggio e delle stanze (`anim/`) |
| `tests/menu_capture.tscn` | menu del titolo, opzioni, riga di ECO, le cinque memorie e le pagine di pausa (`menu/`) |
| `tests/title_capture.tscn` | il titolo mentre il logotipo si ricompone, poi l'intro, un fotogramma ogni 0,25 s (`title/`) |
| `tests/flood_capture.tscn` | la vasca piena, Elia in corto nell'acqua, le valvole, la vasca vuota, il galleggiante che sale (`flood/`) |
| `tests/serbatoi_capture.tscn` | le cinque stanze dei Serbatoi intere, asciutte e piene, e alcune viste con l'HUD (`serbatoi/`) |
| `tests/custode_test.tscn` | lo scontro col Custode Primario nell'Archivio: battute e serrande, la picchiata ferisce, lo scatto la attraversa, la morsa ferisce a terra, i colpi entrano da stordito, mezza vita, sconfitto e sparito al ritorno |
| `tests/custode_capture.tscn` | il Custode fotogramma per fotogramma: in volo, carica, picchiata, braccia alzate, morsa, stordito, colpito, relitto (`custode/`) |
| `tests/lavandaio_test.tscn` | lo scontro col Lavandaio Capo: la mensola e la porta 3 della Galleria, battute e serranda, i colpi rimbalzano, il getto ferisce allo scoperto e si ferma sul pilastro, i colpi entrano mentre sfiata, l'onda d'acido ferisce e si rompe sul pilastro, mezza vita, sconfitto e sparito al ritorno |
| `tests/lavandaio_capture.tscn` | il Lavandaio Capo fotogramma per fotogramma (`lavandaio/`) |
| `tests/grapple_capture.tscn` | anello bersaglio, un'oscillazione, la piastra strappata e il Custode tirato giù, fotogramma per fotogramma (`grapple/`) |

Se una cattura non termina, quasi sempre c'è un errore di parsing: rilancia senza `grep` e leggi il log.

### Export web (itch.io)

```bash
tools/export_web.sh      # build/web (da provare) e build/project-kintsugi-web.zip (da caricare)
```

- Lo script rifà tutto da zero, si ferma se l'export dà errori e mette accanto al gioco `LICENZE.txt` (Godot e i suoi componenti: la licenza MIT lo chiede, e la pagina Crediti vi rimanda).
- `build/` ha un `.gdignore`: senza, Godot importava ciò che c'era dentro (WAV di prova, le icone dell'export) e i `.import` finivano nello zip.
- `export_presets.cfg` è in `.gitignore`. Se manca, ricrealo con queste impostazioni:
  - preset "Web";
  - senza thread, così itch non deve attivare SharedArrayBuffer;
  - `html/custom_html_shell="res://tools/web/shell.html"`;
  - esclusi `tests/*`, `tools/*`, `docs/*` e `assets/source/*` (i sorgenti Gemini pesano 214 MB).
- **Copertina di caricamento** (`tools/web/shell.template.html`): il dipinto del titolo in penombra, il suo logotipo spaccato, e l'oro che riempie la crepa mentre il gioco si scarica. Niente percentuali: mostrerebbero un 7. Si modifica il template; `shell.html` è generato dallo script (`shell_images.tscn` vi mette le immagini) e non va in git. Il logo di Godot all'avvio è spento (`boot_splash/show_image`), anche in nativo.
- **Due pacchetti.** Il titolo aspetta solo il motore (`index.wasm`, 39,5 MB, circa 10 compressi dal server) e `index.pck` (7,7 MB: codice, disegni piccoli, suoni, prima ala). Fondali, musiche e toni delle altre ali e immagini dei finali stanno in `later.pck` (22 MB), che la pagina scarica mentre si gioca.
  - L'elenco lo fa `tools/web/later_pack.gd` a ogni export, e lo scrive anche in `exclude_filter` del preset "Web": non va tenuto a mano. Una stanza nuova della prima ala va aggiunta lì a `FIRST`.
  - `LaterPack.ready_for` (`scripts/later_pack.gd`) lo monta quando serve; se non è ancora arrivato, `main._load_room` aspetta sul nero con «Scarico il resto dell'Istituto…» e il gioco in pausa. In nativo non c'è nulla da aspettare.
- **GitHub Pages:** https://dslv-tech.github.io/project-kintsugi/, dal ramo `gh-pages` (solo il contenuto di `build/web`). Non segue il codice: va ripubblicata.
- **Anteprima del link** (WhatsApp e simili): i tag `og:` in `shell.template.html`, con indirizzi completi. L'immagine `condividi.jpg` la fa `shell_images.gd` a ogni export, dal dipinto del titolo e dal logotipo. WhatsApp tiene in memoria l'anteprima vecchia di un indirizzo già mandato: per rivederla, aggiungere `?` e qualcosa in fondo.
- **Come app:** `tools/web/manifest.webmanifest` e le icone (da `icon.svg`, stesso script). Sul telefono la pagina dice come aggiungerlo alla schermata Home (`#install`), durante il caricamento e sotto «Gira il telefono»; non lo dice se è già installato o dentro un'altra pagina (itch).
- Su itch: tipo HTML, "This file will be played in the browser", dimensione 1280×720, pulsante schermo intero attivo.
- Per provarlo in locale c'è la configurazione `web-build` in `.claude/launch.json`: un server Python su `localhost:8765`.
- **Musiche sul web.** Il browser decodifica un brano intero la prima volta che parte: 285–391 ms di gioco fermo, 1,2 s dopo l'ingresso in ogni ala nuova. Ora `Sfx.loop` lo fa subito (`AudioServer.register_stream_as_sample`), mentre `main` carica la stanza dietro il nero: quel nero dura circa 0,3 s in più, una volta per ala, e nel gioco restano punte di 39–86 ms.
- **Provato il 23/12/2026** nel browser integrato (Chromium, WebGL 2): titolo, opzioni, intro, dialoghi, culla, cambio di un tasto, ricarica della pagina, Continua con il tasto cambiato; tutte le stanze caricate una per una, senza errori in console. Fluidità in `docs/prestazioni.md`. Non provati: Safari, Firefox, un gamepad, lo zip caricato su itch.io.
- **Riprovato il 24/12/2026**, stesso browser: partita nuova, Continua al Montacarichi, messaggio 214 di Nora, rete delle culle, pausa, ingresso e primo scontro con Moretti, senza errori in console. Sulla build delle 17:10: Continua al Centralino, la porta chiusa e le sue due battute. La sera, su una copia di prova con Elia invulnerabile e i primi due corpi di Moretti a un punto vita: la scena dei tre colpi fino al terzo corpo, e l'acqua nuova allo Sfioratore, senza errori di shader in console.
- **Riprovato il 25/12/2026** stesso browser: Continua in Settori (Rigetto corazzato, Custode) e in Officina (forgia), senza errori in console; la nuova corazza sulla build delle 02:17.

## Regole di lavoro (richieste dall'autore)

1. **Pixel art vera e nitida**: niente vettori, niente sfumature morbide, niente scale non intere.
2. **Guarda l'output reale, non il codice.** Prima di mostrare qualcosa, ingrandisci le catture e cerca i difetti. Non dire "verificato" per cose solo dedotte.
3. Arte generata con **Gemini** dall'estensione Claude in Chrome. PixelLab è stato abbandonato. Non toccare mai il token PixelLab dell'autore.
4. Non usare le immagini `Gemini_Generated_Image_*.jpeg` in `~/Downloads`: appartengono a un altro progetto.

## Pipeline dell'arte

1. **Generare con Gemini.** Nella chat Gemini si scrive il prompt e si invia. Poi lo script JS prende l'ultima `img` con alt "AI generated", la disegna su un canvas e la scarica come `kintsugi_gemini_<nome>.png`.
2. **Archiviare.** `mv ~/Downloads/kintsugi_gemini_<nome>.png assets/source/gemini/raw/`, poi copiarla come `assets/source/gemini/<nome>.png`.
3. **Elaborare.** `uv run -q tools/process_gemini.py [nome ...]` (senza nomi: tutti) legge il `MANIFEST` dello script e scrive in `assets/art/`. Art.SCALE = 2 texel per pixel di mondo. I fondali sono ridotti a 64 colori; i pixel saturi (schermi, lampade, ruggine, LED) hanno almeno il 30% del peso nella scelta della palette, altrimenti il grigio del muro se li mangia.
4. **Importare in Godot** (comando di import qui sopra).

## Pipeline dell'audio

1. **Generare.** Suoni con ElevenLabs `text_to_sound_effects` (fino a 5 s, `loop` per i toni di stanza), musiche con `compose_music`. I prompt usati e quelli scartati sono in `docs/audio-prompts.md`. L'abbonamento ElevenLabs dell'autore è finito il 20 dicembre 2026: ora l'account è a consumo, e l'autore ha detto di usare i crediti rimasti (circa 7800 il 22 dicembre). I suoni del 23 dicembre vengono invece dal connettore ElevenLabs di Claude (abbonamento starter, 5182 crediti usati su 30150; musiche `eleven_music_v2_5`, suoni `eleven_text_to_sound_v3`).
2. **Archiviare** in `assets/source/elevenlabs/<nome>.mp3` (musiche in `music/`, candidati scartati in `alt/`). Suoni presi altrove vanno in una loro cartella, con la licenza nel MANIFEST (oggi solo `assets/source/freesound/`, CC0).
3. **Elaborare.** `uv run -q tools/process_audio.py [nome ...]` scrive `assets/audio/<nome>.ogg` secondo il `MANIFEST`:
   - `shot`: mono, tagliato il silenzio iniziale, sfumato in coda, portato a un volume comune;
   - `loop`: stereo, la coda sfumata sulla testa (niente tic alla giuntura);
   - `slices`: più colpi tagliati da una sola registrazione, `<nome>_1.ogg`, `<nome>_2.ogg`…; il gioco ne suona uno a caso (`AudioStreamRandomizer`);
   - `pitch`, `band` e `soft` (altezza, banda di frequenze, picchi arrotondati) per le voci che ne hanno bisogno: l'export web non applica effetti ai bus, quindi i filtri vanno nel file;
   - `music`: un brano che riparte da `start` (deve coincidere con `Sfx.MUSIC_LOOPS`).
4. **Importare in Godot.** `Sfx` usa il file se c'è, altrimenti il suono sintetizzato di riserva (`Sfx.SYNTH`). Il blip dei dialoghi resta sintetizzato.
5. **Controllare senza orecchie.** Da qui non si ascolta: ogni candidato è stato misurato (energia sopra i 250 Hz, cioè quanto si sente da un portatile; salto alla giuntura) e guardato come spettrogramma. **Decide l'autore ascoltando.**

## Come sono fatte le stanze

- Layout testuali in `scripts/rooms_data.gd`: `#` muro, `=` passerella, `^` liquido, `w` getto d'acqua, `v` gocciolio, e così via. La legenda è in cima al file.
- `scripts/room.gd` disegna i blocchi:
  - `terrain.png` per i bordi, con il periodo dei mattoni misurato;
  - un'ombra di profondità a gradiente, in base alla distanza dall'aria più vicina in ogni direzione;
  - le passerelle (`catwalk_strip`), ripetute campata per campata. Ogni ala ha la sua (`CATWALKS` in `room.gd`: texture, righe e campata misurate); le ali senza voce usano `catwalk_strip`. Per una nuova: rifare `catwalk_strip` con Gemini cambiando solo il materiale, piastre alte 40 px (l'altezza in `process_gemini.py` include quello che pende sotto), poi misurare righe e campata dove la giuntura combacia meglio.
- **Muri di ogni ala.** `WINGS` in `room.gd` dà a ogni ala una sigla; `tools/wings/<sigla>.py` ne disegna la grafica via codice (`uv run tools/wings/<sigla>.py`, poi `--import`):
  - `terrain_<sigla>`: più versioni del muro impilate, con le stesse misure di `terrain.png`; il gioco ne sceglie una ogni 62×16 px, sempre la stessa per stanza. `save_terrain` rifiuta una versione che lascerebbe vedere la giuntura;
  - `face_`, `hang_`, `tuft_`: dettagli dentro i blocchi, appesi ai soffitti, posati a terra. Senza un file si torna al muro comune.
- **Animazioni dei fondali** (in `"fx"`): `anim` (striscia dipinta, `scripts/plate_anim.gd`), `leds` (`scripts/plate_leds.gd`), `steam`, `caustics`. Nelle arene dei boss poche e rare.
- **Vedere tutte le stanze:** `ROOMS=lab,ducts OUT=cartella $G --audio-driver Dummy --path . res://tests/wing_capture.tscn`.
- **Fondali.** `scripts/backdrop.gd` disegna `bg_<stanza>.png` con parallasse 0,6. I fondali devono mostrare **solo il muro di fondo**: niente pavimenti, sporgenze o prospettiva, perché con il parallasse non si allineerebbero ai blocchi. Oggetti e acqua sono oggetti di livello, non pittura. I vecchi fondali "diorama" sono in `raw/bg_*_scene.png`.
- **Strato di profondità** (`scripts/depth_layer.gd`, chiave `"depth"` di una stanza: `[pezzo, x, y]`). Oggetti dipinti fra il muro di fondo e la stanza. Solo in orizzontale: in verticale seguono la stanza, così ciò che pende resta attaccato al soffitto. La x è il punto in cui il pezzo sta quando la vista è centrata lì.
  - **Un pezzo davanti al muro deve scorrere più in fretta del muro.** Il fondale di una stanza larga 640 andrebbe alla velocità della stanza (1,0), e un pezzo a 0,8 sembrerebbe scivolare dietro il muro. Per questo le stanze con `"depth"` fanno arretrare il fondale ad al massimo 0,8 (`Backdrop.max_speed`: si perdono 32 px dipinti per lato) e i pezzi vanno a metà strada fra il muro e 1.
  - `col_` va dal soffitto al pavimento (ripetuto capovolto), `hang_` pende. Tutti gettano un'ombra sul muro: senza, sembrano strisce di carta da parati.
  - Niente pezzi in primo piano: radici, cavi e catene sopra i mattoni del soffitto sembravano errori (giudizio dell'autore).
  - Li ritaglia `uv run tools/depth_layers.py` (poi `--import`) dai fogli `depth_<ala>` di Gemini; misure e toni sono in cima allo script.
  - Li hanno 25 stanze. Restano fuori le arene dei boss, l'Archivio (arena del Custode), il Deposito degli Scarti e la Soglia (le tende rosse sono allineate alle porte dipinte, il fondale non può arretrare).
  - **Pochi, e in punti vuoti del muro**: mai davanti a fuoco, lampade, finestre, monitor, scritte, memorie e frammenti, né dietro gli anelli del filo d'oro; una catena con gancio vicino a un anello sembra un appiglio. Nelle ali chiare le colonne sono più chiare dei muri della stanza, altrimenti sembrano un ostacolo.
  - `OUT=cartella $G --audio-driver Dummy --path . res://tests/depth_capture.tscn` riprende tutte le stanze con i pezzi e senza (`ROOM=vivaio,colture` per sceglierle, `STEP=6` per un filmato); la finestra deve essere visibile.
- **Effetti di stanza.** Sono nella chiave `"fx"` di ogni stanza in `rooms_data.gd`, con coordinate UV del fondale: `lamp`, `alarm`, `fire`, `screen`, `sparks`, `dust`, `fog`, `bubbles`, `arc`, `flames`.
- **Acqua.**
  - `scripts/entities/leak.gd` è il tubo: buca il foro e disegna l'acqua davanti con il mezzo bordo lontano sopra.
  - `scripts/water_fx.gd` è il getto: fila per fila, con increspature e gocce.
  - Lo smoke test controlla che ogni perdita cada su un blocco.
- **Fuoco.** `scripts/fire_fx.gd`: celle grandi un texel del fondale (come Elia), un cono eroso da rumore che sale, una rampa di 7 colori, 12 fps. Lo usa `"flames"` sopra la forgia dell'officina.

## Stato attuale

**Titolo e intro rifatti (25/12/2026).** Il filo è l'oro di Elia.
- **`GoldSeams`** (`scripts/ui/gold_seams.gd`, `shaders/gold_seams.gdshader`): i battiti corrono dal petto lungo le vene e i cavi, sopra il dipinto. Le vene sono tracciate a mano in `tools/gold_seams.py`, che scrive `title_seams.png` e `intro_seams.png` (rosso: quanto oro; verde: distanza dal cuore). **Se si rifà `title` o `intro`, si ritracciano le linee e si rilancia lo script.**
- **Titolo** (`title.gd`): apre al buio, il logotipo si ricompone, l'oro lo riempie e riaccende la stanza; il menu risponde da 1,9 s, un tasto salta l'apertura senza scegliere nulla. Il dipinto è un `Backdrop` con `still = true`: gli effetti sono in `Title.FX`, gli stessi delle stanze. Logo in alto, menu al doppio (`MenuList.times`), voci con un `detail` in piccolo (stanza di Continua, conferma di Riattiva). Riattiva spegne la stanza, l'oro per ultimo.
- **Intro** (`intro_card.gd`), 13 s: monitor con griglia e vene d'oro a ogni battito; dalla mano al viso mentre il firmware si avvia; ECO in primissimo piano; la stanza intera e il buio. Solo ingrandimenti interi, i pixel restano regolari.

Fatto nell'ultima sessione (titolo, intro, gocce a tempo, prestazioni):
- **Logotipo nuovo del titolo** (`scripts/ui/title_logo.gd`, classe `TitleLogo`). KINTSUGI in capitali smussate come ceramica smaltata (contorno scuro, luce in alto, ombra in basso), spaccate da una crepa e saldate d'oro.
  - L'oro sta solo dove lo smalto si è rotto: dentro le lettere, mai negli spazi.
  - All'apertura i cocci di ogni lettera si avvicinano e si chiudono, la crepa resta scura, poi l'oro la riempie da sinistra con il suono `repair`. Ogni 5 s un riflesso corre lungo la saldatura.
  - Le lettere sono poligoni in pixel (`GLYPHS`), la crepa è casuale ma fissa (`SEED`). L'immagine si fa una volta, un texel per pixel di vista, quindi resta nitida.
  - Sopra c'è PROJECT spaziato, sotto l'Istituto. **Niente motto: l'autore non lo vuole.**
- **Intro nuova** (`scripts/ui/intro_card.gd`, classe `IntroCard`), circa 11 s, saltabile come prima (*superata: vedi sopra*):
  1. su nero il monitor della Vasca 12, la linea piatta col suo tono;
  2. tornano i battiti (bip, picco, BPM che sale) e a ogni battito il viso lampeggia;
  3. al terzo battito lo schermo si accende come un CRT sul primo piano di Elia (l'illustrazione a 2×, con le righe di scansione);
  4. in alto a sinistra il firmware si avvia; la riga "SEGNALE ESTRANEO" prima mostra ECO in ambra («...c'è qualcuno?») che trema, poi FILTRATO;
  5. stacco sull'intera stanza e la riga finale VASCA 12 · OSPITE RIATTIVATO.
  - Tre suoni nuovi da ElevenLabs (`monitor`, `flatline`, `power_on`). `Sfx.play` ora restituisce il player, per fermare la linea piatta.
- **Le gocce dei Serbatoi cadono a tempo con la musica** (richiesta dell'autore).
- **Prestazioni misurate:** `tests/perf_test.tscn` e `docs/prestazioni.md` (risultati e lista di miglioramenti). In sintesi: in nativo c'è margine ovunque; sul web le piastrelle delle stanze fanno da 300 a 1250 chiamate di disegno e l'Officina costa 15 ms a fotogramma; l'acqua dei tubi è il 90% della CPU dei Condotti. Il logotipo si costruiva in 241 ms, ora 25.
- `flow_test` controlla anche che il logotipo si ricomponga e che l'intro parta (i battiti) prima di saltarla. Le cinque suite passano: serbatoi 107, smoke 64, flood 21, grapple 27, flow 12. Zip web rifatto: 17,5 MB.

Sessione precedente (suoni da ElevenLabs, relitti, forgia):
- **Tutti i suoni e le musiche vengono da file** (ElevenLabs, vedi *Pipeline dell'audio* e `docs/audio-prompts.md`). Quelli sintetizzati non si sentivano: il tono dei Serbatoi stava quasi tutto sotto i 200 Hz, che un portatile non riproduce.
  - 28 effetti, i toni di stanza `amb_ala` (neon, ventilazione) e `amb_serbatoi`, il gorgoglio `gurgle`.
  - Due musiche di 2 minuti: `music_ala` (piano, violoncello, pad, re minore) per l'Ala e il titolo, `music_serbatoi` (pulsazioni come un battito, che crescono) per i Serbatoi; riparte da 20 s. Cambiano con l'ala (`Sfx.MUSIC`), in dissolvenza. In Overdrive musica e ambiente scendono di tono.
  - **Il tono dei Serbatoi non ha più gocce.** Il primo, con rivoli e gocce da vicino, all'autore sembrava «uno che fa la pipì in un bagno minuscolo». Ora è un sibilo d'aria con il ronzio di una pompa. Le gocce sono a parte: sei gocce vere tagliate da «water_drops.wav» (Freesound, CC0, scelto dall'autore), ognuna con intonazione diversa.
    - **Cadono a tempo con la musica** (richiesta dell'autore): una a ogni colpo del battito di `music_serbatoi`, cioè ogni 2,1545 s (due battiti a 55,7 BPM). Griglia misurata sul file: 41 colpi tra 24 e 111 s, 30 ms di scarto medio; i primi 24 s, senza battito, tengono la stessa griglia (`Sfx.BEATS`, `Sfx.DRIPS`). *Superato: con le musiche d'azione la griglia è un'altra, vedi «Musiche d'azione» in fondo.*
    - `Sfx` legge la posizione del brano (`get_playback_position` più il mix già pronto), quindi resta a tempo anche in Overdrive, quando la musica rallenta. Al ritorno del loop (da 112 a 20 s) e durante la dissolvenza da un'altra ala la griglia si riallinea senza gocce fuori tempo.
    - Se si cambia la musica dei Serbatoi, la griglia va rimisurata (come in questa sessione: picchi del battito sotto i 120 Hz, retta ai minimi quadrati).
  - **La forgia crepita** (`forge`): un `AudioStreamPlayer2D` alla bocca della forgia, si sente solo avvicinandosi (fino a 420 px).
  - `Sfx` sintetizza solo i suoni che non hanno un file. All'uscita libera gli stream (`_exit_tree`): con l'audio vero l'errore "resources still in use at exit" sparisce; nei test headless resta, perché il driver audio finto non rilascia gli stream.
- **I nemici in corto restano come relitti** (`Enemy._shorted`, richiesta dell'autore). Prima sparivano. Ora il corpo cade sulla schiena (un quarto di giro: i texel restano interi), si scurisce, perde la luce e sprizza qualche scintilla. In acqua affonda piano (40 px/s), anche attraverso galleggianti e passerelle, fino al fondo vero. Conta come sconfitto (frammenti, battute `first_reject`/`first_washer`), ma non colpisce più e non si colpisce, e il filo non lo prende.
  - Tornando in una stanza allagata, i nemici sott'acqua sono già relitti (`Room._place_enemy`). Prima non c'erano proprio.
  - Prepara le idee dell'autore per dopo: nemici a tenuta stagna, una tuta per Elia, un livello sott'acqua (in `docs/atto-ii.md`).
  - `serbatoi_capture` mostra i relitti sott'acqua, sul fondo asciutto e il corazzato della Vasca (`wreck_*.png`). Durante le attese tiene fermo Elia: prima a volte usciva da una porta e la cattura finiva in un'altra stanza.
- **Fiamma della forgia con Gemini: provata e scartata.** Gemini ha fatto un buon foglio di 8 fiamme (`assets/source/gemini/raw/fx_forge.png`), ma all'autore piace di più la fiamma procedurale, che resta.
- `tools/process_gemini.py` ora accetta i nomi da elaborare, come `process_audio.py`.
- I test controllano relitti, tono dell'acqua, gocce (e che cadano sul battito: nel test 6 gocce, al massimo 23 ms fuori), gorgoglio e i tre suoni nuovi. Le cinque suite passano: serbatoi 107, smoke 64, flood 21, grapple 27, flow 10.
- Zip web rifatto da zero: 17,4 MB (pck 7,5 MB: i 3,7 MB in più sono soprattutto le due musiche), export senza errori. Non provato nel browser.
- **Da ascoltare dall'autore:** tutto. Da qui i suoni sono stati solo misurati.
- **Gli ultimi tre suoni** (chiesti dall'autore dopo, sempre ElevenLabs):
  - **galleggiante** (`creak`, due varianti tagliate da un solo lamento di metallo): scricchiola quando si stacca dal fondo, quando si posa e ogni 4–8 s mentre va su o giù. È posizionale (si sente fino a 360 px) e i galleggianti di una stanza fanno a turno (uno ogni 1,5 s al massimo): nella Vasca sono quattro sulla stessa riga e si alzano insieme;
  - **uscita dall'acqua** (`emerge`, acqua che cola dai vestiti): parte quando Elia, uscito dall'acqua, tocca un pavimento asciutto entro 0,6 s. Una bracciata in superficie lo fa uscire per un attimo ma lo fa ricadere, e quindi tace (misurato nel test: due uscite a bracciata senza suono, tre sulla sponda con suono);
  - **oscillazione** (`swing`, un fruscio): ogni volta che passa sotto l'anello sopra i 150 px/s, a terra no.
  - `serbatoi_test` guarda cosa suonano i player a ogni passo (`_listen`) e controlla i tre suoni.

Sessione precedente (i suoni sintetizzati, ora sostituiti): toni di stanza per ala (`Sfx.set_area`, chiamato da `main._load_room`), gorgoglio dell'acqua che si muove (`Flood`: sale in 0,6 s, si spegne in 1,2 s, più grave quando l'acqua è lenta), carica del Lavandaio (`pressure`). La logica è rimasta; i suoni sintetizzati sono stati sostituiti dai file.

Sessione precedente (il Lavandaio):
- **Nemico nuovo, il Lavandaio** (`scripts/entities/washer.gd`, classe `Washer`, carattere `L` nei layout). Un inserviente riparato male: maschera antigas, grembiule di gomma, tanica d'acido sulla schiena e una lancia. Sprite Gemini `washer.png`, 7 pose come il Rigetto: quattro di camminata, carica, spruzzo, colpito.
  - Cammina piano sul suo bordo (16 px/s) e si gira ai bordi, ai muri e alle porte, come un Rigetto.
  - Se vede Elia davanti a sé, sul suo livello (fino a 104 px avanti e 28 px sopra o sotto) e senza muri in mezzo, si ferma, carica la lancia per 0,7 s e lancia un globo d'acido. Poi aspetta 2,2 s.
  - Il globo cade sul pavimento del Lavandaio, esattamente dove stava Elia: se è ancora lì lo colpisce, se si è spostato lascia una **pozza** che brucia per 4 s (lampeggia nell'ultimo secondo). La pozza si allarga solo sul pavimento: non sporge dai bordi.
  - Nell'acqua il globo si spegne, e l'acqua che sale lava via le pozze. Il Lavandaio è un corpo riparato: l'acqua lo manda in corto.
  - 4 punti vita, 4 frammenti. Il filo non lo prende: non ha piastre.
  - Alla prima morte, riga `first_washer` (FIRMWARE due volte, poi ECO), anche se muore in corto.
  - Suoni nuovi: `spray` e `sizzle`.
- **Dove:**
  - sulla sponda sinistra della Vasca. Chi aspetta sull'ultimo galleggiante, un gradino sotto la sponda, è nel suo campo e prende l'acido. Il test sale sulla sponda mentre lui si allontana e lo colpisce alle spalle, senza farsi toccare;
  - sulla sporgenza d'uscita della Galleria, dove si atterra dall'ultimo anello.
  - Un primo tentativo su un pilastro della Galleria era troppo stretto: dal contatto all'acqua il passo era breve, e nel test Elia ci moriva.
- **Test.**
  - `serbatoi_test` combatte entrambi i Lavandai (`_fight`), aspetta che le pozze si asciughino e controlla `first_washer`.
  - `serbatoi_capture` mostra il Lavandaio che cammina, carica, lancia, e la pozza (`washer_*.png`). Il foglio `docs/lavandaio.png` le mette insieme.
  - Tutte e cinque le suite passano: serbatoi 99 controlli, smoke 64, flood 21, grapple 27, flow 10.
- Zip web ricostruito con il Lavandaio: 13,9 MB (pck 3,7 MB), export senza errori. Non provato nel browser.
- **Da provare dall'autore:** velocità, tempi di carica e ricarica, durata delle pozze, punti vita, e se i due posti sono giusti. Sono valori nuovi.

Centralino, le cinque stanze (vedi atto-ii.md, «Centralino: cinque stanze»):
- **Cancello del Recinto.** Nuova chiave `"gate": [porta, beat]` di una stanza: quella porta ha una saracinesca già chiusa (`Shutter.shut`) finché il beat non è letto. Il Recinto ha `"gate": ["2", "gorilla_end"]`; battuto il gorilla, `seal_doors(false)` la alza insieme alle altre. `Room._shutters` tiene una saracinesca per porta, così chiudere le porte non ne raddoppia una.
- Area `"Centralino"`: Dorsale dei Cavi, Sala di Smistamento, Studio di Valli (a schermo «Studio I.V.»), Il Centralino, Sala delle Linee, Quadro Generale. Fondali Gemini per tutte e sei (`bg_dorsale`, `bg_smistamento`, `bg_studio_valli`, `bg_centralino`, `bg_linee`, `bg_quadro`; prompt in art-prompts.md), con lampade, spie e allarmi in `fx`. Suono provvisorio (quello dell'Ala).
- La riga «Fine della vertical slice» è passata da `gorilla_end` alla memoria 11. Memorie rinumerate: Centralino 10–11, Ala 12–13.
- `tests/gorilla_test` ora si aspetta due saracinesche durante lo scontro (porta 1 e cancello).
- Non fatto: il boss del Centralino, i fondali, il suono.

Centralino, primo pezzo: l'osteotomo (provato in `prova_osteotomo`, nel gioco nello Studio di Valli):
- **Colpo caricato.** Con l'osteotomo, tenendo J: il pugno normale parte subito; dopo 0,45 s una lama di luce cresce dal pugno e suona `chisel_ready`; lasciando, colpo forte: 3 di danno (6 in Overdrive), portata 44 px, più hitstop e scossa. Lasciato prima, niente in più. Si annulla con lo scatto o il filo.
- **Muri incrinati (`X` nel layout, `CrackedWall`).** Un rettangolo di celle `X`, largo due e alto al massimo quattro, è un muro di mattoni dipinto (`cracked_wall.png`) con crepe d'oro dall'alto in basso; solido, si apre solo al colpo caricato (`wall_break`) e resta aperto per sempre (chiave `cracked:<stanza>:<x>,<y>` in `memories_read`, come il gorilla battuto).
- Altare `"chisel"`, testo `chisel_unlock` (nel gioco e in script.md). Due suoni nuovi da ElevenLabs, misurati e non ascoltati.
- Valori da far provare all'autore: tempo di carica, danno, portata. I nemici che camminano non vedono ancora i muri `X` come muri.
- Aiuto (F1): ci sono le righe dell'osteotomo e della pistola a resina.

Porta del Recinto chiusa durante lo scontro:
- Quando il gorilla vede Elia (`gorilla_intro`) una saracinesca d'acciaio scende davanti alla porta, un tile dentro la stanza, con una spia rossa; quando è battuto si rialza. Se Elia muore, la stanza si ricarica e la saracinesca non c'è finché il gorilla non lo rivede.
- `Room.seal_doors(true/false)` chiude o riapre tutte le porte della stanza con `Shutter` (`scripts/entities/shutter.gd`): pronto per altri boss. Liscia, senza appigli dipinti.
- `gorilla_test` controlla che scenda, che Elia non passi e che si rialzi; `gorilla_capture` ne fa un fotogramma (`5_shutter`).
- La culla è uscita dall'arena: ora è sulla sporgenza in cima al Pozzo, accanto alla memoria 9 e alla porta del Recinto. Morendo nello scontro si riparte da lì. Il Recinto ha solo un punto di partenza `P` vicino alla porta, per chi lo carica direttamente (test, `start_room`).

Barra della vita del gorilla:
- In basso al centro, sopra i comandi: il nome («Prototipo P-3») e una barra rossa, non oro (l'oro dell'HUD è di Elia). Compare da `gorilla_intro` finché non è battuto, si nasconde sotto i dialoghi.
- Una tacca a metà segna la seconda fase; da lì la barra pulsa. A ogni colpo lampeggia, e la parte persa scende piano dietro, così ogni colpo si legge.
- Qualsiasi nodo nel gruppo `"boss"` con `boss_active()`, `hp`, `HP`, `TITLE` e `_angry` usa la stessa barra (`hud.gd`, `_draw_boss`).

Suoni di gatti, cani e gorilla (ElevenLabs, prompt in `audio-prompts.md`; timbri da robot per gatti e cani):
- Gatto da corsia: `mew` quando scappa, `hiss` quando il randagio carica (al posto del `hit` sul salto). Cane da traccia: `growl` quando si accuccia, `bark` quando salta. Gorilla: `roar` quando vede Elia e all'entrata nella seconda fase (al posto di `overdrive_on`), `pound` per i pugni a terra e l'atterraggio (al posto di `kill`).
- Misurati, non ascoltati: tutti sopra i 250 Hz, un evento solo ciascuno, volumi vicini a `hit` e `kill`. I suoni non sono posizionali, ma partono solo quando la bestia vede Elia, quindi è sullo schermo. **Decide l'autore ascoltando.**

Suono della Serra:
- **Ambiente e musica propri** al posto di quelli dei Serbatoi (ElevenLabs, prompt in `audio-prompts.md`): `amb_serra` (nebulizzatori, ventola, reattori delle lampade, pompa di un'incubatrice; niente gocce) e `music_serra` (pad umidi che respirano, marimba e kalimba, violoncello; riparte da 16 a 116 s, dove il volume coincide). Misurati, non ascoltati: l'ambiente ha tutta l'energia sopra i 250 Hz, la musica il 34% (quella dei Serbatoi il 4%). **Decide l'autore ascoltando.**
- Nella Serra non cadono gocce a tempo: `DRIPS` resta solo per i Serbatoi.

Fondali della Serra:
- **Cinque fondali Gemini**, solo muro, nella stessa chat dell'account Pro con `bg_sfioratore` come riferimento: `bg_camera_stagna` (paratia con portello tondo), `bg_vivaio` (scaffali con tessuto rosa), `bg_colture` (barattoli di coltura, incubatrici, cappa), `bg_pozzo` (radici carnose dai tubi rotti), `bg_recinto` (murale della giungla, graffi, cancello a sinistra). Temi in `art-prompts.md`; catture in `docs/serra_fondali.png`.
- Luci agganciate alle lampade dipinte (chiave `"fx"`): la lampada a gabbia calda in quattro stanze, la luce fredda in cima al Pozzo, le quattro lampade da coltivazione accese del Vivaio (quella spenta resta spenta), la spia verde della Camera stagna, l'oblò della cappa nelle Colture. In più nebbia in basso, e polvere nel Pozzo e nel Recinto.
- **Da guardare in gioco:** le mensole dipinte del Vivaio sono orizzontali e potrebbero sembrare piattaforme.

Sessione precedente (grafica dei Serbatoi):
- **Cinque fondali Gemini**, uno per stanza, solo muro come gli altri: `bg_sfioratore`, `bg_vasca`, `bg_pompe`, `bg_galleria`, `bg_cisterna`. Prompt in `art-prompts.md`.
  - Sfioratore: cemento con linee d'acqua e una bocca di troppopieno sbarrata. Vasca: piastrelle macchiate a strati. Sala pompe: lamiere rosse e un collettore con saracinesche. Galleria: il fronte di tre serbatoi rivettati. Cisterna: mattoni bagnati con archi ciechi e un raggio di luce dall'alto.
  - Luci agganciate a quello che è dipinto (chiave `"fx"`): lampada dello Sfioratore, neon della Vasca, lampeggiante e spie della Sala pompe, raggio della Cisterna, più nebbia e polvere.
  - Tolta con una modifica Gemini l'asta graduata dipinta in Sfioratore e Cisterna: in gioco sembrava una scala a pioli, e nel gioco non ci sono scale.
- **Galleggiante** (`assets/art/pontoon.png`): un ponte su un serbatoio di galleggiamento, largo tre tile come ogni `ggg`. A riposo il serbatoio è tagliato al pavimento, così poggia invece di sporgere; in acqua la parte sotto la superficie resta velata.
  - `process_gemini.py`: un oggetto singolo può essere ridotto a una larghezza fissa (`"width"`) invece che a un'altezza.
- Catture in gioco delle cinque stanze e del ponte di galleggianti: `docs/serbatoi_fondali.png`.
- Lo zip web ora pesa 13,9 MB (`index.pck` 3,7 MB, per i cinque fondali).
- **Valvola e anello** sono dipinti: `valve.png` (quattro angoli della ruota) e `ring`, `ring_aim`, `ring_held` (un disegno per stato).
- **Da guardare in gioco:**
  - la Vasca è più chiara delle altre stanze;
  - nella Sala pompe le saracinesche dipinte sono ruote rosse, simili alle valvole che si girano: lì non ce ne sono, ma un giocatore potrebbe provarci;
  - sempre nella Sala pompe l'anello sopra la fossa ha poco contrasto con le lamiere rosse.

Sessione precedente (le stanze dei Serbatoi):
- **Cinque stanze vere** in `rooms_data.gd` (`SFIORATORE`, `VASCA`, `POMPE`, `GALLERIA`, `CISTERNA`), generate da uno script di riempimenti per rettangoli e poi incollate. Si entra dalla nuova **porta 6 dell'Archivio**, in basso a sinistra.
  - Chiavi nuove nei dati di stanza: `"area"` (nome dell'ala, lo mostrano HUD e pausa; di default "Ala di Risveglio"), `"beat"` (dialogo la prima volta che si entra), `"graft"` (l'innesto dell'altare: `Altar` ora vale per qualunque innesto), `"rise"` dentro `"flood"`.
  - **Sfioratore.** Riga `flood_enter` all'ingresso, una culla. Bacino asciutto con due Rigetti: la valvola a destra lo riempie fino all'orlo delle sponde e li manda in corto, quella a sinistra lo svuota. Si passa sulle passerelle o, ad acqua bassa, dal fondo.
  - **Vasca di decantazione.** Sponde alte, quattro galleggianti sul fondo, un Rigetto corazzato che la spada non ferisce. Si scende, lo si salta, si gira la valvola sul gradino e si fa un passo sul galleggiante: l'acqua alzata manda in corto il Rigetto e fa dei galleggianti un ponte fra le sponde. La valvola sulla sponda destra svuota: c'è un frammento nella nicchia.
  - **Sala pompe.** Altare del Filo d'oro in una fossa asciutta, con una culla. Un anello sopra la fossa, dove sbagliare non costa niente. L'uscita si raggiunge solo salendo sul filo del secondo anello.
  - **Galleria dei serbatoi.** Tre vasche profonde fra pilastri, con gli anelli alle stesse distanze del prototipo approvato. All'ingresso un Rigetto corazzato (piastra strappata col filo); sopra la seconda vasca un Custode, che tirato giù va in corto. Memoria 6 su una mensola sopra l'uscita, salendo sul filo.
  - **Cisterna.** Si entra in alto a destra; tre anelli in alto portano all'uscita a sinistra. Lì c'è la paratia verso la Serra, sigillata, con il terminale `cistern_end`: ora contiene la riga di fine vertical slice, tolta da `archive_file`. In fondo c'è l'altra memoria dei Serbatoi (`memory_7` nei dati): presa, l'acqua sale fino a una tile sotto le sporgenze alte (`"rise": {"to": 10, "speed": 18}`), e si risale a sinistra su passerelle e un anello. Rientrando, la Cisterna è già piena.
- **Livello dell'acqua salvato** per stanza in `GameState.flood_levels`, anche nel file di salvataggio. Un Rigetto che nascerebbe sott'acqua non viene ricreato.
- **Nessun numero di memoria a schermo.** Il toast dice solo "MEMORIA RECUPERATA", la pausa "Memorie" e "Quelle ritrovate brillano": il conteggio avrebbe mostrato il numero da evitare.
- **Mappa e minimappa** (`scripts/ui/map_view.gd`, stessa geometria per entrambe). La pagina Mappa sta nella pausa e si apre anche con M: solo ali e stanze visitate, culle, Elia e una freccia sulle uscite non ancora prese. La minimappa mostra l'ala corrente, grande quanto la parte vista, senza griglia né nome fisso.
  - Un'uscita dietro un cancello chiuso non ha freccia. Quella che dipende dal numero di memorie (Deposito degli Scarti) non ce l'ha mai: la stanza compare solo dopo esserci entrati.
  - Test: `tests/map_test.tscn`.
- **Camera.** Se l'anello che il filo tiene o prenderebbe è sopra il bordo dello schermo, la camera sale quanto basta (al massimo 80 px). Serve agli anelli per salire; quelli delle oscillazioni non la muovono.
- **Porte.** I Rigetti girano anche davanti a una porta (`Room.is_door_at`). Aiuto (F1): aggiunta la riga del filo, tasto U.
- **Test.**
  - `serbatoi_test` fa 94 controlli: dall'Archivio alla Cisterna salto per salto con input simulato, le porte nei due sensi, l'uscita dall'acqua anche dopo essere affondati, il salvataggio dei livelli.
  - `flow_test` ora aspetta lo stato invece di tempi fissi: con altri Godot aperti sulla macchina falliva.
- **Lezione sull'acqua, per le prossime stanze.**
  - Una bracciata dalla superficie alza i piedi di circa 26 px; da più in basso, molto meno. Un bordo una tile sopra l'acqua si raggiunge quindi solo dalla superficie.
  - Per questo l'acqua o arriva all'orlo (Sfioratore), o c'è un galleggiante (Vasca), o c'è un gradino a pelo d'acqua accanto al bordo (`=` sulla riga della superficie: Galleria, Cisterna).
  - Nelle oscillazioni i piedi scendono circa 19 px sotto il bordo di partenza: sotto gli anelli l'acqua deve stare almeno una tile più in basso.
- **Provato dall'autore: la salita dell'acqua nella Cisterna (18 px/s) è giusta.** Non cambiare la voce `"speed"` della Cisterna senza fargliela riprovare.
- **Da provare dall'autore:** il percorso intero, la camera che sale verso gli anelli alti.
- **Da fare.**
  - Suoni dell'Atto II (*fatti per i Serbatoi*); l'uscita vera verso la Serra.

Sessioni precedenti, dalla più recente.

Acqua della Piena:
- **Acqua** (`scripts/entities/flood.gd`, voce `"flood"` nei dati di una stanza: `{"level": riga, "valves": [riga, ...]}`). Una superficie che copre la stanza e si muove verso un livello a 28 px/s (`SPEED`), dopo 0,8 s di gorgoglio (`DELAY`).
  - È disegnata sopra stanza e corpi, solo sulle celle aperte (i muri restano asciutti): un velo scuro e una linea di superficie di un texel, con onde e riflessi.
- **Cortocircuito** (`player.gd`, `_water`). Con i piedi più di 6 px sotto la superficie (`WADE`), la resina va in corto: −1 integrità dopo 0,2 s, poi ogni secondo.
  - Niente teletrasporto come nelle vasche elettrificate: con l'acqua che sale non esiste un punto sicuro fisso. Le giunture lampeggiano di azzurro.
  - In acqua Elia va piano (95 px/s) e affonda lento. Spazio è una bracciata verso l'alto, che dalla superficie basta a uscire su un bordo di una tile.
  - `last_safe` non si aggiorna in acqua.
- **Valvole** (`valve.gd`, carattere `V`). Si girano con E e mandano l'acqua alla loro riga in `"valves"` (in ordine di lettura del layout). La freccia sopra la ruota dice se l'acqua salirà o scenderà; il testo del tasto lo ripete.
- **Galleggianti** (`pontoon.gd`, una fila di `g`). Piattaforme attraversabili da sotto che stanno sulla superficie e, con l'acqua bassa, poggiano sul pavimento. Si fermano 2 tile sotto il soffitto. Servono a dare un senso ad *alzare* l'acqua.
- **Nemici.** Ogni corpo riparato in acqua va in corto (`Enemy._shorted`, `Room.is_water_at`): un Rigetto che ci cammina dentro muore, e così un Custode tirato giù.
- **Stanza di prova** `prova_piena`, dalla porta destra di `prova_lotta`:
  - si svuota la vasca dalla sporgenza sinistra;
  - si prende il frammento nella nicchia in basso;
  - si riempie dalla valvola sul gradino e si sale sul galleggiante fino alla sporgenza alta.
  - C'è una culla; la porta sulla sporgenza alta riporta a `prova_filo`.
- **Disegno in codice** condiviso in `Art`: `texel`, `texel_line`, `texel_path` (li usano filo, freccia della valvola, cavi del Cantore).
- **Test** `flood_test` (cortocircuito, bracciata, valvole nei due sensi, nicchia, salita sul galleggiante, Rigetto in acqua). `grapple_test` prova anche la porta verso `prova_piena`.
- **Nota per i test.** La morte del primo Rigetto apre un dialogo che mette in pausa il gioco: segnare `first_reject` in `memories_read` prima.
- **Provato dall'autore: velocità dell'acqua e ritmo del corto sono giusti.** Non cambiare `Flood.SPEED`, `Flood.DELAY`, `SHORT_FIRST` e `SHORT_EVERY` senza fargliela riprovare.

Filo d'oro in combattimento:
- **Mira unica.** U prende il bersaglio migliore fra anelli e nemici agganciabili (`Enemy.can_yank`), con le stesse regole: portata 120 px, niente muri in mezzo, prima quelli davanti.
  - I nemici vengono marcati con le stesse staffe degli anelli (`Anchor.draw_aim`), intorno al corpo visibile (`Enemy.aim_box`).
- **Frustata.** Su un nemico il filo parte dal pugno (fotogramma del pugno, `FIST`) e torna indietro in 0,2 s (`LASH_TIME`). Prende il nemico nel punto `Enemy.hold`: sul Rigetto è la piastra.
- **Custode in volo** (`drone.gd`). Il filo lo tira giù: cade, si schianta (−1, quindi un pugno lo finisce) e resta a terra stordito per 2,5 s (`STUN_TIME`).
  - A terra non spara, non fa danno a contatto e non si può riagganciare. Poi l'occhio sfarfalla e riprende quota.
  - Se cade nel liquido elettrificato va in corto e muore.
  - **Provato dall'autore: 2,5 s a terra sono giusti.** Non cambiare `STUN_TIME` senza fargliela riprovare.
- **Rigetto corazzato** (carattere `R` nei layout, `Enemy.armored`). Porta una corazza sul busto, dipinta nelle stesse pose del Rigetto: `reject_armor.png`, che `process_gemini.py` (tipo `worn`) ricava da `reject.png` montandoci sopra `plate.png` (20×26 texel, dipinta sulla sua griglia: scalarla la sfoca). Il foglio di Gemini con la corazza addosso serve solo a dire, posa per posa, dove va e che cosa le resta davanti (mento, spalla): così allo strappo cambia soltanto la corazza. Se cambia `reject.png` o `plate.png`, rifare `reject_armor`. `Enemy.hold` del Rigetto è il centro della corazza.
  - I pugni rimbalzano ("clank", nessun danno). Il filo strappa la piastra, che vola verso Elia, cade, si posa affondata di `Art.FLOOR_SINK` e sparisce, e il Rigetto barcolla in avanti.
  - Un Rigetto senza piastra non si aggancia.
- **Stanza di prova** `prova_lotta` (due Custodi, due Rigetti corazzati, una vasca). Ci si arriva dalla porta sulla sporgenza alta di `prova_filo`.
- **Test.** `grapple_test` prova anche la porta, la piastra (pugno respinto, strappo, pugno a segno), il Custode (caduta, schianto, colpo finale, ripresa del volo) e il corto nel liquido.
- **Da fare.**
  - Decidere se anelli e nemici vicini creano confusione nella mira (ora vince il più vicino).

Filo d'oro, prototipo:
- **Meccanica** (`player.gd`, sezione "Filo d'oro"). Tenendo premuto U (grilletto destro sul gamepad), il filo si aggancia all'anello più vicino entro 120 px.
  - L'anello deve stare non sotto la mano e senza muri in mezzo. Quelli davanti hanno la precedenza su quelli dietro.
  - Elia oscilla; sinistra e destra spingono lungo l'arco. Un aggancio lontano si riavvolge a 64 px; su e giù accorciano e allungano il filo (da 28 a 120 px).
  - Rilasciando il tasto, la velocità resta e cala piano finché non tocca terra (`FLING_DRAG`).
  - Spazio stacca dal filo con un salto pieno. Anche un salto premuto subito dopo il rilascio conta (`coyote_t`).
  - Lo scatto, un colpo subito, il liquido elettrificato o la morte staccano il filo.
  - Posa: `hero_hang.png`, appeso a pugni chiusi. Il filo parte dal pugno più basso (`GRIP`, 43 px sopra i piedi) e Elia guarda verso l'anello.
- **Anelli** (`scripts/entities/anchor.gd`, carattere `o` nei layout). Pendono da un'asta fino al soffitto, se c'è entro 6 tile.
  - L'anello bersaglio si accende d'oro e ha quattro angoli che lampeggiano.
  - Dipinti: `ring` (ottone spento), `ring_aim`, `ring_held`, e l'asta `ring_rod`, di cui si ripete una fascia fino all'anello. Il filo resta in codice, è luce: un texel d'oro con riflessi che corrono verso l'anello.
- **Stanza di prova** `prova_filo` (`RoomsData.PROTOTYPES`). Non è in `ROOMS`, quindi non compare nella minimappa e non finisce nel salvataggio.
  - Contiene una vasca larga 10 tile, una di 16 con due anelli in fila e un anello sotto il soffitto per arrampicarsi fino a una sporgenza alta 6 tile.
  - `main.start_room` fa partire una stanza senza intro.
  - Per giocarla: `tests/grapple_room.tscn` (dall'editor: apri la scena e premi F6).
- **Test** (`tests/grapple_test.tscn`). Senza il filo la prima vasca non si passa nemmeno con salto e scatto. Col filo il test prova:
  - le due vasche, in entrambe le direzioni;
  - un anello preso al volo;
  - lo stacco col salto dal punto più basso;
  - l'arrampicata fino alla sporgenza.
- **Provato dall'autore: l'oscillazione è giusta.** Non cambiare portata, lunghezza del filo, spinta e velocità massima (`GRAPPLE_RANGE`, `ROPE_REST`, `SWING_ACCEL`, `SWING_MAX`) senza fargliela riprovare: le stanze dei Serbatoi si disegnano su questi valori.
- **Nota per i test.** Un `Input.action_press` fatto su `physics_frame` arriva al giocatore solo al passo di fisica successivo: va tenuto premuto almeno due passi.
- **Da fare.**
  - Riga nell'aiuto (F1) quando l'innesto entrerà nel gioco vero.
  - Grilletto del gamepad non provato.

Angoli e posa:
- **Angoli interni del terreno** (`room.gd`, `_draw_inner_corners`). Dove un pavimento incontra un muro che sale (o un soffitto uno che scende), pilastro e bordo si fermavano dritti e lasciavano un quadrato di mattoni nell'angolo.
  - Ora si uniscono a 45°, come una cornice, con una fuga scura di un texel lungo il taglio.
  - Si vede bene sul fondo delle vasche d'acqua nei Condotti, sul gradino dell'officina e sui muri dell'archivio.
- **Posa da fermo.** Prima Elia alternava guardia e posa rilassata ogni mezzo secondo.
  - Ora è rilassato (fotogramma 1 di `hero.png`) e respira: sopra il petto il corpo sale di un texel, la riga del petto viene ripetuta e niente viene scalato.
  - Va in guardia (fotogramma 0, respiro più rapido) solo con un nemico entro 110 px in orizzontale e 48 in verticale (`GUARD_RANGE`), o per 2,5 s dopo un colpo dato o ricevuto.
- **Archivio, coccio irraggiungibile.** La passerella era 64 px sopra il pavimento, mentre il salto arriva a circa 60.
  - Coccio e frammento lassù non si potevano prendere. Lo smoke test non se ne accorgeva perché metteva Elia già sulla passerella.
  - Aggiunto un gradino (`===` alla riga 19, colonne 11–13) tra il terminale e l'acqua.
  - Ora lo smoke test prova la salita salto per salto partendo dal pavimento (`_ledge_from_floor`, con direzione opzionale).
  - Regola per le stanze nuove: ogni punto alto va provato così.
- **Pagina Memorie senza numeri.** Le caselle non sono più numerate e il dettaglio mostra la stanza, così non compare mai un 7.
  - Restano i conteggi "n su 16" e il messaggio "MEMORIA RECUPERATA · n/16", che con la settima memoria mostreranno un 7.

Pausa:
- **Menu di pausa** (`scripts/ui/pause_menu.gd`): Riprendi · Memorie n/16 · Comandi · Opzioni · Torna al titolo.
  - Si apre con Esc, P o Start, solo quando il gioco non è già in pausa: niente pausa durante dialoghi, aiuto, cambi di stanza o morte.
  - Sotto la pausa l'HUD sparisce. F1 non può più togliere una pausa che non è sua.
  - Torna al titolo salva, azzera la partita (`GameState.reset_run()`) e ricarica la scena.
- **Memorie**: griglia di 16 caselle.
  - Le memorie trovate ruotano quando sono selezionate; quelle mancanti sono sagome scure.
  - Sotto la griglia: stanza, riga di ECO e riga del FIRMWARE, con i colori dei dialoghi.
  - Si usa con frecce o mouse.
- **Menu comune** (`scripts/ui/menu_list.gd`): titolo e pausa usano la stessa lista, con tastiera, gamepad e mouse, e la stessa pagina Opzioni.
- **Test.** Lo smoke test prova la pausa e la pagina Memorie, e ora fallisce se `main.gd` non compila; prima in quel caso diceva PASS. Il nuovo `tests/flow_test.tscn` prova il giro completo.
- Sul web la build va rifatta dopo ogni modifica. Lo zip in `build/` è aggiornato a questa versione. Nel browser, a schermo intero, Esc lo usa il browser per uscire: per la pausa c'è P.

Atto I secondo `docs/script.md`:
- **Memorie di ECO 1–5**, una per stanza: un coccio della tazza rotta, porcellana bianca con una venatura d'oro (`memory.png`, da Gemini).
  - Toccarlo mostra la riga di ECO e quella del FIRMWARE, più il messaggio "MEMORIA RECUPERATA · n/16".
  - Codice: `scripts/entities/memory.gd`, carattere `m` nei layout, chiave `"memory"` della stanza.
  - Posizioni:
    - laboratorio: angolo in alto a destra, sopra la passerella più alta;
    - condotti: sopra una passerella nuova vicino all'ingresso;
    - contenimento: su una passerella nuova in alto a sinistra, con un salto di rincorsa dalla passerella bassa;
    - officina: nella camera dietro la barriera;
    - archivio: in alto a sinistra, sopra la passerella.
  - Lo smoke test le raggiunge tutte con salti veri.
- **Menu del titolo**: Riattiva · Continua · Opzioni · Spegni.
  - Funziona con tastiera, mouse e gamepad.
  - Dopo 20 secondi fermi compare "...c'è qualcuno?".
  - Riattiva sopra un salvataggio chiede una seconda pressione.
  - Spegni non c'è nella build web.
  - Opzioni e Crediti: vedi «Opzioni, crediti e gamepad» in fondo.
- **Salvataggio** (`user://save.json`, in `GameState`).
  - Fotografia dello stato a ogni ingresso in una stanza, a ogni riposo nella culla e a ogni passo della storia (`request_dialogue`: boss battuti, innesti, memorie), anche se si chiude il gioco subito dopo.
  - Si scrive a parte (`.tmp`) e poi si mette al posto del vecchio: una scrittura interrotta non rovina l'ultimo buono.
  - Un file danneggiato non viene mai sovrascritto: nel titolo si legge «Continua: salvataggio illeggibile», e la prima partita nuova lo mette da parte come `save.json.damaged`. Test: `tests/save_test.tscn`.
  - Continua riparte dalla culla dell'ultima stanza di riposo.
  - Si salva solo quando `main` è la scena principale. Test e catture non toccano mai il salvataggio vero, né lo schermo intero.
- **Testi di sistema** come nello script: "SOVRACCARICO · Integrità −1", "Overclock insufficiente", "Servono 10 frammenti conduttivi".
- **Font**: aggiunti `«`, `»` e `−`. Le virgolette della nota dell'officina prima uscivano vuote. Gli altri glifi sono identici.
- In `script.md`, memoria 12: "Sette anni" è diventato "Nove anni", per la regola del 7 e per coerenza con i nove anni.

Fondali:
- **Archivio in scala.** Tre modifiche Gemini di fila: schedario circa al 65%, monitor circa al 60%, fogli e cartelline grandi una piastrella ciascuno. Gemini aveva aggiunto del muschio verde, tolto nel secondo passaggio.
  - Le tappe sono in `raw/kintsugi_gemini_bg_archive_small*.png`; la finale (`small3`) è `bg_archive.png`.
  - L'originale è `raw/kintsugi_gemini_bg_archive_wall.png`.
  - La luce `screen` è riagganciata ai monitor nuovi.
  - Prima e dopo: `docs/archivio.png`.
- **Officina in scala.** Pannello forato con attrezzi e braccia protesiche circa al 55%, mensola con barattoli circa al 54%. Tre modifiche Gemini; forgia, lampada e luci non si sono spostate.
  - Le tappe sono in `raw/kintsugi_gemini_bg_workshop_small*.png`; la finale (`small3`) è `bg_workshop.png`.
  - La versione precedente è `raw/kintsugi_gemini_bg_workshop_wall2.png`.
  - Con Elia sul pavimento si vede solo la parte bassa del pannello; intero dal piedistallo dell'altare o in salto.
  - Prima e dopo: `docs/officina_attrezzi.png` (sopra prima, sotto dopo).
- **Palette dei fondali.** Prima la riduzione a 64 colori ingrigiva gli accenti. Ora restano:
  - schermi verde acqua dell'archivio;
  - lampade calde dei condotti;
  - rosso dei mattoni e della ruggine in laboratorio e officina.

  Cambiano anche `title.png` e `intro.png`, che passano dalla stessa funzione.
- **Ombra di profondità dei blocchi** (`room.gd`).
  - Prima contava i blocchi solo verso l'alto. Sotto pilastri, piedistalli e soffitti spessi il pavimento diventava un rettangolo nero con il bordo netto: contenimento, officina.
  - Ora segue la distanza vera dall'aria più vicina, calcolata sugli angoli delle piastrelle e sfumata dentro ognuna.
  - Il calcolo costa 6–19 ms per stanza, solo al caricamento.
- **Errori in `leak.gd`.** Entrando nei Condotti uscivano 100 errori "index out of bounds": il riquadro del bordo del tubo usciva dall'immagine del gomito. Il disegno non cambia. Lo smoke test passa con zero errori.

Provato e scartato: riportare i fondali a una griglia di 320×180 pixel. La periodicità di 8,5 px che si misura nelle sorgenti non è la grana del disegno, e il risultato perde i dettagli fini.

**Boss del Centralino (Quadro Generale).** `Cantore` in `scripts/entities/cantore.gd`, lettera `Q`, stanza `quadro` a sinistra della Sala delle Linee. Dettagli in atto-ii.md. I cavi stanno nel gruppo "cracked" come i muri crepati: `Player._heavy_strike` chiama `rect()` e `open()` su entrambi. La latenza è `Player.lag()`. Dialoghi: `cantore_intro`, `cantore_wake`, `cantore_end` (con la riga di fine vertical slice, tolta da `memory_11`). Cattura: `tests/cantore_capture.tscn`. Arte: due fogli Gemini, `cantore.png` (appeso, cavi spezzati, due pose di canto, onda di latenza, spento) e `cantore_b.png`, generato dando a Gemini il primo come riferimento (tre pose di respiro sui cavi, il preavviso mentre la frase si forma, il colpo subito, a terra). Dodici pose in tutto; i due fogli hanno lo stesso ancoraggio (centro del tamburo 25 px sopra il fondo della cella). I cavi verso il pavimento restano disegnati in codice, e quelli del frame 0 sono prolungati fino al soffitto. Le linee in codice stanno sulla griglia dei texel (`Art.texel_path`, Bresenham) con contorno scuro e luce in alto, non più tratti vettoriali lisci; la scarica (`Cantore.Column`) non è più la colonna dipinta che partiva a mezz'aria (all'autore non convinceva): è un arco che scocca dal bordo del tamburo fino al segno a terra sotto Elia, disegnato sui texel (zigzag rifatto 18 volte al secondo, una biforcazione, anima bianca, alone azzurro, scintille e `zap` all'impatto). Il preavviso è una fila di puntini rossi 2×2 texel sullo stesso percorso, che scorrono verso il segno. Ferisce solo ai piedi, come prima. Le prese a terra sono `cantore_socket.png` (Gemini: accesa, accesa fioca, appena tagliata con scintille, spenta con fumo): il cavo disegnato finisce in cima al moncone dipinto (`SOCKET_STUB`, 25,5 px), dopo il taglio la presa mostra le scintille per 0,6 s e poi il moncone morto; cavi neri come la gomma dei monconi. Niente suoni propri ancora: usa `wall_break`, `roar`, `deny`. Le frasi scritte che volavano sono diventate bocche del coro (`Cantore.Mouth`), per non avere testo da tradurre: `cantore_mouth.png` (Gemini, cinque aperture da chiusa a urlante, di tre quarti girate a destra e specchiate quando volano a sinistra; la versione di fronte è in `raw/cantore_mouth_front.png`), centrate nella cella (`"middle"` in `process_gemini.py`). Senza il png restano le bocche costruite texel per texel (`Mouth.frames()`, si guardano con `tests/cantore_mouths.tscn`). Si aprono al nodo durante il preavviso, poi volano urlando con due echi sbiaditi dietro; hitbox fissa 16×10 px. All'impatto la bocca attraversa Elia e prosegue: deciso dall'autore (non si frantuma). Ogni bocca suona `lament`: tre lamenti senza parole da ElevenLabs (`lament_1..3`, vedi audio-prompts.md), con il tono sintetizzato di riserva in `Sfx.SYNTH`. Le firme d'inchiostro, provate prima, non convincevano l'autore. **Dimensioni** (richiesta dell'autore, troppo piccolo): fogli `cantore` e `cantore_b` portati da 38 a 76 px (2×), con ancoraggi raddoppiati (`ART_FEET` 50, `ART_TOP` −85, `ART_CABLES`), appeso a 90 px invece di 100 perché la cima resti sotto l'HUD, canta a 72 px invece di 64; contatto 48 px (solo il tamburo, non le facce e i cavi che pendono), mira 64 px, a terra `REST_UP` 24.

**FIRMWARE dopo il «No.» e il Reparto Bianco.**
- `GameState.firmware_mode`: `ENFORCED` all'inizio; `SUSPENDED` quando parte il dialogo `reanimation_wing` (il «No.» nell'Ala); `WHITE_WARD` nelle stanze con `"white_ward": true`. Il modo si ricava dalla storia, quindi regge al salvataggio. Il segnale è `firmware_mode_changed`; per ora non lo ascolta nessuno.
- `GameState.gold_suppressed` vale nelle stanze `white_ward`. L'HUD passa allo shader `shaders/hud_clinical.gdshader` (`suppression` da 0 a 1 in 0,6 s): oro e toni caldi diventano bianco clinico, il resto si desatura. Barre, numeri e comandi non cambiano.
- Stanza di prova: `prova_bianco`. Cattura: `tests/white_capture.tscn` (prima, durante, dopo).
- Non ancora fatti: la regola nuova dell'Overdrive dopo il «No.», lo spegnimento dei telegraph dorati sul personaggio, la stanza vera dell'Ala.

Le prime sessioni:
- Blocchi del livello e passerelle rifatti da Gemini; getto d'acqua e spruzzi migliorati; l'acqua ora esce davanti al tubo.
- Nuovi fondali "solo muro" per laboratorio, contenimento, officina e archivio, con le luci riagganciate.
- I gocciolii che prima erano dipinti nel fondale sono diventati perdite vere, in laboratorio e in archivio.
- Fuoco animato nella forgia.
- Pannello attrezzi dell'officina rimpicciolito: prima era sproporzionato rispetto a Elia. La versione precedente è `raw/kintsugi_gemini_bg_workshop_wall.png`.

Immagini di riferimento: `docs/stanze_nuove.png`, `docs/officina.png`, `docs/forgia.png`, `docs/archivio.png`, `docs/officina_attrezzi.png` (sopra prima, sotto dopo).

## Prossimi passi suggeriti

Aggiornati il 25 dicembre 2026. I cinque atti, i boss, i finali e la revisione della storia sono nel gioco.

1. **Giocarlo a mano dall'inizio alla fine.** La logica è provata (vedi «Partita intera»), le mani no. Da guardare soprattutto la difficoltà, il ritmo della scena dei tre colpi (vedi «La risposta»), la durata dello scontro con Moretti e i suoni, che da qui sono stati solo misurati.
2. **Caricare la versione web su itch.io** (lo fa l'autore): `build/project-kintsugi-web.zip`, rifatto il 25 dicembre alle 02:17 dopo il ricontrollo (muri dei fondali, fuoco della forgia, colpi con la resina, nuova corazza dei Rigetti).
3. **Una scelta sui testi, dell'autore:** l'ultimo messaggio di Nora mette una scadenza alla storia. Consiglio: tenerla (dà un motivo all'«Arrivo.» di ECO e prepara «Sei lento.» / «Lo so.» del finale Oro).
4. **Scala dei fondali: fatta** (vedi «Fondali in scala»). Resta una scelta di stile comune: le piastrelle del muro misurano circa 1 m rispetto a Elia. Per cambiarla andrebbero rifatti tutti i muri, non solo gli oggetti.

## Fondali in scala (`tools/restage.py`)

La visuale mostra 320×180 px di mondo; Elia è alto 41 px, cioè 82 texel di fondale. Gemini aveva dipinto telefoni alti come un uomo e poster larghi come una porta: gli oggetti fuori scala sono stati rimpiccioliti in quasi tutte le stanze, lampade e cassette elettriche comprese.

- **Due copie.** `assets/source/plates/` tiene fondali e strisce come dipinti; `assets/art/` quelli in scala, che legge il gioco. **Non si modificano a mano quelli in `assets/art/`:** `restage.py` li riscrive. `process_gemini.py` e gli script in `tools/wings/` leggono e scrivono da soli la copia in `plates` quando esiste.
- **Uso:** `uv run -q tools/restage.py [stanza ...]` (poco più di un minuto per tutte), poi `--import`.
- **Cosa togliere e dove** sta in `tools/restage_spec.py`: per ogni stanza forma dell'oggetto, scala `s`, punto fermo `at`, eventuali copie `to`. `stay` è ciò che passa davanti e resta (cavi davanti alle catene); `beam` rifà il cono di luce di una plafoniera rimpicciolita.
- **Il muro dietro.** Gemini ha dipinto molte stanze sullo stesso muro, texel per texel: ciò che un oggetto nasconde in una, un'altra lo mostra. `WALLS` dice quali stanze si guardano a vicenda; crepe e macchie si prendono da lì allo stesso posto, con la luce della stanza (`rewall`), e lo scarto di tono lungo il bordo si spalma sul buco (`settle`). `GRID` rimette le fughe o la carta da parati propria della stanza, `OWN` segna ciò che ha solo lei. Dove nessuna stanza lo sa: righe continuate (`PLAIN`, i muri d'acciaio e bianchi), intonaco pulito (`PLASTER`), piastrelle intere (`JOINTS`), oppure pezzi dello stesso muro (`DONORS`). `AVOID` dice da dove non copiare, `UNLIT` cosa non contare nella luce.
- **Lampade accese.** La riduzione a 64 colori spegne bulbi e aloni (troppo pochi texel per avere tinte proprie: diventano dischi grigi o piatti). Le stanze con una lampada colorata hanno `"glow"` in `process_gemini.py`: rettangoli larghi attorno agli aloni, che ricevono 20 tinte in più. Le altre zone restano identiche, perché le strisce animate sono ritagliate dagli stessi colori.
- **Muro vuoto.** Lo Studio Valli ha una carta da parati che nessun'altra stanza mostra: la parete dietro gli oggetti viene da una seconda immagine di Gemini, lo stesso fondale svuotato (`assets/source/gemini/bg_studio_valli_muro.png`, `EMPTY` in `restage_spec.py`). È la via da preferire quando i pezzi presi da altre stanze si vedono.
- **Animazioni:** una striscia che sta su un oggetto rimpicciolito va in `anims`; lo script stampa il nuovo `at` da mettere in `scripts/rooms_data.gd`. Gli script delle ali stampano ancora la posizione vecchia.
- **Vincolo:** alcune passerelle poggiano su cose dipinte (mensole degli Scarti e dell'Avamposto, letti della Corsia, Collaudo, Soglia): quelle non si spostano.

## Mosse riviste (cane, gorilla battuto, gatti, resina)

Pellicola di ogni mossa, un ritaglio ogni pochi passi: `MOVE=dog|cat|resin|gorilla|plate $G --audio-driver Dummy --path . res://tests/mosse_capture.tscn` (con finestra, `user://mosse`).

- **Salto di Chiodo** (`dog_jump`, sei pose). In aria tiene lo slancio (`AIR_ACCEL`) e non si gira; la posa segue la velocità verticale, dallo stacco all'atterraggio, con polvere ai due capi.
- **Gorilla battuto** (`gorilla_c`, sei pose). Barcolla, cade sulle ginocchia, poi sulle nocche, si siede (`FALL`); lì parte `gorilla_end` e si rialza la saracinesca. Poi guarda Elia, si alza (`RISE`) ed esce a sinistra.
- **Gatti** (`ward_cat_c`, sei pose). Un colpo li solleva e interrompe soffio o balzo (`REEL`, 0,32 s); l'ultimo lancia `WardCat.Body`, che gira in volo, rimbalza una volta e resta a terra con gli occhi che si spengono. Il nemico vero sparisce subito, come prima.
- **Pistola a resina** (`resin_gun`, `resin_fx`). Elia la tiene in pugno per 0,3 s (`RESIN_POSE`) con il rinculo, ma non se tira un pugno subito dopo; colata dalla bocca, goccia che si allunga, schizzo che si apre e cola. Sui nemici la resina cola dal busto e si raccoglie ai piedi, negli ultimi 0,5 s trema; un colpo a un nemico bloccato fa danno ma non lo sposta. Il gradino sul muro si apre, poi gocciola e trema prima di cadere. Costo, portata e durata non sono cambiati.

## Partita intera (`tests/partita_test.tscn`)

Gioca dal titolo ai crediti in una sola sessione, a velocità 4, senza regalare niente a Elia. Dura circa 4 minuti.

- **Breve:** solo quello che serve per salire. Finale Crepa; poi Continua, una riparazione, e le crepe non reggono più (Bianco, con `missing_pieces` ed `ending_faded`).
- **Completa:** ogni memoria, innesto, culla e terminale, il Lavandaio, gli Scarti ed Eco-0. Finale Oro; poi Continua e il Ripristino.
- **Cosa controlla:** gli innesti che i test degli atti danno per presi ci sono davvero (`IN_HAND`); nessun cancello aperto troppo presto o chiuso troppo a lungo; sei volte Torna al titolo e Continua, con la partita identica e la strada del ritorno aperta; nessuna battuta che suona due volte; nessuna battuta di `DIALOGUES` che non si sente mai.
- **Cosa non controlla:** i salti (test degli atti) e gli scontri (un test per boss). Elia viene messo accanto a ogni cosa che usa, e nemici e boss cadono subito. **Difficoltà e ritmo vanno provati con le mani.**
- **Da guardare e ascoltare:** `$G --path . res://tests/ascolto.tscn` (con finestra e audio, circa 23 minuti) gioca la partita Completa a velocità normale: battute lette, nemici e boss combattuti davvero con tutte le mosse, Elia non può morire. A destra il nome di ogni suono che parte; **B** segna gli ultimi in `user://suoni_segnati.txt`, **N** va avanti. Alla fine suona uno a uno i suoni non capitati. Con `-- --veloce` serve solo a provare lo script.
- **Se aggiungi** una stanza sulla via principale, mettila in `WAY`; un innesto obbligatorio, in `REQUIRED`; un boss, in `BOSSES`. Una battuta nuova che nessuno fa partire lo fa fallire.

## Piedi sul pavimento (regola per ogni nuovo personaggio od oggetto a terra)

- **Perché.** Le piastrelle dipinte hanno un bordo scuro in cima: un piede appoggiato esattamente sul bordo sembra sospeso.
- **Regola.** Chi sta a terra disegna i piedi `Art.FLOOR_SINK` (3 px) sotto il corpo: Elia (`_draw_hero`; prima affondava di 1 px e sembrava 2 px più in alto dei nemici), Rigetti, gatti, cani, lavatrici, gorilla, Lavandaio Capo, culle, terminali, altari, valvole. Il relitto del Custode scende di `WRECK_SINK` (8 px), perché le chele dipinte stanno sotto lo scafo.
- **Controlli.** `tests/floor_sink_test.tscn` (senza finestra) fallisce se `room.gd` mette a terra (`_feet`) una classe che non usa `FLOOR_SINK` e non è in `EXEMPT` con il motivo (ora: Cantore appeso, Custode in volo). `tests/floor_capture.tscn` scrive `floor/all.png`: i piedi di tutto ciò che sta a terra, stanza per stanza, con un segno magenta al filo del pavimento. Va guardato dopo ogni nuovo nemico od oggetto.

## Reazioni ai colpi di Elia

- **Foglio** `hero_hurt.png` (Gemini, 8 pose, stessa scala di `hero`: il sussulto alto quanto la guardia, 41 px): sussulto, sbalzato in aria, ricaduta all'indietro, atterrato su un ginocchio, si rialza, fulminato, crolla in ginocchio, a terra.
- **Nel gioco** (`Player._hurt_pose`). Un colpo si gira verso chi colpisce e fa sussulto → in aria (salita/discesa) → ginocchio → si rialza, al massimo `HURT_SHOW` (0,75 s); si interrompe se Elia si muove dopo essere atterrato, scatta, si aggancia al filo o resta in aria (acqua). Scossa elettrica (fasci, corto in acqua, sovraccarico): posa fulminato. Morte sul pavimento: crolla in ginocchio e resta a terra fino alla ripartenza (prima spariva); in aria sparisce come prima. Alla ripartenza, 0,4 s della posa che si rialza.
- **Mano tagliata nel foglio base.** Nell'originale di `hero.png` la mano sinistra della posa 4 poggia sul ginocchio della posa 3, e la divisione la dava alla 3. Ora `process_gemini.py` ha l'opzione `give` (riquadri della sorgente i cui pixel di pelle vanno a una posa), usata per `hero`; i pezzi staccati vanno al corpo coi pixel più vicini, non al riquadro più vicino.
- **Cattura.** `tests/hurt_capture.tscn` (`hurt/`).

## Custode Primario (boss dell'Atto I, Archivio Clinico)

- **Dove.** Carattere `U` nel layout dell'Archivio, a destra della pozza. Si arriva all'Archivio solo con lo scatto (la barriera nella Vasca di Risveglio), quindi lo scontro è l'esame della Saldatura d'oro prima dell'Atto II.
- **Come combatte** (`scripts/entities/custode.gd`). Vola senza fisica (sposta la posizione da sé), resta di lato a Elia sopra l'altezza del salto e alterna due attacchi (Elia su una passerella: sempre la morsa). Il corpo ferisce solo in picchiata e in caduta, mai da stordito; colpito mentre è in volo attacca subito:
  - **picchiata:** la lente si carica (0,75 s), poi scende all'altezza del petto e attraversa la stanza; troppo bassa da saltare, si passa con lo scatto (intangibile);
  - **morsa:** braccia alzate sopra Elia (0,7 s), poi cade con le pinze e le scintille corrono a terra per 46 px; dopo resta stordito a terra 1,6 s, ed è lì che si colpisce. Negli ultimi 0,2 s del preavviso (`LOCK`) non segue più Elia, e non cade mai sugli spuntoni (`_footing`).
  - A metà vita (12 punti) tutto è più rapido e la picchiata torna indietro una volta (`_again`). Sconfitto cade, resta come relitto, `custode_end`; le porte si riaprono e non torna più.
- **Battute.** `custode_intro` (SISTEMA, FIRMWARE spiega picchiata e scatto, ECO) e `custode_end`, in `rooms_data.gd`.
- **Grafica.** I due fogli Gemini (`custode`, `custode_b`, 12 pose, alti 60 px in volo), base del disegno a `ART_FEET` 33 px sotto il centro.
- **Test.** `smoke_test`, `serbatoi_test` e `serbatoi_room` segnano `custode_end` come già visto: lo scontro ha il suo test.

## Androide Modello 1 (boss dell'Atto II, Camera di Calata)

- **Dove.** Stanza nuova `calata` (layout `CALATA`, fondale Gemini `bg_calata`), tra la porta 2 della Sala Pompe e la porta 1 della Galleria: ci si passa per forza, appena preso il Filo d'oro. Carattere `O`. Pavimento piatto, due anelli, un pozzo aperto in alto da cui l'hanno calato. Sulla minimappa Galleria, Bonifica e Cisterna si sono spostate di uno schermo a sinistra. La culla più vicina è quella della Sala Pompe.
- **Come combatte** (`scripts/entities/modello_uno.gd`, base `Boss`, 12 punti). In guardia i colpi rimbalzano; ferisce solo la lama, mai il contatto. Fissa il bersaglio e non corregge, quindi si apre da solo:
  - **affondo:** la lama si apre (0,5 s), poi 115 px dritti; sbilanciato per 1 s;
  - **balzo:** si accuccia (0,55 s), salta dove stava Elia, la lama resta piantata 1,3 s: la finestra più lunga;
  - **fendente** da vicino: braccio indietro (0,42 s), un passo avanti e il colpo, scoperto 0,7 s;
  - **Filo d'oro:** in guardia lo strattona e lo apre per 1,1 s, ma non due volte in 6 s.
  - A metà vita prepara tutto più in fretta e raddoppia l'affondo. Sconfitto si inginocchia e crolla, `first_android_end`, 20 frammenti; non torna.
- **Grafica.** Quattro fogli Gemini: `android` (c'era già), `android_b`, `android_c` e la corsa `android_run` (quattro passi), 41 px come Elia. I passi di `android` e `android_c` non si usano: quasi uguali fra loro.
- **Test:** `tests/bosses_test.tscn` e `tests/bosses_capture.tscn`; `BOSSES_ONLY=_modello_uno` prova o cattura solo lui. `serbatoi_test` ci passa in mezzo.
- **Da far provare all'autore:** 12 punti vita, i tempi di preavviso, i 6 s del Filo.
- **Suoni propri** (23 dicembre, connettore ElevenLabs): `uno_on`, `uno_blade` (lama che scatta: affondo, secondo affondo e colpo da vicino), `uno_lunge`, `uno_coil`, `uno_stick`, `uno_slash`, `uno_down`. Misurati, non ascoltati.
- **L'ufficio di Moretti** dopo la sconfitta: una riga di dialogo può avere un terzo elemento (e un quarto, `"steady"`: immagine ferma, senza sfarfallio), l'immagine a tutto schermo che resta fino alla fine del dialogo (`Hud.card`). Il monitor di Elia si spegne a scatti (`CARD_FLICKER`) passando da `owner_office` a `owner_office_off`: il secondo è lo stesso dipinto con solo lo schermo preso dal ritocco di Gemini (`raw/owner_office_off.png`). Dal 24 dicembre sono quadri `"card"` ed `"empty_card"` come `past_*`, 640×360, ma con 96 colori e `"hue"` 2.3: con i 64 di serie le crepe d'oro diventavano color salmone. La scena `owner_watch`, che userebbe la stessa immagine, non è nel gioco.

## Lavandaio Capo (boss opzionale dell'Atto II, Vasca di Bonifica)

- **Dove.** Stanza laterale `bonifica` (layout `BONIFICA`, fondale Gemini `bg_bonifica`), dalla porta 3 della Galleria dei Serbatoi: in alto a destra, su una mensola che si raggiunge dall'ultimo anello col filo. Carattere `N`.
- **Come combatte** (`scripts/entities/lavandaio_capo.gd`). Resta nella sua metà della stanza; gomma e acciaio, i colpi rimbalzano. Alterna:
  - **getto:** cannoni alzati, mira all'altezza di Elia (0,9 s), poi un getto d'acido dritto per 1,3 s che si ferma sul primo pilastro; dopo si inginocchia surriscaldato e sfiata vapore per 2,2 s, unica finestra per colpirlo. Tutto dipinto con Gemini (foglio `fx_acid_jet`): mentre mira, acido che cola dalle bocche (`acid_jet_dribble`); poi un flusso parte da ognuna delle due bocche dipinte (`MOUTHS`), i due si uniscono (`JOIN`) e il getto va in linea retta fino a dove stava Elia: due segmenti che si alternano e scorrono (`acid_jet_a`/`_b`), uno sì e uno no specchiato perché le giunture non si vedano, e lo schizzo (`acid_jet_splash`) piatto sul muro o sul pavimento che colpisce, mai inclinato col getto; una scossa alla partenza;
  - **pestone:** stivale alzato (0,7 s), poi onde d'acido a terra nei due versi: si saltano, o si rompono sui pilastri.
  - A metà vita (14 punti) tutto è più rapido. Sconfitto crolla, `lavandaio_end`, 24 frammenti; non torna.
- **Lascia il Guanto d'acido:** vedi «Innesti degli Atti II e IV».

## Secondi fogli dei boss e nuovi effetti del gorilla

- **Secondi fogli.** Per avere più pose, a Gemini si dà il primo foglio approvato come riferimento e si chiedono altre sei pose dello stesso personaggio (prompt comune in art-prompts.md, «Secondi fogli dei boss»). Fatti: `cantore_b`, `custode_b`, `lavandaio_capo_b`, `gorilla_b` (in `assets/source/gemini/`). Poi `archivista_b`, `ultimo_modello_b`, `valli_boss_b`, `eco_zero_b`, uno alla volta: sette caricamenti in parallelo avevano fatto scattare il controllo anti-bot di Google. Poi i secondi fogli dei nemici con due sole pose in movimento (`ward_cat_b`, `hound_b`, `warden_b`) e un terzo foglio dell'Archivista (`archivista_c`: altri due passi, chino verso la lente durante il cono, che tira il timbro incastrato, il bisturi più lungo nella spazzata, in piedi che si guarda intorno). Nel gioco `Art.draw_pose` legge i frame 6-11 dal secondo foglio e, se manca, ricade sul primo: gatto (trotto a quattro passi, coda, sguardo, atterraggio, caduta), cane (fiuta, ascolta, galoppo a quattro passi, frenata dopo l'affondo, ringhio mentre aspetta), drone (si inclina nel volo, scansiona, rinculo del colpo, schiantato a terra, si rialza).
- **Gorilla, dodici pose.** `gorilla_b` (respiro, passo, ruggito, salto, cuciture che parano, a terra) ha la stessa scala del primo foglio (`ref_frame` 0, 66 px). In `Gorilla._draw`: respiro A0/B0, passo A1 A0 B1 A0, ruggito alternato al petto, B3 in volo, B4 per 0,3 s quando le cuciture parano un colpo (`_seam_t`). Battuto usa `gorilla_c` (vedi «Mosse riviste»).
- **Raggi.** Un raggio non si dipinge piccolo per poi ingrandirlo o ruotarlo: i texel non combaciano più col resto. `scripts/beam_fx.gd` disegna un rettangolo con uno shader che lavora sulla griglia (`light_cone`, `light_bar`, `light_shaft`; rumore, retino e gradini in comune in `shaders/beam.gdshaderinc`): sommato alla stanza, senza luci. Lo usano il cono e la sbarra dell'Archivista e i fasci della Soglia. Le scariche dritte sono `ShockFx` (il fulmine dipinto, girato solo di 90 gradi): barriere, vasche. Quelle oblique sono disegnate sulla griglia: `Cantore.Column`.
- **Gorilla, comportamento.** `Gorilla._attack` sceglie da dove sta Elia: vicino `RAISE` (pugni), lontano a turno `CROUCH` (balzo) e `ROUSE` (carica), su una passerella sempre il balzo. Ogni attacco finisce in `RECOVER`, la finestra della resina; nella seconda fase si ripete una volta prima (`_again`). Il corpo ferisce solo nel balzo e nella carica. Finita la resina attacca subito.
- **Effetti dipinti (Gemini).** `fx_gorilla.png` (impatto in tre fotogrammi, cresta dell'onda in due, lampo d'oro delle cuciture) e `fx_cantore.png` divisa in `fx_cantore_column` (due colonne di corrente, 100 px), `fx_cantore_wave` (due increspature) e `fx_cantore_cut` (cavo reciso). Il preavviso a puntini dipinto si spezzava nello split: nella copia di lavoro è oscurato e resta quello in codice. Si suonano con `SheetFx.play` (nuovo, `scripts/sheet_fx.gd`, una volta e si libera), la colonna si taglia all'altezza giusta con `Art.draw_frame_bottom`; corrente e increspature in additivo, polvere normale. Senza i png restano gli effetti in codice qui sotto.
- **Effetti del gorilla in codice (ripiego).** L'onda d'urto non è più un triangolo

## Ala di Rianimazione (fine dell'Atto III)

- **Tre stanze** dopo il Quadro Generale (porta 2, chiusa finché il Cantore non è battuto), grafica e suono provvisori come il Centralino:
  - **Varco di Sicurezza** (`varco`): culla, terminale `incident_report` (Soggetto 13, C4), un Rigetto e un Custode, frammento in cima a tre passerelle;
  - **Corsia dei Letti** (`corsia`): i letti sono passerelle basse, due cani da traccia e un gatto dal firmware rotto, memoria 12 sopra i letti;
  - **Ala di Rianimazione** (`rianimazione`): un gatto dal firmware rotto (prima era senza nemici). Entrando parte `reanimation_wing` (il «No.», FIRMWARE passa a `SUSPENDED`); sull'altare il **Coro neurale** (`chorus`, dialogo `overdrive_upgrade`); memoria 13 in cima.
- **Coro neurale:** l'Overdrive consuma la metà (10 al secondo invece di 20). Nient'altro, per ora.
- Il gioco finisce nella Sala Operatoria (vedi «Scelta finale e finali»).
- **Fondali Gemini** (`bg_varco`, `bg_corsia`, `bg_rianimazione`): finestra della guardiola, monitor di sorveglianza e strisce di pericolo; cinque testate dei letti con tende strappate; il monitor con la linea piatta e la firma cancellata, tra due defibrillatori (dal pavimento resta sopra l'inquadratura: si vede salendo verso la memoria 13). Prompt in art-prompts.md.
- **Non fatto:** lo spegnimento dei telegraph dorati dopo il «No.».
- **Test:** `tests/ala_test.tscn`.

## Atti IV e V: le stanze (layout)

Dall'Ala di Rianimazione (porta 2, aperta quando si prende il Coro neurale) otto stanze in fila verso sinistra, con gli schemi di passerelle già provati nell'Ala. Testi da `script.md`.

| Stanza | id | Cosa c'è |
|---|---|---|
| Settori di Servizio | `settori` | `moretti_live` (Moretti in diretta), un Rigetto corazzato, un Rigetto, due Custodi, frammento |
| Avamposto di Brando (a schermo «Avamposto») | `avamposto` | culla, terminale `brando_note`, frammento, un Rigetto |
| Sala dei Moduli | `sala_moduli` | arena dell'Archivista del Consenso (`S`), due Rigetti e un Custode, frammento |
| Ascensore di Servizio | `ascensore` | `brando_meet` (Brando, Moretti, «...Irene.»), memoria 14; fuori dalla cabina gli androidi dell'Aurea: due cani e un Rigetto corazzato |
| Sala di Collaudo | `collaudo` | arena dell'ultimo modello dell'Aurea (`M`), due cani e un Rigetto corazzato, frammento |
| Atrio del Reparto Bianco | `atrio_bianco` | `white_ward`: l'oro sparisce dall'HUD, FIRMWARE rifiuta il comando; culla, memoria 15; un cane e un Custode |
| La Soglia | `soglia` | Reparto Bianco; il filtro sensoriale (vedi «La Soglia»), nessun nemico, frammento |
| Sala Operatoria Centrale | `sala_operatoria` | Reparto Bianco; Valli (`I`); in ginocchio dice chi ha firmato (`valli_truth`) e apre la porta 2; memoria 16 |
| Montacarichi della Direzione | `montacarichi` | area «Direzione», fuori dal Reparto Bianco: l'oro torna sull'HUD; `brando_radio`, ultima culla |
| Ufficio di Moretti | `direzione` | Moretti (`W`), poi l'interfono (`T`): scelta finale e finali |

- **Fondali Gemini** per tutte e otto (`bg_settori` … `bg_sala_operatoria`, prompt in art-prompts.md), con luci e nebbia.
- `MORETTI`, `BRANDO` e `SICUREZZA` hanno nome e colore propri in `Hud.SPEAKERS`.
- Non fatti: l'Ascensore come pozzo verticale. I boss sono nella sezione qui sotto.
- Test: `tests/atti_test.tscn`.

## Boss degli Atti IV e V (Archivista, ultimo modello, Valli, Moretti)

- **Base comune** `Boss` (`scripts/entities/boss.gd`): sta a terra con la gravità; quando Elia arriva a 200 px partono le battute (`intro_beat`) e scendono le serrande; a metà vita `_angry` (tutto più rapido, `_on_angry`); sconfitto cade, `end_beat`, porte riaperte, e la stanza non lo rimette più (`room.gd` controlla la battuta di fine). `HP` e `TITLE` sono variabili con i nomi delle costanti degli altri boss, perché la barra dell'HUD li legge così. Ogni boss scrive `_fight`, `_takes_blow` e `_draw`.
- **Grafica.** I sei fogli Gemini già generati, ora elaborati (`archivista`, `archivista_b` a 62 px; `ultimo_modello`, `ultimo_modello_b` a 41 px come Elia; `valli_boss`, `valli_boss_b` a 46 px). Le luci dei boss stanno sulla testa (lente, visore): al centro del corpo arrossavano il bacino.
- **Archivista del Consenso** (`S`, `sala_moduli`, 24 punti). Tre attacchi a turno:
  - **cono:** la lente si scalda e segue Elia (0,85 s), poi il cono si blocca e resta acceso 0,8 s. Tutto dipinto con Gemini (foglio `fx_archivista`), con raggi additivi davanti alle passerelle (prima ci sparivano dietro), tagliati su pavimento, muri e soffitto (`_hall`): mentre la lente si scalda, un raggio rosso di un texel dalla lente a dove guarda, più forte man mano e lampeggiante negli ultimi 0,35 s (`light_bar.gdshader` con `scan` e `red`; il dipinto `arch_laser` era a puntini e ruotato fuori griglia, non si usa più); il cono acceso è uno shader sulla griglia dei texel (`shaders/light_cone.gdshader`, vedi **Raggi** sotto; la pittura `arch_cone_a`/`_b` ingrandita e ruotata aveva pixel grandi il doppio degli altri), con il punto caldo (`arch_spot_a`/`_b`) dove il suo centro tocca pavimento o muro. Preso dentro, Elia perde un punto e l'**Overdrive viene timbrato** (`GameState.overdrive_stamped`): non parte più finché non spezza i due **nodi di trasmissione** (`Archivista.Relay`, disegnati in codice sui texel) ai capi dell'arena, che si accendono col timbro. Mentre si scalda tiene la posa B2, durante il cono la C2: la luce nasce dalla lente dipinta di ciascuna (`LENS_WARM`, `LENS`). La posa col cono dipinto (A2) ne avrebbe due sovrapposti;
  - **timbro:** braccio alzato mentre scivola verso Elia (0,7 s), poi giù davanti a sé; resta chinato 1,1 s: il momento per colpirlo;
  - **sbarre:** un filo di luce fino al muro con un punto che corre avanti (0,6 s), poi la sbarra dal bisturi al muro (`shaders/light_bar.gdshader`), alimentata da una scarica dalla punta della lama: fendente (A4, `TIP_LOW`) per quella bassa, braccio teso (C4, `TIP_HIGH`) per quella alta. Bassa (6 px) si salta, alta (46 px) passa sopra Elia a terra. Arrabbiato, una bassa e una alta di seguito.
  - **distanza:** cono e sbarre partono davanti a lui: se Elia gli è addosso (44 px) prima si allontana (`RETREAT`), o col muro alle spalle usa il timbro. Si allontana anche dopo cinque colpi di fila (`Boss.poise`). Se Elia sta su una passerella usa sempre il cono, anche verso l'alto.
  - Battute nuove `archivista_intro`, `archivista_end` (anche in script.md). Moretti in `brando_meet` dice già che l'Archivista è offline.
- **Ultimo modello dell'Aurea** (`M`, `collaudo`, 18 punti). Copia Elia senza ritardo: salta quando salta lui; un colpo di fronte trova la guardia e il contropugno arriva subito. Si gira in ritardo (0,45 s): passandogli attraverso con lo scatto gli si arriva alle spalle, e da dietro i colpi entrano; entrano anche durante i suoi preavvisi e dopo pugno e scatto, ma dopo tre di fila (`Boss.poise`) si gira verso Elia e torna in guardia: prima, in Overdrive, una sola apertura valeva quasi tutto lo scontro. Mosse sue: pugno (pugno indietro, poi affondo), scatto attraverso la sala, due proiettili (`Bolt`) dalle torrette. Se Elia sta su una passerella, i proiettili o un salto col pugno (`LEAP`), da cui ricade aperto. A metà vita il **botto di Brando** spegne le torrette per sempre (scossa, avviso «Il botto di Brando: torrette fuori uso»). Battute `last_model_intro` (più una riga di FIRMWARE su come colpirlo) e `last_model_end` da script.md.
- **Valli, Soggetto Zero** (`I`, `sala_operatoria`, 26 punti). Nel Reparto Bianco niente oro sull'HUD, quindi ogni preavviso ha un suono suo (`valli_unfold`, `valli_aim`, `valli_coil`). Sceglie la mossa da dove sta Elia (`_choose`): vicino (74 px) la spazzata, con un passo avanti e l'arco delle lame disegnato dove feriscono (alle spalle manca: durante il preavviso non si gira), e ogni terza mossa un affondo; lontano, a turno, resina e affondo (gli ultimi 0,15 s della carica non si gira più, poi resta ferma 0,9 s); su una passerella sempre la resina, che arriva a qualunque altezza. Resina nera: tre gocce ad arco (`Valli.ResinGlob`), cinque nella seconda fase, dove lasciano pozze che feriscono per 2,5 s (`EcoZero.Drop` in nero). Tre colpi di fila fuori dalla sua apertura (`Boss.poise`) e chiude le braccia: gli altri rimbalzano (`_takes_blow`) finché non scivola indietro (`SLIP`, dove non si ferisce), poi risponde subito; anche quando barcolla a metà vita prende al massimo quei colpi, altrimenti in Overdrive cedeva lì tutta la seconda metà; con il muro alle spalle passa attraverso Elia con l'affondo. A metà vita la lacca si spacca (`boss_phase2`): barcolla, poi tutto è più rapido e all'affondo segue una spazzata, o la resina se Elia si è allontanato, e solo dopo resta aperta. Battute `boss_intro`, `boss_phase2`, `boss_defeat` da script.md; finito il dialogo della sconfitta resta in ginocchio per `valli_truth`.
- **Ettore Moretti, boss finale** (`W`, `direzione`, `scripts/entities/moretti.gd`). Tre corpi (`Moretti.Form`, numeri in `BODIES`), una barra ciascuno: `_die` dei primi due non lo batte, lo manda in `MORPH` (1,5 s, intoccabile) e `_wear` gli mette il corpo dopo.
  - **Uomo** (10 punti): lama tirata indietro, poi affondo dritto, aperto dopo; ogni terza mossa, o se Elia è su una passerella, indica e gli schermi scaricano tre volte dove sta Elia (`Cantore.Column`).
  - **Modello** (12): scatto attraverso la sala (due quando è arrabbiato), oppure salto con onda sul pavimento (`Gorilla.Shockwave`) e lame piantate 1,2 s, aperto.
  - **Tutte le versioni** (14): i colpi rimbalzano. Pugni, pugni, braccio lungo raso terra (si salta), poi la pausa di 2,2 s: il petto si apre sulla saldatura d'oro e lì si colpisce. A metà vita la carica di Brando apre una pausa di 3,2 s.
  - Battuto resta a terra anche quando la stanza si ricarica (`fallen`); l'interfono (`Moretti.Interphone`) si accende con `moretti_end`.
  - Suoni e musica: tutti già esistenti, tranne le nocche (`knock`, `knock_far`). La Direzione usa ambiente e musica dei Settori.
- **Brando in scena** (`b`, `scripts/entities/brando.gd`): nell'Ascensore finché `brando_meet` non è finita, poi se ne va; nell'ufficio lo mette Moretti quando cade il secondo corpo. È il primo figlio della stanza, così sta sopra il pavimento e dietro a tutti gli altri (prima il pavimento gli copriva piedi e carica). Non è un nemico e non prende colpi.
- **Valori da far provare all'autore:** punti vita, tempi di preavviso, portata di cono e spazzata, `Boss.poise`, i tre corpi di Moretti (`BODIES`, `PAUSE`, durata totale dello scontro), quanto è severo il contropugno dell'ultimo modello.
- **Test:** `tests/bosses_test.tscn` (senza finestra, anche Eco-0) e `tests/bosses_capture.tscn` (con finestra, `user://bosses`). `atti_test` controlla che i tre boss siano nelle loro stanze.

### La risposta (i tre colpi, fra il secondo e il terzo corpo di Moretti)

`Answer` in `scripts/entities/answer.gd`, creata da `Moretti._die()` e figlia della stanza. Storyboard in `docs/revisione-storia.md`, parte C.

- **Passi** (`Answer.Step`): le righe di `moretti_form3`, 1,5 s di vuoto, i colpi del giocatore, la pausa della Soglia (`PurityFilter.PAUSE`), i tre colpi di Brando (`PurityFilter.BEAT`), `moretti_answer`. Intanto Moretti resta in `MORPH`.
- **Non si può sbagliare né restare fermi:** contano tre pressioni qualsiasi di attacco, salto o interagisci. Non contano i tasti già premuti e quello che chiude il menù di pausa. Dopo 4 s parla ECO, dopo 8 s compare il tasto.
- **Conta come fatta solo alla fine** (`moretti_answer` in `memories_read`): chi esce a metà la rigioca, chi l'ha finita non la rivede.
- **Cosa succede a ogni riga** lo decide `Answer._on_line`, dal segnale `GameState.line_shown(id, riga)`. Se cambi l'ordine di `moretti_form3`, aggiorna `DIM`, `LIT`, `CONFESSION`, `AWAY`.
- **Silenzio:** `GameState.hushed` nasconde gli indicatori, `Sfx.hush()` spegne solo la musica; `Sfx.set_area` la riporta.
- **Inquadratura:** la scena ha una sua `Camera2D`, che segue Elia e si sposta su Brando quanto basta; si muove anche a dialogo aperto.
- **Overdrive** spento all'inizio: finirebbe mentre Elia è in ginocchio, e gli toglierebbe integrità.
- **Da far provare all'autore:** `VOID` (1,5 s), `NUDGE` (4 s), `PROMPT` (8 s), `AFTER` (0,6 s) e i due suoni `knock` e `knock_far`, misurati e non ascoltati.
- **Test:** `BOSSES_ONLY=_answer` in `bosses_test` prova solo questa scena.

## Innesti degli Atti II e IV

| Innesto | id | Dove | Cosa fa |
|---|---|---|---|
| Guanto d'acido | `glove` | lo lascia il Lavandaio Capo (`lavandaio_end`) | assorbe una bruciatura, poi si ricarica in 6 s (`GLOVE_RECHARGE`) |
| Sintonizzatore di soglia | `tuner` | altare nei Settori di Servizio | [O] (levetta destra premuta): parata di 0,35 s che rimanda i coni di luce |
| Innesco di trincea | `trench` | altare nell'Avamposto di Brando | attacco durante lo scatto o entro 0,3 s: danno 2 e portata dell'osteotomo |
| Saldatura completa | `full_weld` | la lascia l'ultimo modello (`last_model_end`) | Integrità massima da 5 a 6, e la riempie |

- **Innesti dei boss** (`GameState.BEAT_GRAFTS`): li dà la battuta di fine. Un salvataggio vecchio con il boss già battuto li riceve al caricamento.
- **Scelte fatte dove i documenti lasciavano aperto:**
  - La Saldatura completa si ferma a 6: con un massimo più alto l'Integrità passerebbe per il numero vietato. L'Integrità massima non si salva, si ricava dall'innesto.
  - Il Guanto vale per tutto ciò che corrode (`Player.corrode`): acido dei Lavandai e del Capo, ma anche la resina nera di Valli e le gocce di Eco-0, altrimenti dopo la Galleria non servirebbe più.
  - I due altari stanno prima dell'Archivista, così la parata serve subito. Nessuna porta li richiede: tutto resta battibile senza.
- **Parata.** Chi proietta un cono chiede `player.parries(da_dove)` quando prende Elia: se è vero non ferisce, e decide lui l'effetto. L'Archivista perde 2 punti, non timbra e resta accecato 1,8 s (`DAZZLED`). Elia deve guardare verso la luce. Altri attacchi non si parano.
- **HUD** (`scripts/ui/hud.gd`), in alto a sinistra su tre righe:
  - Integrità: una scheggia per punto, divise da crepe; la Saldatura completa ne aggiunge una. Accanto i frammenti, e `[R] Ripara` fisso quando si può riparare.
  - Overclock: lo ricaricano solo i colpi a segno (+6): `hit()` dice se il colpo è entrato, e uno che rimbalza (piastra, cuciture del Gorilla, guardie dei boss) non dà niente, altrimenti l'Overdrive non finiva mai.
  - **Le crepe caricano i colpi** (`GameState.charge_from_blow`): +6 da intero (`BLOW_CHARGE`), +2 in più per ogni scheggia persa (`CRACK_CHARGE`), quindi +14 sull'ultima di cinque. Non in Overdrive, che altrimenti si terrebbe acceso da solo. Ripararsi diventa una scelta: sicuro e lento, o rotto e veloce. Sull'HUD al posto della scheggia persa c'è una vena d'oro percorsa da corrente (`Hud.VEIN`), e quello che un colpo ha dato resta chiaro finché la barra lo raggiunge; dal petto di Elia escono scintille. FIRMWARE lo spiega una volta (`open_cracks`), al primo colpo a segno da ferito, mai durante lo scontro con un boss né sull'ultimo colpo. Test: `tests/cracks_test.tscn`.
  - La sua barra: un pixel per punto, con la tacca a 25 dove l'Overdrive può partire; sotto la tacca la barra è spenta.
  - Innesti: l'Overdrive c'è sempre, gli altri (`Hud.GRAFTS`) compaiono solo quando si possiedono. Uno slot è scuro finché l'innesto non si può usare (resina senza overclock, Guanto che si ricarica, Overdrive timbrato). Icone Gemini `ui_glove`, `ui_tuner`, `ui_trench`.
  - Tutti i testi dell'HUD hanno un contorno scuro (`_ptext`), per leggersi anche nel Reparto Bianco e sul fuoco.
  - Il riquadro dei dialoghi sta sotto i piedi di Elia e tiene due righe: una battuta più lunga lo allarga verso l'alto e copre Elia.
- **Tasti a schermo** (`scripts/ui/keys.gd`): seguono l'ultimo dispositivo toccato e si leggono dall'InputMap. Nei testi di `rooms_data.gd` non si scrive mai una lettera: si usa `{jump}`, `{attack}` o `{move_left/move_right}`, che `Keys.fill` riempie quando il testo appare. Per un suggerimento «tasto + parola» si usa `Keys.tag(azione)`: `[E]` da tastiera, il simbolo da gamepad.
  - **Comandi a schermo** (`scripts/ui/touch_pad.gd`): levetta a sinistra e pulsanti a destra, per telefoni e tablet. Premono le stesse azioni dei tasti, quindi il gioco non ne sa nulla. Ci sono solo se l'ultimo dispositivo usato è lo schermo (`Keys.touch`); un tasto o un gamepad li fa sparire. I pulsanti degli innesti compaiono con l'innesto, Usa e Ripara quando servono. Dialoghi, intro e finali vanno avanti con un tocco (azione `ui_tap`, da `Keys.hear`); nei menu il tocco è un clic. I nomi sui pulsanti sono in `Keys.TOUCH`, e i testi del gioco li usano da soli. In verticale la pagina web chiede di girare il telefono (`shell.template.html`). Prova: `tests/touch_test.tscn` (`-- --capture` salva le schermate in `user://touch`).
  - **Testi sul telefono:** ciò che va letto usa `Fonts.reading()`, che raddoppia il corpo quando si gioca col tocco (`Hud._fit_texts` ridimensiona riquadro, consigli e messaggi). Un testo nuovo deve starci: `touch_test` prova tutte le battute. Restano al corpo piccolo la pagina Comandi, le etichette dei pulsanti con icona e i nomi delle ali sulla mappa.
  - **Audio su iPhone:** la pagina (`tools/web/shell.template.html`) chiede la sessione audio `playback`, altrimenti l'interruttore del silenzioso zittisce il gioco.
  - **Niente schermate nere all'inizio**: dietro al caricamento e a «Gira il telefono» c'è il dipinto del titolo (`#room` in `tools/web/shell.template.html`; immagini messe da `shell_images.gd`), con carrellata, battito dell'oro e lampada d'allarme. Si muovono solo `transform` e `opacity`, così continuano mentre il motore si avvia. Quando è tutto scaricato l'inquadratura si sistema (`settle`, `--fit`) dove il titolo la disegna; il titolo parte da `HALF_LIT`, uguale al velo della pagina. Nell'intro Elia si intravede già dietro la linea piatta.
  - **Simboli del gamepad:** sono glifi del font `pixel` (da U+E000, 16 per marca), disegnati in `tools/make_font.py` (`uv run tools/make_font.py`, poi `--import`). Tre marche, Xbox, PlayStation e Nintendo, riconosciute dal nome del pad (`Keys.make_of`); un pad sconosciuto mostra quelli Xbox. Sul web il nome si legge dal browser.
  - Se il giocatore cambia dispositivo o pad, i testi già a schermo si aggiornano (`Keys.look`).
  - **Trappola:** una lambda collegata a un segnale di `Input` fa crashare Godot all'uscita (anche `export_web.sh`). Usare un metodo.
- **Pagina Comandi** (`scripts/ui/controls_page.gd`), aperta anche con F1: un innesto nuovo con un tasto va aggiunto a `RIGHT`, e la riga compare solo quando Elia lo possiede. La mappa non ha un tasto sul gamepad: ci si arriva dalla pausa. Test: `tests/keys_test.tscn`; con finestra e `-- --capture` salva le immagini in `user://keys`.
- **Da far provare all'autore:** finestra della parata, ricarica del Guanto, danno dell'Innesco. La posa della parata è quella del pugno (nessuna posa propria), i suoni sono quelli esistenti.
- **Test:** `tests/innesti_test.tscn`; con finestra e `-- --capture` salva le immagini in `user://innesti`.

## Scelta finale e finali

- **Valli resta in ginocchio** dopo `boss_defeat`, anche quando la stanza si ricarica (`Valli.kneeling`): vicino a lei `[E] Ascolta Valli` apre la porta 2 (`"gate"` con `"gate_holds"`: resta chiusa quando il boss battuto riapre le altre).
- **Un cancello si apre da solo** appena la sua condizione è soddisfatta, anche con Elia nella stanza (`Room._physics_process`, dopo il dialogo). Prima lo si vedeva aperto solo rientrando: succedeva nell'Ala, preso il Coro neurale. Non si chiude mai se la stanza oltre è già stata visitata: un salvataggio più vecchio del cancello non resta bloccato.
- **Centralino obbligatorio:** `centralino` ha `"gate": ["2", "switchboard"]`. L'uscita verso la Sala delle Linee si apre solo dopo il terminale, così i messaggi di Nora alle culle hanno sempre il loro inizio. Chi arriva alla porta prima di averlo ascoltato sente perché è chiusa, una volta sola (`"gate_lines": "switchboard_wait"`, a meno di `Room.GATE_NEAR` px), e la memoria 10 accanto compare solo dopo (`"memory_after": "switchboard"`): parla della voce di Nora al telefono.
- **La scelta** parte dall'interfono nell'ufficio di Moretti, dopo `moretti_end`. Prima si può ancora tornare indietro per le memorie o Eco-0.
- **Tenere le crepe con meno di 12 memorie** porta a Bianco, ma prima `ending_faded` dice perché. L'ultima culla (`"last_cradle"`, Montacarichi) avvisa una volta sola (`missing_pieces`) quando `Ending.pick(true)` darebbe Bianco; dice che i pezzi mancano, mai quanti. Test in `culle_test`.
- **`Ending`** (`scripts/ui/ending.gd`, avviato da `main.gd`): `final_choice`, le due risposte (sorde per 0,6 s, per non rispondere saltando le battute), battute del finale, due immagini a tutto schermo con le loro battute, ringraziamento, crediti, poi il titolo. Il nome del finale (Oro, Bianco, Crepa) non si mostra mai: serve solo nei documenti e nel codice.
- **Il passato** (`PastCards`, `scripts/ui/past_cards.gd`, avviato da `Ending._remember` tra la scelta e le battute): sei quadri `past_*` da 6,2 s con una riga di ECO (`RoomsData.DIALOGUES["past"]`), circa 40 s. `[E]` passa al successivo, `[Esc]` salta tutto. Il trattamento è lo shader `shaders/shards.gdshader`, tutto sui texel del quadro: schegge attorno ai punti di `CARDS` (scelti perché nessuna crepa tagli un volto), che si uniscono con l'oro (Oro) o restano staccate e cadono (Crepa); nel Bianco niente crepe, le persone si sgretolano verso `past_*_empty` e poi sbiancano i colori. Oro e Crepa chiudono con i sei quadri come schegge di un pezzo solo (`WHOLE`).
- **Quadri** `past_*`: 640×360 e 64 colori (`"card"` in `process_gemini.py`); `past_*_empty` prende dal dipinto senza persone solo i punti dove stavano, con la tavolozza del primo (`"empty_card"`: va elaborato dopo il suo quadro).
- **Immagini conclusive**: due per finale, `ending_*_out` (battute `ending_*_out`) e poi `ending_*` nella bottega (battute `ending_*_card`), `"card"` anche loro.
- **Quale finale** (`Ending.pick`): `Ripristino` → Bianco. `Tenere le crepe` → Crepa se Elia non si è mai riparato, altrimenti Oro con almeno 12 memorie, altrimenti Bianco. Il numero di memorie non si mostra mai.
- **Condizione della Crepa:** «mai usare la saldatura d'oro» vuol dire mai riparare l'Integrità con [R] (`first_repair` non letto). L'innesto omonimo, lo scatto, è obbligatorio, quindi non poteva essere la condizione.
- **Salvataggio:** si salva prima della scelta. Continua riporta all'ultima culla (il Montacarichi) con Moretti già battuto, e gli altri finali restano raggiungibili.
- **Immagini Gemini** `ending_gold`, `ending_white`, `ending_crack` (prompt in art-prompts.md); con tutti i colori (`all_colors`), perché con la tavolozza da 64 l'oro diventa marrone.
- **Test:** `tests/endings_test.tscn`; con finestra e `-- --capture` salva le immagini in `user://endings`.

## Eco-0 e i nemici nelle stanze che non ne avevano

Richiesta dell'autore: nemici in tutte le stanze che non ne avevano, anche quelle sicure, ed Eco-0 subito, dietro una porta che si apre con tutte le memorie.

- **Nemici nuovi** (leggeri nelle stanze sicure):

| Stanza | Cosa |
|---|---|
| Vasca di Risveglio (`lab`) | un Rigetto sulla passerella bassa (ora il primo Rigetto del gioco: `first_reject` può partire qui) |
| Officina di Saldatura (`workshop`) | un Rigetto sul pavimento, tra il terminale e il pilastro |
| Sala pompe (`pompe`) | un Custode nell'aria sopra gli anelli |
| Studio di Valli (`studio_valli`) | un Rigetto e un gatto calmo |
| Ala di Rianimazione (`rianimazione`) | un gatto dal firmware rotto |
| Avamposto di Brando (`avamposto`) | un Rigetto |
| Ascensore di Servizio (`ascensore`) | due cani e un Rigetto corazzato (gli androidi che aspettano fuori dalla cabina) |
| Atrio del Reparto Bianco (`atrio_bianco`) | un cane e un Custode |

- **Cancello a memorie.** `"gate"` accetta, oltre a una battuta, un numero: la porta resta chiusa finché non si trovano tante memorie (`Room._gate_open`). La porta 3 dell'Officina, a destra oltre la barriera, usa `["3", 16]` (= `GameState.MEMORY_TOTAL`; un autoload non si può usare in una costante).
- **Deposito degli Scarti** (`scarti`, layout `SCARTI`): stanza segreta dietro quella porta, fondale Gemini `bg_scarti` (parti di androidi scartate) con una luce rossastra, sulla minimappa accanto all'Officina. Eco-0 è il carattere `E`.
- **Eco-0** (`scripts/entities/eco_zero.gd`, classe `EcoZero`, 22 punti). Non ha mosse sue: registra Elia passo per passo e rifà il suo percorso 1,2 s dopo (0,8 s a metà vita). All'inizio si scioglie dove sta e risorge sulle sue orme. Dove Elia si è fermato lo raggiunge (il contatto ferisce); dove ha colpito colpisce, e il braccio va indietro (B3) prima del colpo, perché il futuro di un'eco è già scritto; dove ha fatto lo scatto lo rifà e lascia gocce di resina (`EcoZero.Drop`) che restano a terra 2,5 s e feriscono. I colpi entrano sempre. In Overdrive rallenta come il resto e resta più indietro (al massimo 3 s). Sconfitto si scioglie in una pozza. Battute nuove `eco_zero_intro` e `eco_zero_end`. Fogli Gemini `eco_zero`, `eco_zero_b` elaborati a 41 px, come Elia; disegnato leggermente trasparente.
- **Base dei boss.** `Boss._move()` è il passo di movimento (fisica e limiti dell'arena): Eco-0 lo sostituisce mentre ripete il percorso.

## Musiche d'azione

Richiesta dell'autore: «vorrei una musica più d'azione». Chiesto se intendesse un brano per i boss o tutte le aree: **tutte le aree**.

- **Rigenerate tutte e tre** con ElevenLabs `compose_music` (music_v2, 120 s, strumentali; prompt in `audio-prompts.md`): cyberpunk scuro e teso, percussioni industriali «cliniche» (cassa secca, rullanti come vassoi d'acciaio, colpi di servo e idraulica), basso analogico che pulsa, tempo costante.
  - `music_ala` (Ala e titolo): 120 BPM, re minore, archi staccato e un motivo di piano sopra. Introduzione e una pausa quasi muta (13–16 s), poi la cassa entra a 16 s.
  - `music_serbatoi`: 112 BPM, si minore, cassa a ogni battito come un cuore che martella, colpi di tubo e valvola, arpeggi acquosi.
  - `music_serra`: 126 BPM, mi minore, tamburi tribali e marimba/kalimba in ostinato, violoncello.
- **Le versioni calme** restano in `assets/source/elevenlabs/music/calma/`: per tornarci, rimetterle in `music/` e ripristinare `start`/`end` nel MANIFEST e `Sfx.MUSIC_LOOPS`, `Sfx.BEATS`, `Sfx.DRIPS` (vedi la storia git).
- **Loop** (`MANIFEST` di `process_audio.py` = `Sfx.MUSIC_LOOPS`): 48 battute ciascuno, tagliati su una linea di battuta della griglia misurata sul file, dove il volume coincide. Ala da 16,15 a 112,16 s (la coda sfuma nella pausa prima della cassa, poi riparte la cassa); Serbatoi da 12,64 a 115,49 s; Serra da 21,98 a 113,40 s. Misurato sugli ogg: nella dissolvenza i colpi della coda e quelli prima della ripartenza coincidono entro 18 ms (Serbatoi) e 1 ms (Serra); all'Ala cadono nella pausa.
- **Gocce dei Serbatoi rimisurate:** griglia della cassa a 112 BPM esatti (209 colpi, 9 ms di scarto medio sul mp3, 12 ms sull'ogg), da 1,92 s; `Sfx.BEATS` = `60.0 / 112.0`, e `Sfx.DRIPS` passa a 4: una goccia a battuta, ogni 2,14 s, quasi il ritmo di prima. La griglia cade sulle stesse linee di battuta del loop, quindi resta a tempo dopo il ritorno.
- **Misurati, non ascoltati.** Volume -20 dB RMS come prima. Energia sopra i 250 Hz: Ala 19%, Serbatoi e Serra sotto il 10% (prima Serra 34%, Serbatoi 4%): con la cassa forte gran parte dell'energia sta in basso, e da un portatile potrebbero sembrare più vuote di quanto sono. Non si è controllato quale battito sia il primo della battuta (gli accenti sono piatti). `smoke_test` e `custode_test` passano; in gioco `Sfx` carica i tre brani in loop con gli offset giusti. **Decide l'autore ascoltando.**

## Posizioni ricontrollate e colpi catturati

- `placement_check` ha trovato e fatto correggere: un cane della Sfioratore con il corpo nel muro (spostato di una casella); i Lavandai di Vasca e Galleria e il Rigetto corazzato della Galleria a 3-4 caselle dall'ingresso (spostati più dentro); i due nodi dell'Archivista sopra il punto in cui Elia entra (ora due caselle più verso il centro, e la `P` della Sala dei Moduli spostata a sinistra del nodo, fuori dalla vista dell'Archivista). Il gatto calmo vicino all'ingresso della Camera stagna resta: non fa male.
- La base del Cantore: le prese dei cavi erano disegnate rispetto al tamburo, quindi quando canta (sale da 90 a 72 px e ondeggia) sprofondavano di 18 px nel pavimento e scivolavano di lato. Ora stanno ferme sul pavimento, affondate di `Art.FLOOR_SINK` come tutto ciò che sta a terra.
- Ogni colpo su Elia usa la stessa reazione (`Player.hurt`): suono `hurt`, hitstop 0.08 s, scossa 0.5, 12 scintille d'oro, contraccolpo, e il glitch dello schermo (`main._glitch(0.6)`). Hanno un effetto d'impatto proprio solo: lo schianto del Custode, il pugno a terra del Gorilla (`fx_gorilla`), il timbro dell'Archivista, la colonna del Cantore, l'acido del Lavandaio. Rigetto, cane, gatto, pugno e scatto dell'ultimo modello, spazzata e affondo di Valli, pugno di Eco-0 si vedevano solo dalla reazione di Elia: ora hanno `HitFx` (sotto).
- Non catturata: l'onda di latenza del Cantore. Mentre le bocche colpiscono, Elia è ancora invulnerabile quando l'onda passa.
- **`HitFx`** (`scripts/hit_fx.gd`): il segno che lascia un colpo dove prende Elia, per gli attacchi senza effetto dipinto. Disegnato sulla griglia dei texel come i segnaposto, dura un quarto di secondo e resta fermo durante l'hitstop. Cinque tipi:
  - `grab`: la presa del Rigetto (ruggine) e il contatto di Eco-0 (resina rossa);
  - `claw`: tre graffi, cane e gatto;
  - `punch`: stella e anello, pugno e contrattacco dell'ultimo modello, il colpo ripetuto di Eco-0;
  - `slash`: mezzaluna, la spazzata di Valli;
  - `ram`: scie di velocità e stella, lo scatto dell'ultimo modello e l'affondo di Valli.
  Ognuno ha il suo suono (`grab`, `claw`, `punch`, `slash`), da ElevenLabs (prompt in `audio-prompts.md`, misurati e non ascoltati); il tono sintetizzato in `Sfx.SYNTH` resta di riserva.
  Dal 24 dicembre i segni si assottigliano alle punte, seguono il verso del colpo e si disfano a retino, senza mai diventare trasparenti.
- Per usarlo: `Player.hurt` ora restituisce `true` se il colpo è andato a segno. `Enemy._strike(player, tipo, colore)` colpisce e mette il segno solo in quel caso. Un nemico che fa male al contatto dichiara `impact` e `impact_color`.

## Schegge, polvere, gocce e luci (`SpeckFx`)

Fino al 24 dicembre 2026 tutto quello che volava via da qualcosa era lo stesso `Fx.burst`: quadratini di 2×2 texel di un colore solo, che cadevano attraverso il pavimento e sparivano di colpo. Ora ogni materiale ha il suo (`scripts/speck_fx.gd`), sempre sulla griglia dei texel:

- `Fx.burst`: **scintille**, per metallo, corrente e colpi a segno. Scie lunghe quanto sono veloci, prima bianche, poi del loro colore, poi brace; rimbalzano su pavimento e muri. Un lampo all'inizio e, da 12 scintille in su, una luce breve sulla stanza. L'ultimo argomento (`toward`) è il verso del colpo.
- `Fx.dust`: **polvere** e calcinacci. Sbuffi che si gonfiano e si aprono a retino, un terzo sono schegge che cadono.
- `Fx.drops`: **gocce** di acqua, acido e resina; a terra diventano una macchia sottile che si asciuga.
- `Fx.motes`: **luci** che salgono, per ciò che cura o dona (riparazione, culle, innesti, memorie, frammenti) e per le braci della fornace.

Regole:

- Niente svanisce in trasparenza: si perdono texel, con lo stesso retino delle luci (`Fx.bayer`).
- Le collisioni guardano le caselle della stanza (`Room.tile_at_world`), non la fisica: il nodo padre deve essere la `Room`. Altrove le schegge volano libere.
- Ciò che è luce (scintille, luci, `HitFx`) usa `Fx.unlit()`, così il buio della stanza non lo spegne. Polvere e gocce prendono la luce.
- `Fx.star` è il lampo a raggi affusolati, usato da scintille, pugno di Elia, osteotomo e `HitFx`.

Rifatti insieme: il pugno di Elia, la lama dell'osteotomo in carica, l'anello della riparazione (ora attorno a tutta la figura), la scia dello scatto (`shaders/ghost.gdshader`: tre ori che si disfano); nelle stanze il vapore, le bolle della vasca, il pulviscolo e le braci (`Backdrop`).

- **Bolle della capsula** (Ala di Risveglio): `TankFx` (`scripts/tank_fx.gd`). `"rect"` è il liquido visto dal vetro, misurato sul fondale: le bolle nascono sul fondo, oscillano, scoppiano al pelo e non escono mai da lì.
- **Allagamento** (`Flood`): non è più un rettangolo piatto con una riga sopra. Due shader sulla griglia dei texel:
  - `flood_body`: ciò che sta sott'acqua ondeggia di un texel intero e diventa più scuro e freddo a fasce, a retino. Legge lo schermo già illuminato, quindi è `unshaded`;
  - `flood_skin`: il pelo dell'acqua, le onde, i raggi di luce che scendono e qualche bolla. Prende le luci della stanza.
  - `Flood.disturb(x, altezza)` increspa la superficie: lo usano il tuffo di Elia e i suoi passi a mezz'acqua. È solo disegno: livello, velocità e corto circuito non sono cambiati.
- **Getti e gocce dei tubi** (`WaterFx`): non usano più i fogli dipinti, solo i loro toni (`WaterFx.tones()`, letti da `fx_arc`).
  - Getto: `shaders/pour.gdshader`, un solo quad. Ogni filamento è posto in base a *da quanto tempo cade*, non a dov'è: per questo accelera, si allunga, si assottiglia e si sfilaccia senza giunte né ripetizioni. Al piede schiuma che ribolle e un velo di vapore a retino. Velocità, gravità e curva stanno in `WaterFx` e passano allo shader.
  - Goccia: si gonfia all'ugello, si stacca con la coda, scoppia in una corona con schizzi e due anelli. Ogni tanto la segue una più piccola. Sul pavimento pieno (`Leak.puddle`) c'è una pozza; su passerelle e liquido no.
- **Fulmine del Cantore e di Moretti** (`Cantore.Column`): disegnato texel per texel, perché `ShockFx` ruotato usciva dalla griglia. Un filo cerca il segno e la carica si raccoglie alla partenza; poi il fulmine con le diramazioni, che cambia forma e illumina la stanza; poi 0,45 s innocui (`AFTER`) di scia che si spezza e pavimento che si raffredda. Preavviso, durata e zona colpita non sono cambiati. Cattura: `tests/shock_capture.tscn`.
- **Onda di latenza** (`Cantore.LatencyWave`, la corrente che corre a terra): stesso disegno (`Column.jagged`, `Column.picture`). Scende dal tamburo, corre ad archi che toccano il pavimento, con una luce propria e una scia che si spegne in 0,4 s. Velocità, altezza da saltare ed effetto (comandi in ritardo, nessun danno) non sono cambiati. Il foglio `fx_cantore_wave` non è più usato. Cattura: `tests/shock_capture.tscn -- wave`.
- **Vedere tutto:** `tests/fx_capture.tscn`, una riga per effetto in cinque istanti (`user://fx`). Un pixel del foglio è un texel: va ingrandito a multipli interi.
- **Preavvisi: mai righe a puntini o a trattini.** Sembrano linee di mira provvisorie. Fulmine (`Cantore.Column`, anche di Moretti), laser e sbarre dell'Archivista sono ora fili di luce o di corrente. Tempi e zone colpite non sono cambiati.

## Pedane posate sui fondali

- Nelle stanze da una schermata (40×23) il fondale è quasi fermo rispetto ai blocchi: un tile = 32 texel del dipinto, e il dipinto scende al massimo di 8 px quando la camera è giù. Le pedane si possono quindi mettere su ciò che è dipinto.
- Spostate, prima erano lo stesso schema copiato in ogni stanza: **Corsia** (i letti sotto le cinque testate, fra le tende; la passerella della memoria 12 fra due tende), **Collaudo** (sei gradini sotto le sei capsule, il frammento su una mensola fra due capsule), **Soglia** (gradini sotto le finestre, la passerella del frammento sotto quella centrale), **Ala di Rianimazione** (non attraversano più la tenda), **Avamposto** (la passerella di mezzo è la mensola con le casse), **Sala dei Moduli** (fuori dal braccio meccanico), **Ascensore** (non copre la griglia), **Atrio del Reparto Bianco** (lontano dalla porta dipinta, l'ultima sul gradino del pannello a destra), **Deposito degli Scarti** (tre mensole dipinte più un gradino).
- `ala_test` e `atti_test` seguono i percorsi nuovi (`_climb` in atti_test prende il percorso salto per salto).
- Non toccate: le stanze più larghe di una schermata (il parallasse sposta il fondale) e quelle già coerenti (Varco, Settori, Sala Operatoria, Dorsale).

## Chiodo, il cane compagno

Richiesta dell'autore: mettere Chiodo nel gioco (narrativa.md, script.md `dog_meet`).

- **Grafica.** Il foglio Gemini `dog.png` c'era già (prompt in art-prompts.md, «Compagno: il cane prototipo»), mai elaborato: ora è `assets/art/dog.png`, 6 pose (seduto, due passi di trotto, accucciato che ringhia, morso in salto, guaito), alto come il cane da traccia, saldature tenute sulla rampa dell'oro (`"gold"` in `process_gemini.py`). Dipinto verso destra.
- **Incontro.** Carattere `c` nei layout: Chiodo aspetta seduto nello Sfioratore, a sinistra della valvola di destra (vicino alla culla la culla lo copriva). Dopo `flood_enter`, quando Elia arriva a 60 px parte `dog_meet` (testo di script.md). Entrando dalla porta 1 lo si incontra prima di vedere il branco (`first_hounds` scatta più a sinistra). Dietro di lui c'è il suo canile dipinto (`kennel`, chiave `"props"` della stanza), porta divelta e catena spezzata.
- **Compagno** (`scripts/entities/chiodo.gd`, classe `Chiodo`, gruppo `companion`). Dopo `dog_meet` `main._load_room` lo mette accanto a Elia in ogni stanza, anche dopo la morte; il salvataggio lo ricorda con la battuta.
  - Sta 26 px dietro Elia (davanti, se dietro c'è una porta o il bordo della stanza), trotta (80 px/s) e corre (150, poco più di Elia), si siede quando Elia si ferma. Salta gradini e buchi verso Elia, scende dalle passerelle quando Elia è sotto.
  - Non entra in acqua, nel liquido elettrificato e nelle barriere ad arco. Se resta indietro oltre 240 px, o bloccato per 1,5 s, ricompare dove Elia ha toccato terra asciutta l'ultima volta (`Player.last_safe`).
  - **Aiuta quando può:** ogni 4-8 s, con un nemico al suo livello entro 90 px, una volta su due ringhia (`dog_growl`, 0,4 s) e salta a mordere (`dog_bark`): 1 di danno.
  - **Paure:** mai contro un boss. Con un boss vivo nella stanza resta a 64 px da Elia, dalla parte opposta al boss, accucciato che ringhia.
  - Nessuno lo ferisce e non blocca nessuno (niente layer di collisione).
- **Secondo foglio** `dog_b.png`: in piedi, sdraiato (occhi aperti e chiusi), annusa, abbaia, si ritrae.
- **Reazioni nelle stanze** (chiave `"dog"` in `RoomsData`: dove, entro quanto da Elia, cosa fa). Finché Elia è vicino Chiodo va lì, poi torna al passo; un nemico da mordere viene prima.
  - **Corsia:** si sdraia accanto al primo letto. Solo lì: nell'Ala di Rianimazione non ci sono letti.
  - **Settori:** tre abbai sotto il primo oblò blindato. Più avanti una lastra d'acciaio lucidata (`floor_polish`, chiave `"polish"`): non ci mette le zampe, aspetta sul bordo ritraendosi e la salta quando Elia è oltre. Se ci finisce sopra guaisce (posa del primo foglio) e scappa.
  - **Avamposto:** annusa la carica di Brando col nastro.
  - **Ascensore:** durante `brando_meet` si mette davanti a Elia, senza abbaiare, poi resta seduto a guardare di là. Il riquadro dei dialoghi copre i piedi dei personaggi: il movimento si vede solo a battute finite.
- **Valori da far provare all'autore:** quanto spesso morde (`BITE_COOL`, `BITE_CHANCE`), la distanza a cui sta, la velocità.
- **Test:** `tests/chiodo_test.tscn` (anche il giro di tutte le stanze da tutte le porte: asciutto, a terra, vicino), `tests/chiodo_capture.tscn`. `beasts_test` toglie Chiodo dallo Sfioratore; `serbatoi_test` fa l'incontro sulla strada per la valvola.

## La Soglia, il filtro sensoriale

`PurityFilter` (`scripts/entities/purity_filter.gd`), chiave `"filter"` della stanza `soglia`: tre fasci sotto i tre pannelli dipinti, da terra al soffitto.

- **Ritmo.** Tre colpi (uno ogni 0,7 s, suono `monitor`) in cui bruciano, poi 1,6 s di pausa: il «tre colpi, una pausa» di `incident_report`. A occhio i fasci sono sempre uguali.
- **Chiodo guida** (`Chiodo._guide`): si ferma prima del fascio e ringhia mentre brucia; alla pausa abbaia, passa se Elia è entro 90 px, e lo chiama dall'altra parte. Non entra mai in un fascio acceso.
- **Bruciarsi:** 1 di Integrità, e Elia torna sul pavimento sicuro dal lato da cui veniva, col fascio rosso e Chiodo che guaisce. Lo scatto non protegge. Con l'Overdrive i fasci non riposano mai.
- **Non ci si blocca:** fra due fasci c'è sempre pavimento sicuro, si può tornare indietro, l'Overdrive finisce da solo, c'è una culla nell'Atrio. Senza Chiodo (salvataggi vecchi) i fasci si vedono rossi quando bruciano e pallidi in pausa.
- **Oltre il terzo** parte `soglia_end` e si spengono per sempre.
- **Scelte prese qui:** tolti i due cani, il gatto e il Custode (con i fasci accesi il contraccolpo sarebbe ingiusto, e la stanza prepara a Valli); gli «allarmi» sono il fascio rosso; nessun suono nuovo.
- **Valori da far provare all'autore:** `BEAT`, `PAUSE`, il danno, quanto è larga la luce (`HALF`).

## Audio dell'Atto III-V, dei finali e di FIRMWARE

- **Quattro aree** con musica e tono di stanza propri (`Sfx.MUSIC`, `Sfx.AMBIENTS`): Centralino, Ala di Rianimazione, Settori di Servizio, Reparto Bianco. Il Reparto Bianco è quasi muto: musica e tono circa 10 dB sotto gli altri.
- **Finali.** `music_ending_gold`, `_white`, `_crack` partono dopo la scelta (`Sfx.set_ending`), da sole: il tono di stanza si spegne. Tornando al titolo, anche dalla pausa, riparte la musica del titolo.
- **Boss.** Archivista (`arch_*`), ultimo modello (`model_*`), Valli (`valli_*`), Eco-0 (`eco_*`). `Boss.wake_sound` suona quando si accorge di Elia e quando si arrabbia, `Boss.down_sound` alla sconfitta. Il timbro dell'Archivista e il pugno dell'ultimo modello prima non avevano un suono di preavviso; Eco-0 chiamava `gurgle`, che come colpo singolo non esiste, e quindi taceva.
- **Chiodo** ha voce da cane vivo. `dog_yelp` è il guaito; `dog_whine` esiste ma nessuno lo chiama ancora.
- **FIRMWARE** non recita: i testi chiedono solo una voce (altezza, filtro), quindi le sue battute scorrono con sillabe sintetiche, una ogni 6 caratteri (`hud._voice`). `firmware` finché comanda, `firmware_off` (più bassa e cupa) dopo il «No.» di Elia, `firmware_white` (sottile) nel Reparto Bianco. Le battute prima del «No.» hanno ancora la voce piena.
- **Peso:** i suoni nuovi aggiungono circa 9 MB al pacchetto web, che non è stato riesportato.
- **Test:** `tests/audio_test.tscn` (ogni suono nominato negli script esiste, musica e tono di ogni area, finali, voce di FIRMWARE).
- **Misurati, non ascoltati: decide l'autore ascoltando.** Da controllare soprattutto: `amb_centralino`, `amb_rianimazione` ed `eco_melt` (registrati molto piano, quindi alzati di 20 dB: possibile fruscio), `arch_cone` (si spegne prima del cono) e le tre giunture senza battito (Reparto Bianco, Oro, Crepa).

## Opzioni, crediti e gamepad

- **Opzioni** (`MenuList.options_items`, dal titolo e dalla pausa): Volume (generale, c'era già), Musica, Effetti, Schermo intero, Scossa dello schermo.
  - I volumi vanno a passi del 20%: a passi del 10% usciva un 70%. Un valore salvato prima viene portato sul passo più vicino.
  - Due bus audio in `default_bus_layout.tres`, `Musica` ed `Effetti` (anche toni di stanza e suoni posizionali). **Ogni nuovo `AudioStreamPlayer` deve dichiarare il suo `bus`**, altrimenti segue solo il volume generale.
  - Schermo intero non c'è nella build web: ci pensano il browser e il pulsante di itch.
  - La scossa si spegne in `GameState.shake`; hitstop e glitch dello schermo restano.
  - Si salvano a ogni modifica in `user://options.cfg`, separato dal salvataggio: Riattiva non li tocca. I test usano un altro file (`GameState.options_path`).
- **Crediti** (`scripts/ui/credits.gd`): una pagina, dal titolo e dopo il ringraziamento alla fine; si chiude con qualunque tasto dei menu o un clic. Ci sono solo i nomi scritti nel repo.
  - «Un gioco di DSLV-tech» (nome scelto dall'autore, `Credits.AUTHOR`). Eventuali altre persone vanno in `Credits.LINES`.
  - La licenza MIT di Godot chiede di allegare il suo testo: nella pagina c'è solo il rimando, perché l'avviso di copyright contiene un 7. Il file accanto alla build lo scrive `tools/export_web.sh` (`LICENZE.txt`).
- **Gamepad.** Tre difetti trovati con eventi simulati e corretti:
  - B non tornava indietro in nessun menu: in Godot 4.7 `ui_cancel` ha solo Esc. Ora B è aggiunto in `GameState._setup_input`;
  - spingendo piano la levetta si scendeva di due righe (`move_*` scatta a 0,2, `ui_*` a 0,5): i menu contano da metà corsa (`MenuList._just`);
  - rispondeva solo il primo gamepad collegato: ora tutti.
  - Grilletti: destro = filo d'oro, sinistro = resina, ognuno solo il suo; al 10% della corsa non scattano.
- **Non provato:** un gamepad vero. I simboli delle tre marche sono stati visti con pad finti, PlayStation e Nintendo anche nel browser (vedi «Tasti a schermo»).
- **Test:** `tests/options_test.tscn`; `endings_test` passa dai crediti; `menu_capture` salva anche `title_credits` e `pause_options`.

## Rete delle culle

Il mondo è una fila di stanze senza scorciatoie: il Deposito degli Scarti si apre con l'ultima memoria, quasi alla fine, e per tornarci bisognava rifare a piedi tutto il gioco.

- **Come funziona.** La prima pressione alla culla riposa, come sempre. Quando la culla non ha più niente da dare (Integrità e Overclock pieni, checkpoint già lì) e Elia ha riposato in almeno un'altra, il suggerimento diventa «Raggiungi un'altra culla» e la stessa pressione apre la pagina `"travel"` di `PauseMenu`: la mappa, dove si scelgono solo le culle già usate.
- **Codice.** `GameState.cradles`, `rest_at`, `can_travel_from`; `main._travel`. Elia è invulnerabile durante la dissolvenza (un nemico vicino alla culla di partenza lo colpiva).
- **Salvataggi vecchi:** senza `"cradles"`, valgono le culle delle stanze visitate.
- **Battuta nuova** `cradle_network`, al riposo nella seconda culla. Testo mio, da far approvare all'autore.
- **Due culle in più**, perché dopo la morte si riattraversavano troppe stanze: **Sala delle Linee** (prima del Cantore, erano quattro stanze) e **Ascensore di Servizio**, sulla passerella dove i cani non arrivano (prima dell'ultimo modello, erano due).
- Su e giù nella mappa ora non saltano mai un'ala (`MapView.step`).
- **Cosa dice un riposo** (`Cradle._beats`), in ordine: prima culla, rete, messaggio di Nora della stanza (chiave `"message"`: `varco`, `avamposto`, `atrio_bianco`, `montacarichi`; solo dopo `switchboard`), avviso delle memorie nell'ultima (`"last_cradle"`). Finché resta qualcosa da dire la culla fa riposare di nuovo invece di aprire la rete.
- **Dialoghi in coda** (`Hud._queue`): una battuta chiesta mentre un'altra è aperta la segue. Prima la cancellava, e risultava già letta.
- **Suggerimento della stanza:** se all'ingresso parte un dialogo, il testo con i comandi (`tip`) aspetta che finisca, poi resta i suoi 5 secondi.
- **Registrazioni di Valli** (`voce_1`, `voce_2`, `voce_3`): sono i `"beat"` di `contain`, `vasca` e `colture`.

## Comandi: tasti propri, colpi anticipati, vibrazione

- **Tasti riassegnabili** (`scripts/ui/key_binds.gd`, pagina Comandi). Si sceglie una riga, si conferma, si preme il nuovo tasto. Un tasto per azione e per dispositivo; se era di un'altra azione le due si scambiano. Direzioni e pausa sono fisse, perché muovono i menu. Si salvano in `user://options.cfg`, solo quelli cambiati; «Tasti di partenza» compare quando serve.
  - Un'azione nuova va aggiunta a `KeyBinds.ACTIONS`, oltre che a `ControlsPage`.
- **Colpo e scatto anticipati:** chiesti fino a 0,12 s prima di essere pronti (`Player.BUFFER`, come il salto) partono da soli. Prima si perdevano.
- **Spigoli:** un salto che tocca un blocco con al massimo 5 px di testa (`Player.CORNER`) scivola di lato e continua.
- **Vibrazione del gamepad**, forte quanto la scossa dello schermo ma indipendente (`GameState.shake`), con la sua voce nelle Opzioni. **Non provata con un gamepad vero.**
