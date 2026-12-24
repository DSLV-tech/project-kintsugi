# Project Kintsugi — Piano dell'Atto II

> **Struttura in cinque atti** (vedi [narrativa.md](narrativa.md), «Struttura»): l'Atto II ora è
> solo Serbatoi e Serra; **Centralino e Ala di Rianimazione sono l'Atto III**. Questo file resta
> il piano di lavoro di tutte e quattro le zone finché l'Atto III non ha un file suo.

Proposta di lavoro per il secondo livello. Trama, personaggi e tono restano quelli di
[narrativa.md](narrativa.md); i testi già scritti sono in [script.md](script.md). Qui ci sono
stanze, meccaniche, armi e ordine di lavoro. I **Serbatoi della Piena** sono nel gioco, con grafica
provvisoria (vedi «Serbatoi della Piena: cinque stanze»); il resto è ancora proposta.

## Cosa contiene l'Atto II

| Zona | Cosa succede | Innesto o strumento | Memorie |
|---|---|---|---|
| Serbatoi della Piena | ECO ricorda l'annegamento un pezzo alla volta (`flood_enter`) | **Filo d'oro** (`grapple_unlock`) | 6–7 |
| Serra dei Tessuti | Tessuto cresciuto fuori controllo; le piante della bottega | **Pistola a resina** | 8–9 |
| Centralino (midpoint) | I messaggi di Nora, il consenso falso, Valli al telefono (`switchboard`) | **Osteotomo** (scalpello) | 10–11 |
| Ala di Rianimazione | I letti degli altri Soggetti; «No.» (`reanimation_wing`) | **Coro neurale** (`overdrive_upgrade`) | 12–13 |

Proposta: costruire prima **solo i Serbatoi della Piena** come livello giocabile completo, dall'Archivio
fino all'uscita verso la Serra. Le altre zone dopo, una alla volta.

## Armi: attrezzi e innesti, non armi da fuoco

Elia è un restauratore. Si difende con quello che sa usare: le mani, la resina, uno scalpello.
Regole:

- **Ogni arma serve due volte**: in combattimento e per aprire strade. Così cambia anche il modo
  di esplorare, e si possono nascondere cose nelle stanze già visitate.
- **Ogni arma ha una riga di ECO** quando la trovi: un ricordo di bottega, non una spiegazione.
- **Niente fogli di animazione nuovi per Elia.** L'arma compare solo nel colpo: filo, gocce di
  resina e lama si disegnano in codice sopra il fotogramma del pugno che c'è già. Rifare corsa,
  salto e posa con un oggetto in mano costerebbe tutti i fogli da Gemini.

### Filo d'oro (Serbatoi, Sala pompe) — prototipo fatto

Movimento provato nella stanza `prova_filo`, combattimento in `prova_lotta` (vedi CONTINUARE.md).

- **Movimento:** dal palmo parte un filo d'oro che si aggancia ai punti metallici vicini (anelli,
  ganci da soffitto). Elia oscilla o viene tirato verso il punto.
