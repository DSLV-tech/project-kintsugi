# Prestazioni, e cosa migliorare

Misure del 19 dicembre 2026 su un Mac Intel con Radeon Pro 5300M (OpenGL, GL Compatibility),
finestra 1280×720. Dove un numero è una stima e non una misura, è scritto.

## Come si misura

```bash
$G --path . res://tests/perf_test.tscn              # con la finestra in vista: fotogramma vero
$G --headless --path . res://tests/perf_test.tscn   # solo il lavoro della CPU
```

Il test stampa una tabella e la salva in `user://perf.txt`. Per ogni stanza riporta:
- il tempo di costruzione;
- il tempo per fotogramma (media, 95° e 99° percentile), con Elia allo spawn e al centro;
- il picco di CPU di process e di fisica;
- chiamate di disegno, oggetti e nodi.

Misura anche titolo, intro, la Cisterna che si riempie e le stanze dei tubi senza acqua.

Tre trappole, scoperte facendolo:

- **Finestra coperta = niente disegno.** Se la finestra di Godot non si vede (coperta da
  un'altra app, o `--headless`), il motore salta il disegno e allunga ogni fotogramma a 6,9 ms
  (`low_processor_usage_mode_sleep_usec`). Il test toglie l'attesa, così una riga "hidden" è il
  lavoro della sola CPU. Su questo Mac la finestra perde il fuoco dopo circa 10 s, quando l'app
  di Claude torna davanti: le misure grafiche valide qui sono titolo, intro e laboratorio.
- **I monitor di CPU di Godot** (`TIME_PROCESS`, `TIME_PHYSICS_PROCESS`) danno il fotogramma
  peggiore dell'ultimo secondo, non quello corrente. Il test li chiama "max".
- **Web nel pannello browser di Claude:** il pannello senza fuoco va a 30 Hz. Il tempo vero del
  gioco si legge avvolgendo il suo callback di `requestAnimationFrame` e misurandone la durata.

## Risultati

**Nativo, CPU per fotogramma** (headless, ms, media):

| Stanza | CPU | Costruzione |
|---|---|---|
| Laboratorio | 0,29 | 12 ms |
| Condotti | **2,47** (0,34 dopo il punto 2) | **64–67 ms** |
| Contenimento | 0,29 | 30 ms |
| Officina | 0,29 | 29 ms |
| Archivio | 0,27 | 21 ms |
| Sfioratore | 0,64 | 40 ms |
| Vasca | 0,88 | 32 ms |
| Sala Pompe | 0,45 | 32 ms |
| Galleria | 1,29 (spawn) / 0,27 (centro) | 38 ms |
| Cisterna | 0,65 | 37 ms |
| Cisterna che si riempie | 1,55 | — |

- **Condotti senza l'acqua dei tubi:** 0,28 ms invece di 2,47, quindi `WaterFx` è il 90% della CPU
  della stanza.
- **Galleria:** il costo allo spawn è per circa metà dei nemici (un relitto che affonda e
  scintilla, più due attivi).
- **Costruzione di un tubo:** 7,3 ms per un getto (`stream`), 1,3 ms per un gocciolatoio (`drip`).

**Nativo, fotogramma con la finestra in vista:** titolo 0,97 ms, intro 1,2 ms, laboratorio
2,2 ms (p99 4,2). Margine larghissimo.

**Chiamate di disegno per stanza** (finestra in vista). "Dopo" è con le piastrelle in pochi lotti
(punto 1 sotto, fatto il 19/12), allo spawn:

| Stanza | Prima | Senza le piastrelle | Dopo |
|---|---|---|---|
| Laboratorio | 350 | 46 | 54 |
| Condotti | 1300 | 55 | 62 |
| Contenimento | 622 | 52 | 67 |
| Officina | 728 | 55 | 59 |
| Archivio | 345 | 50 | 58 |
| Sfioratore | 876 | 42 | 54 |
| Vasca | 955 | 43 | 54 |
| Sala Pompe | 1037 | 45 | 54 |
| Galleria | 1056 | 49 | 61 |
| Cisterna | 1140 | 51 | 79 |

**Web** (la build per itch, nel pannello browser), lavoro del motore per fotogramma:
- **titolo:** 3,9 ms;
- **Officina:** mediana 15,1 ms, p95 29,6 ms, punte di 62 ms. A 60 Hz il limite è 16,7 ms: sul
  web l'Officina perde fotogrammi.
- **Dettaglio WebGL nell'Officina:** circa 27.000 chiamate WebGL e circa 1.200 cambi di vertex
  array a fotogramma. In nativo il driver regge 700 chiamate di disegno; nel browser ognuna costa
  una ventina di chiamate WebGL validate una per una.
- **Condotti, stima:** con 1300 chiamate di disegno sarebbero peggio dell'Officina. Non misurato:
  per arrivarci nel pannello bisogna giocare.

**Web, rimisurato il 23 dicembre 2026** (gioco completo, pannello browser di Claude): lavoro del
motore per fotogramma in tutte le stanze, Elia allo spawn.
- **Mediana fra 5,6 e 7,7 ms**, sotto i 16,7 ms dei 60 Hz. L'Officina è passata
  da 15,1 a 6,8 ms, i Condotti stanno a 7,0 (punti 1 e 2 qui sotto).
- 95° percentile sotto i 13 ms, salvo Sala Pompe (15,8) e Atrio del Reparto Bianco (16,9, appena entrati). Chiamate di disegno fra 42 e 73.
- **Punte di 285–391 ms** nella prima stanza di ogni ala: era la musica nuova, decodificata tutta
  insieme. Spostata nel nero del caricamento (`Sfx.loop`): ora 39–86 ms.
- Attenzione: il pannello non guardato sospende `requestAnimationFrame`, e il gioco sembra fermo.

**Nativo, dopo il rifacimento di effetti e acqua** (24 dicembre 2026, `perf_test` a finestra visibile):

- Tutte le stanze fra 3,5 e 9 ms di media, 44–72 chiamate di disegno; Cisterna 5,7 ms, mentre si riempie 5,5.
- Costo CPU degli effetti brevi (headless): colpo a segno 0,15 ms, morte di un nemico circa 1 ms, segni dei colpi 1–1,7 ms per 0,2 s, laser dell'Archivista circa 0,2 ms.
- Nel browser i tempi con l'acqua nuova non sono stati misurati in modo affidabile (altri processi al lavoro): da rifare.

## Ottimizzazioni, dalla più utile

1. **Fatto: piastrelle in pochi lotti** (`room.gd`, `_draw`). Ombre e giunti degli angoli si
   raccolgono mentre si disegnano le piastrelle e si disegnano dopo (le ombre in un solo
   `canvas_item_add_triangle_array`). Immagine confrontata pixel per pixel col prima, stanza per
   stanza: al massimo 1/255 di differenza su qualche centinaio di pixel (arrotondamento della
   fusione). Chiamate di disegno nella tabella sopra. Sul web non ancora rimisurato (punto 5).
   Analisi di partenza, per riferimento: Per ogni blocco la stanza disegna:
   - il terreno (texture);
   - gli angoli interni (texture);
   - l'ombra di profondità, come quattro triangoli senza texture, uno per comando.

   L'alternanza spezza il lotto a ogni piastrella: da 300 a 1250 chiamate di disegno, contro le
   42–55 di tutto il resto. Rimedio, a immagine identica (l'ombra copre solo la sua piastrella):
   - prima tutto il terreno e gli angoli di tutte le piastrelle;
   - poi tutte le ombre in un solo comando (`RenderingServer.canvas_item_add_triangle_array`).

   Atteso: poche decine di chiamate per stanza, e sul web l'Officina verso i 4 ms del titolo
   (stima). In alternativa si può cuocere lo strato fisso delle piastrelle in una texture alla
   costruzione della stanza.
2. **Fatto: acqua dei tubi** (`water_fx.gd`, allora `shaders/pour_column.gdshader`, oggi sostituito
   da `shaders/pour.gdshader`: sempre un quad per getto. Condotti, headless, mediana: 0,43 ms con l'acqua, 0,14 senza,
   misurati con il computer occupato da altro; da rifare a macchina libera e sul web. Fulmine del
   Cantore: 2 ms per forma, cinque forme a colpo; onda a terra 0,4). Sotto la testa
   ferma, la colonna è un solo quad: lo shader rifà riga per riga quello che faceva lo script
   (riga del foglio, assottigliamento, increspature con lo stesso `hash(Vector2i)` di Godot,
   murmur3 riscritto nello shader). Gli estremi opachi di ogni riga si leggono una volta per
   foglio in una piccola texture RG8. Confronto pixel per pixel col prima, tre getti (uno
   attenuato con `modulate`) a cinque istanti fino a 600 s: identico. CPU dei Condotti (headless):
   da 2,47 a 0,34 ms (senza acqua 0,26). Costruzione invariata (64–65 ms). Sul web non ancora
   misurato: lo shader usa interi senza segno, che WebGL 2 supporta. Analisi di partenza: Il getto disegna la colonna una riga di texel alla volta
   (ricerca in tabella, hash e un comando per riga), centinaia di righe per getto, a ogni
   fotogramma. Costa 2,2 ms di CPU nei Condotti, e sul web di più.
   - Rimedio migliore: il corpo della colonna in uno shader su un solo quad, con scorrimento,
     assottigliamento e increspature calcolati per riga sulla GPU.
   - Rimedio minimo: fermare `_process` e il ridisegno quando il getto è fuori schermo
     (`VisibleOnScreenEnabler2D`).
3. **Fatto: costruzione dei tubi** (`leak.gd`, `water_fx.gd`). `outlet()`, il foro aperto con
   l'orlo e i toni dell'acqua (`_tone`) si calcolano una volta per sprite in variabili statiche.
   Misura headless: un tubo nuovo da 6,5 (getto) e 1,0 ms (gocciolatoio) a 0,1 ms quando lo
   sprite è già letto; Condotti da circa 65 a 41 ms (il primo getto e il primo gocciolatoio
   pagano ancora la lettura). Stessi calcoli di prima, quindi stessa immagine; test tutti PASS.
   Analisi di partenza: Ogni tubo rilegge le immagini pixel per
   pixel (`_open_hole`, `_water_tones`, `_tone`, `_row_span`). Sono sempre gli stessi sprite:
   calcolati una volta per tipo e tenuti in variabili statiche, i Condotti passerebbero da circa
   65 a circa 45 ms di caricamento (stima: 2 getti × 7,3 + 3 gocciolatoi × 1,3).
4. **Fatto: download diviso in due** (25 dicembre 2026; `later.pck`, vedi «Export web» in
   CONTINUARE.md). Prima del titolo si scaricano circa 18 MB invece di 39 (motore compresso dal
   server compreso). Motore e gioco sono chiesti subito dalla pagina (`preload`), non dopo
   `index.js`. Avvio dopo il download, in locale nel pannello browser: 2,2 s, di cui 1,3 prima di
   ogni riga nostra (motore) e 0,4 per decodificare la musica del titolo. Provato e scartato:
   WebP al massimo sforzo, 5% in meno sui fondali e 16 s a immagine.
   **Motore web più leggero** (da fare, ora è la leva più grande): `index.wasm` pesa 39,5 MB, 10 compresso. Un template di export compilato
   con `disable_3d=yes` e senza i moduli non usati è molto più piccolo; il guadagno esatto va
   misurato. Serve compilare Godot per il web (SCons ed Emscripten): un lavoro di setup a sé.
5. **Rimisurare il web in Chrome vero**, a finestra in primo piano: finora solo nel pannello di Claude.
6. **Già fatto in questa sessione:** il logotipo del titolo si costruiva in 241 ms (uno scatto
   all'apertura, peggiore sul web); ora 25 ms, senza lambda per pixel.
7. **Picchi di fisica all'ingresso di una stanza** (fino a 40 ms nella Vasca: i primi passi dopo
   la costruzione dei corpi). Li copre la dissolvenza. Bassa priorità.

## Miglioramenti (gioco e rifinitura)

- **Da provare dall'autore:**
  - tutti i suoni (qui solo misurati);
  - valori del Lavandaio;
  - percorso intero dei Serbatoi e camera verso gli anelli alti;
  - titolo e intro nuovi;
  - grilletto del gamepad per il filo.
- **Intro:** si salta con qualunque tasto, anche per sbaglio. Valutare "tieni premuto per
  saltare".
- **Mira del filo:** decidere se anelli e nemici vicini confondono (ora vince il più vicino).
- **Storia:** l'uscita vera dei Serbatoi verso la Serra, poi Serra, Centralino e Ala
  (`atto-ii.md`, punto 6).
- **Idee dell'autore per dopo:** nemici a tenuta stagna, tuta per Elia, livello subacqueo
  (`atto-ii.md`).