- **Combattimento** (fatto): agganciato a un Custode in volo lo tira giù, stordito per 2,5 s
  (provato dall'autore: giusto così); a un Rigetto corazzato strappa la piastra, che respinge i
  pugni.
- **Tasti proposti:** U · grilletto destro.
- Testo già scritto: `grapple_unlock` in script.md.

### Pistola a resina (Serra dei Tessuti) — prototipo fatto

Provata nella stanza `prova_resina` (`tests/resin_room.tscn`, test in `tests/resin_test.tscn`):
goccia dritta dal corpo di Elia, gittata 176 px; 10 di overclock a colpo; sul muro un gradino
a senso unico per 5 s (lampeggia nell'ultimo); sul nemico lo blocca per 3 s, anche in aria, e
intanto non fa danno. Valori da far provare all'autore.


- **Combattimento:** spara gocce di resina che bloccano un nemico per qualche secondo. È la prima
  arma a distanza.
- **Movimento:** sui muri la goccia si indurisce e diventa un appiglio per pochi secondi: un
  gradino che costruisci tu.
- **Costo:** consuma overclock, come l'Overdrive. L'overclock si guadagna colpendo i nemici:
  colpire per poter sparare.
- **Tasti proposti:** I · grilletto sinistro.
- Testo (`resin_unlock`, nel gioco e in script.md):

```
SISTEMA: STRUMENTO ACQUISITO — PISTOLA A RESINA
FIRMWARE: Resina conduttiva a presa rapida. Uso previsto: sutura. Uso dell'ospite: non previsto.
ECO: Due gocce e si tiene. Lei diceva che ne mettevo troppa.
```

### Osteotomo, lo scalpello chirurgico (Centralino) — prototipo fatto

Provato nella stanza `prova_osteotomo` (`tests/chisel_room.tscn`, test in `tests/chisel_test.tscn`):
tenere J 0,45 s carica una lama di luce sul pugno; lasciando, colpo forte da 3 (portata 44 px) che
apre i muri `X` con le crepe d'oro, per sempre. Valori da far provare all'autore.


- Trovato sulla scrivania di Valli. Per l'Istituto è uno strumento per tagliare l'osso; Elia lo
  riconosce come uno scalpello da restauro.
- **Combattimento:** potenzia il pugno. Tenendo premuto l'attacco si carica un colpo più lungo e
  più forte.
- **Movimento:** il colpo caricato apre i muri incrinati con venature d'oro. Si possono mettere
  anche nelle stanze dell'Atto I, con frammenti o segreti dietro, per premiare chi torna indietro.
- **Tasti:** nessuno nuovo, si tiene premuto l'attacco (J · X).
- Testo da aggiungere a script.md (`chisel_unlock`):

```
SISTEMA: STRUMENTO ACQUISITO — OSTEOTOMO
FIRMWARE: Strumento chirurgico per il taglio dell'osso. Proprietaria registrata: I.V.
ECO: Uno scalpello. Si batte piano sulla crepa, finché non decide lei dove aprirsi.
```

## Serbatoi della Piena: cinque stanze

*Fatte* in `rooms_data.gd` e giocate da `tests/serbatoi_test.tscn` salto per salto, dall'Archivio
(porta 6) alla Cisterna. Com'è venuta ogni stanza è in CONTINUARE.md. Differenze dalla proposta qui
sotto: un Lavandaio nella Vasca e uno nella Galleria, accanto a Rigetti (anche corazzati) e a un Custode; una memoria è
nella Galleria e l'altra in fondo alla Cisterna, dove prenderla fa salire l'acqua; l'uscita verso la
Serra è una paratia sigillata con il terminale di fine slice.

Proposta di partenza:

| Stanza | Ruolo | Cosa c'è |
|---|---|---|
| Sfioratore | Ingresso dall'Archivio | Riga `flood_enter`. Insegna che l'acqua manda in cortocircuito la resina. Una culla di resina. |
| Vasca di decantazione | Puzzle | Valvole che alzano e abbassano l'acqua e aprono percorsi diversi. |
| Sala pompe | Innesto | Altare del Filo d'oro. Primi punti d'aggancio, messi dove non si può sbagliare. |
| Camera di Calata | Boss | L'Androide Modello 1 (`O`, `ModelloUno`), subito dopo il Filo d'oro. *Fatta*: vedi CONTINUARE.md, «Androide Modello 1». |
| Galleria dei serbatoi | Prova del Filo | Traversate sopra l'acqua profonda. Memorie 6–7. Nemico nuovo: i Lavandai. |
| Cisterna | Momento forte | L'acqua sale mentre risali: il ricordo dell'annegamento si gioca, non si racconta. Uscita verso la Serra. |

**Lavandai** (nemico nuovo, da narrativa.md): pulitori che sciolgono i corpi nell'acido. Lenti,
spruzzano acido a terra e lasciano pozze che restano per qualche secondo. *Fatti* (`Washer`,
carattere `L`): vedi CONTINUARE.md. Un Rigetto e un Custode
non bastano per un livello intero.

**Lavandaio Capo / Colosso della Piena** (boss nuovo, opzionale; vedi narrativa.md, «Boss e
scontri»): in una diramazione dei Serbatoi, prima o dopo l'Androide Modello 1. Getti d'acido e
correnti; si vince col posizionamento dietro pilastri e paratie. Con lui arriva il **Guanto
d'acido / Neutralizzatore**, che riduce la corrosione. *Fatto lo scontro* (vedi CONTINUARE.md, «Lavandaio Capo»), nella Vasca di Bonifica sopra la Galleria, e il Guanto d'acido (CONTINUARE.md, «Innesti degli Atti II e IV»).

## Serra dei Tessuti: cinque stanze

*Fatte come layout* in `rooms_data.gd`, con i cinque fondali Gemini (`bg_camera_stagna`, `bg_vivaio`, `bg_colture`,
`bg_pozzo`, `bg_recinto`; catture in `docs/serra_fondali.png`) e suono proprio
(`amb_serra`, `music_serra`); giocate da `tests/serra_test.tscn` salto per salto, dalla paratia della
Cisterna (ora aperta, porta 2) al Recinto. La fine della vertical slice è passata alla fine del
gorilla (`gorilla_end`). Testi nuovi: `serra_enter`, memorie 8 e 9, `gorilla_intro`, `gorilla_end`. Da far provare all'autore: il percorso intero, soprattutto le salite a resina
(tre gocce per muro, il tetto passivo dell'overclock è 30).

| Stanza | Ruolo | Cosa c'è |
|---|---|---|
| Camera stagna | Ingresso dalla Cisterna | Aria calda e umida. Una culla di resina. Un gatto calmo che scappa avanti: indica la strada. |
| Vivaio | Combattimento | Tessuto cresciuto sulle griglie, Rigetti e un gatto dal firmware rotto. Memoria 8 (le piante della bottega). |
| Laboratorio delle colture | Strumento | Altare della pistola a resina. Subito dopo, un muro liscio da salire con le gocce: dove non si può sbagliare. |
| Pozzo delle radici | Prova della pistola | Salita verticale tra radici e tubi: appigli di resina, nemici bloccati a mezz'aria. Memoria 9 (il litigio, la tazza). In cima, una culla di resina prima del boss. |
| Recinto | Boss | Il gorilla Kintsugi; la porta si chiude finché combatte. Battuto, Elia apre il recinto e lui esce: è la via verso il Centralino. |

**Il gorilla Kintsugi** (boss, `assets/art/gorilla.png`, 6 pose) — *fatto* (`Gorilla`, carattere `G`,
giocato da `tests/gorilla_test.tscn`): 16 di vita, i colpi rimbalzano sulle saldature finché la
resina non gli incolla i pugni a terra subito dopo un attacco (finestra di 1,3 s; tiene 3 s,
1,5 nella seconda fase). Battuto, non torna più. Da tarare con l'autore: nel test bastano tre
incollate, forse è corto. Un prototipo di primate, riparato
con l'oro come Elia, che non esce mai dal recinto anche se la porta è aperta. È lo specchio del
difetto di Elia: tornare sempre indietro.

- **Attacchi:** da vicino, pugni a terra che feriscono dove cadono e mandano un'onda lungo il
  pavimento (si salta); da lontano, a turno, il balzo (prima arretra) e la carica (prima ruggisce:
  si passa con lo scatto o da una passerella; contro un muro resta stordito 1,9 s). Elia su una
  passerella: sempre il balzo. A piedi il corpo non ferisce e si ferma a 44 px.
- **La pistola serve:** una goccia sulla mano dopo un pugno a terra la incolla al pavimento per
  qualche secondo, ed è lì che si colpisce. Senza resina il gorilla non si apre quasi mai.
- **Seconda fase:** ogni attacco arriva due volte prima dell'apertura. Le crepe d'oro si accendono e il gorilla si stacca da solo dalla resina, più in
  fretta. Niente acqua nel recinto: è un corpo Riparato, e l'acqua lo chiuderebbe da sola.
- **Fine:** non muore. Si siede; Elia apre il cancello; il gorilla esce. Righe da scrivere in
  script.md (`gorilla_end`).

## Centralino: cinque stanze

*Fatte come layout* in `rooms_data.gd`, grafica provvisoria (niente fondali né suono proprio: usa
quelli dell'Ala); giocate da `tests/centralino_test.tscn` salto per salto. Si entra dal **cancello
del Recinto** (porta 2, a sinistra), chiuso finché il gorilla non è battuto. Testi nuovi:
`centralino_enter`, `switchboard` (ora nel gioco), memorie 10 e 11. La vertical slice finisce
con la memoria 11.

| Stanza | Ruolo | Cosa c'è |
|---|---|---|
| Dorsale dei Cavi | Ingresso dal Recinto | `centralino_enter`, una culla, un gatto calmo che fa strada. Un'alcova chiusa da un muro incrinato con un frammento: si torna con l'osteotomo. Passerelle fino alla porta in alto. |
| Sala di Smistamento | Combattimento | Due Rigetti e una coppia di cani da traccia sul pavimento; un frammento sulla passerella. |
| Studio di Valli | Strumento | L'osteotomo sulla scrivania (altare). Subito dopo, l'uscita chiusa da un muro incrinato: dove non si può sbagliare. |
| Il Centralino | Midpoint | Il terminale `switchboard` (Nora, Valli all'interno 0): finché non lo si ascolta l'uscita è chiusa. Passerelle fino a una sporgenza con un muro incrinato, e dietro la porta e la memoria 10, che compare solo dopo il terminale. Chi arriva alla porta prima sente perché è chiusa (`switchboard_wait`). |
| Sala delle Linee | Prova dell'osteotomo | Due tramezzi incrinati da sfondare, un Rigetto e un gatto dal firmware rotto in mezzo. Memoria 11 in fondo. |

Il boss del Centralino è nel **Quadro Generale**, a sinistra della Sala delle Linee (`Q`,
`scripts/entities/cantore.gd`, con il foglio di Gemini `cantore.png`). Due fasi:
- **il Centralino**: un nodo appeso a 90 px su quattro cavi che scendono a prese sul pavimento.
  I colpi rimbalzano; ogni cavo cede solo al colpo caricato dell'osteotomo. Intanto un arco
  di corrente scocca dal tamburo fino a dove sta Elia, dopo un segno rosso a terra e un filo di
  corrente spezzato che scende sul suo percorso (0,75 s).
- **il Cantore del Coro**: tagliati i cavi, scende a 72 px (lo si colpisce saltando, di lato:
  sotto, il corpo ferisce) e canta. Bocche del coro, una per paziente che ha detto sì, si aprono al nodo mentre
  prende fiato e volano urlando senza parole (lamento `lament`, niente testo da tradurre;
  hitbox fissa, 16×10 px): a terra, da saltare, o all'altezza del salto, da lasciar passare restando giù. Ogni quarta
  battuta un'onda di latenza a terra: non ferisce, ma per 2,5 s sinistra e destra arrivano con
  0,3 s di ritardo. A metà vita canta più in fretta. 12 colpi.
- Battuto, si spegne e cade; `cantore_end` chiude la vertical slice. Non torna più.
Le finestre di parata arriveranno con l'innesto dell'Atto IV. Vedi narrativa.md, «Boss e scontri».

## Ordine di lavoro

1. **Filo d'oro** in una stanza di prova, con grafica provvisoria. *Fatto il movimento*, provato
   dall'autore: l'oscillazione è giusta così (portata 120 px, filo a riposo 64 px, circa 340 px/s
   in fondo all'arco). Le stanze dei Serbatoi vanno disegnate su questi valori.
2. **Acqua che sale e scende** (valvole) e danno da cortocircuito. *Fatto* in `prova_piena`, con i
   galleggianti per dare un senso ad alzarla (vedi CONTINUARE.md). Provato dall'autore: velocità
   dell'acqua (28 px/s) e ritmo del corto (subito, poi ogni secondo) giusti così. La Cisterna potrà usare la
   stessa acqua con un livello che sale da solo.
3. **Le cinque stanze** come layout in `rooms_data.gd`, giocate con le tile e controllate
   salto per salto. *Fatto*, con `tests/serbatoi_test.tscn`. Provato dall'autore: la
   salita dell'acqua nella Cisterna (18 px/s) è giusta così. Da fargli provare: il percorso intero.
4. **Grafica da Gemini:** cinque fondali, punto d'aggancio, valvola, Lavandaio. *Fatti* i cinque
   fondali e il galleggiante. Anello e valvola restano disegnati in codice (cambiano colore e
   girano). Fatto anche il Lavandaio (`washer.png`).
5. **Testi, memorie e suoni.** *Fatti i testi* (`flood_enter`, `grapple_unlock`, le due
   memorie dei Serbatoi, `cistern_end`) e *i suoni*, da ElevenLabs (vedi CONTINUARE.md): il tono
   di stanza dei Serbatoi, senza gocce; gocce vere (Freesound, CC0) che cadono a tempo con
   il battito della musica; l'acqua che gorgoglia mentre si muove; la carica del Lavandaio; il relitto che
   sfrigola. Da ascoltare dall'autore.
6. Dopo i Serbatoi: Serra (pistola a resina), Centralino (osteotomo), Ala (Coro neurale). *Fatte tutte e quattro come layout*; l'Ala ha tre stanze (vedi CONTINUARE.md, «Ala di Rianimazione»).

## Idee per dopo (dell'autore, da non costruire ora)

Il punto di partenza c'è già: un nemico che l'acqua manda in cortocircuito non sparisce, resta
dov'è, spento e sdraiato, e affonda fino al fondo (`Enemy._shorted`).

- **Nemici a tenuta stagna.** Corpi Riparati sigillati che l'acqua non ferma: si battono con il
  Filo d'oro o con la spada. Devono riconoscersi a colpo d'occhio (guarnizioni, oblò), e non
  vanno messi dove l'acqua è l'unico modo di passare.
- **Una tuta per Elia.** Una tuta da palombaro che lo fa camminare sul fondo invece di
  nuotare. L'acqua (Flood) e il nuoto ci sono già.
- **Un livello sott'acqua.** Un'ala intera allagata, giocata con la tuta e contro i nemici a
  tenuta stagna. Da decidere dove va nella storia.

## Da decidere prima di scrivere altro

- **Memoria 11 e messaggio di Nora.** *Deciso così, da rivedere con l'autore:* la memoria
  («Non ha firmato niente…», prima numerata 13) resta, e si trova dopo il messaggio di Nora:
  si legge come la risposta di ECO, non come un doppione.
- **Il gradino del finale.** narrativa.md mette Nora sul primo gradino, script.md sul terzo.
  Il terzo è quello che scricchiola (memoria 1, messaggio di Nora): funziona meglio.
- **Ordine delle memorie.** *Fatto:* i numeri sono scambiati, il Centralino ha le memorie 10–11 e
  l'Ala le 12–13 (testi invariati).
- **Tasti.** I tasti proposti sopra sono liberi oggi, ma vanno provati sul gamepad: i grilletti
  in Godot sono assi, non pulsanti.
