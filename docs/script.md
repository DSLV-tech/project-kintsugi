# Project Kintsugi — Script dei testi

Testi del gioco, in ordine di apparizione. Personaggi e regole di scrittura in
[narrativa.md](narrativa.md).

**Convenzioni**

- `SPEAKER: testo` è una riga del box di dialogo. Speaker: `FIRMWARE`, `ECO`, `DOC` (cartelle
  e note a mano), `SISTEMA` (scritte neutre), `VALLI` (registrazioni e voce), `NORA` (messaggi
  vocali), `ELIA` (muto negli Atti I e II; dall'Ala di Rianimazione poche battute brevi, solo nei momenti che contano), `MORETTI` (Ettore Moretti, il capo dell'Aurea, nelle
  scene dal suo ufficio e, nell'Atto IV, in diretta sugli schermi), `SICUREZZA` (i suoi addetti).
- `[CARD]` è una schermata illustrata a tutto schermo (vedi le immagini di copertina e intro).
- `[TOAST]` è il messaggio breve al centro dello schermo.
- Gli **ID** tra parentesi sono le chiavi di `RoomsData.DIALOGUES`. Le righe marcate ✅ sono già
  nel gioco.

---

## Copertina e schermata del titolo ✅

- Titolo: **PROJECT KINTSUGI**
- Sotto il titolo, a schermo: *Istituto Ricostruttivo Aurea · Ala di Risveglio*. Il motto
  (*Riparare la frattura rendendola visibile.*) resta nei documenti: a schermo l'autore non lo vuole.
- Menu: `Riattiva` · `Continua` · `Opzioni` · `Spegni`
- Riga in basso a schermata ferma per 20 secondi: `ECO: ...c'è qualcuno?`

## Atto I — Risveglio

### Intro (`intro`) ✅

`[CARD]` — Su nero il monitor cardiaco della Vasca 12 (`VASCA 12 · MONITOR OSPITE`, `BPM ---`),
linea piatta; poi i battiti. Al terzo lo schermo si accende sul primo piano di Elia, cavi d'oro
alle tempie, e in alto il firmware si avvia:

```
SYSTEM REBOOTING...
RESINA CONDUTTIVA ......... OK
POMPA CARDIACA ............ AVVIATA
NEURAL LINK ............... ACTIVE
...c'è qualcuno?                      (ECO, in ambra, trema: poi la riga diventa)
SEGNALE ESTRANEO .......... FILTRATO
FIRMWARE .................. OPERATIVO
```

Stacco sull'illustrazione intera, e in basso: **VASCA 12 · OSPITE RIATTIVATO**

```
SISTEMA: ISTITUTO RICOSTRUTTIVO AUREA — PROGETTO KINTSUGI — VASCA 12
SISTEMA: Ultimo accesso del personale: 9 anni, 2 mesi, 11 giorni fa.
FIRMWARE: Impulso cardiaco rilevato. Ospite riattivato.
FIRMWARE: Integrità strutturale: 5 schegge su 5. Fratture saldate con resina conduttiva.
ECO: ...acqua. Tanta acqua. Poi niente.
FIRMWARE: Rumore neurale. Ignorato.
ECO: Qualcuno mi chiamava dalle scale.
FIRMWARE: Nessun membro del personale presente. Procedere verso l'uscita più vicina.
```

`[TOAST]` Riattivazione completata

### Vasca di Risveglio — terminale (`lab_log`) ✅

```
SISTEMA: REGISTRO DI RIATTIVAZIONE — VASCA 12
FIRMWARE: Tessuto ospite stabilizzato al 61%. Fratture compensate con resina conduttiva.
FIRMWARE: Obiettivo primario: preservare l'ospite. Obiettivo secondario: non definito.
ECO: ...la sveglia suona da ore. Perché nessuno la spegne?
FIRMWARE: È l'allarme di contenimento. Suona da nove anni.
ECO: Avevo freddo anche prima. Prima di cosa?
SISTEMA: Comandi — Muovi: A/D · Salta: Spazio · Attacca: J · Interagisci: E · Ripara: tieni R (10 frammenti) · Aiuto: F1
```

### Prima uccisione di un Rigetto (`first_reject`) ✅

```
FIRMWARE: Soggetto non identificato neutralizzato. Classificazione: Rigetto.
FIRMWARE: Innesto respinto dal tessuto. Resina non conduttiva. Memoria residua: zero.
ECO: Aveva le mani come le mie.
```

### Prima uccisione di un Lavandaio (`first_washer`) ✅

Nei Serbatoi. Va bene anche se muore in corto nell'acqua.

```
FIRMWARE: Unità di sanificazione neutralizzata. Classificazione: Lavandaio.
FIRMWARE: Compito: dissolvere il materiale non conforme.
ECO: Il materiale non conforme aveva un nome.
```

### Prima saldatura (`first_repair`) ✅

```
FIRMWARE: Frammenti conduttivi sufficienti. Saldatura della frattura in corso.
ECO: Non nasconderla. Seguila con l'oro.
FIRMWARE: Istruzione non standard. ...Eseguita.
```

### Culla di resina, primo riposo (`first_cradle`) ✅

```
FIRMWARE: Resina assorbita. Integrità ripristinata. Punto di riattivazione registrato.
ECO: Odora di colla calda. Di bottega.
```

### Officina di Saldatura — terminale (`workshop_note`) ✅

```
DOC: Nota a mano sulla cartella: «La resina conduce meglio dei nervi. Dove il corpo si è spezzato, il segnale corre più veloce. — I.V.»
ECO: Le mani ricordano un bancone. Una tazza rotta, la colla calda, polvere d'oro sulle dita.
FIRMWARE: Correlazione trovata: kintsugi. Riparare la frattura rendendola visibile. Metodo applicabile all'ospite.
ECO: Era un regalo. Non volevo buttarla.
FIRMWARE: ...Annotato.
```

### Altare degli innesti — Saldatura d'oro (`dash_unlock`) ✅

```
SISTEMA: INNESTO ACQUISITO — SALDATURA D'ORO
FIRMWARE: Filamento conduttivo saldato lungo le fratture degli arti inferiori. Impulso di spostamento disponibile.
SISTEMA: Scatto: K / Shift. Utilizzabile una volta in aria. Le barriere ad arco elettrico non possono fermare un corpo che conduce.
ECO: Brucia. Come quando si torna a camminare dopo tanto tempo.
```

### Archivio Clinico — terminale (`archive_file`) ✅

```
SISTEMA: FASCICOLO SOGGETTO 12 — CAMPO NOME RIMOSSO
DOC: Causa del decesso: annegamento. Consenso alla donazione firmato da un familiare. Firma illeggibile.
FIRMWARE: Dati identificativi corrotti. Ricostruzione impossibile. Accesso negato.
ECO: Il mio nome finiva con una vocale aperta. Mia sorella lo urlava dalle scale.
ECO: Elia.
FIRMWARE: ...Accesso consentito. Ospite: Elia. Ricostruzione in corso.
```

### Ufficio dell'Aurea — la sicurezza avvisa (`owner_watch`)

Dopo l'Archivio, prima dei Serbatoi. `[CARD]` — Un ufficio in alto sopra la città allagata. Una
parete di monitor a tubo catodico; su uno, piccolo e sgranato, Elia davanti al terminale.

```
SICUREZZA: Signore, movimento nel vecchio Istituto. Ala di Risveglio.
MORETTI: Droidi. Terminali che si riaccendono. Succede da nove anni.
SICUREZZA: Questo cammina da solo. E ha appena letto un fascicolo.
MORETTI: Ingrandisci. ...Vasca 12.
MORETTI: Stessa sezione della 13. Stessa resina, stesso firmware.
MORETTI: Mandate giù qualcosa di nuovo. Voglio vedere cosa sa fare.
```

## Memorie di ECO (collezionabili)

Ogni memoria è un frammento luminoso nascosto; raccoglierla mostra una riga di ECO e una di
FIRMWARE. Il finale Oro richiede almeno 12 memorie su 16. Le memorie 1–5 (Atto I) e le
due dei Serbatoi (Galleria e Cisterna) sono nel gioco ✅: carattere `m` nei layout di
`rooms_data.gd`, righe `memory_<n>` in `DIALOGUES`. A schermo non compare mai il loro numero: il
toast dice solo «MEMORIA RECUPERATA».

| # | Dove | ECO | FIRMWARE |
|---|---|---|---|
| 1 | Vasca di Risveglio | Il terzo gradino scricchiolava. Lo saltavo sempre. | Dato strutturale irrilevante. Conservato. |
| 2 | Condotti di Drenaggio | L'acqua entrava dalle prese della corrente. Faceva le scintille blu. | Corrispondenza: barriere ad arco. Paura registrata. |
| 3 | Sala di Contenimento | Lei diceva che ero lento. Che riparavo le cose degli altri e mai le mie. | Valutazione: corretta. |
| 4 | Officina di Saldatura | Polvere d'oro sotto le unghie per giorni. Non andava via. | Residuo metallico. Coerente con l'ospite attuale. |
| 5 | Archivio Clinico | La bottega aveva una campanella sulla porta. Fa ancora din? | Impossibile verificare. |
| 6 | Serbatoi della Piena | Ho visto l'acqua salire dalla vetrina. Ho pensato: la tazza è sul bancone basso. | ... |
| 7 | Serbatoi della Piena | Lei era già sulle scale. Gridava. Sono tornato giù lo stesso. | Causa del decesso: confermata. |
| 8 | Serra dei Tessuti | Le piante in bottega le annaffiava lei. Io me ne dimenticavo. | Ospite: affidabilità bassa su compiti ripetitivi. |
| 9 | Serra dei Tessuti | Un litigio. Volevo andarmene. Lei ha rotto la tazza per sbaglio, dopo. | Correlazione: oggetto riparato = oggetto del litigio. |
| 10 | Centralino | La sua voce al telefono è più bassa di come la ricordo. | Nove anni. Le voci cambiano. |
| 11 | Centralino | Non ha firmato niente. Lei non firma mai niente senza leggere. | Consenso falsificato. Registrato. |
| 12 | Ala di Rianimazione | Gli altri letti hanno ancora i nomi scritti a pennarello. Li leggo tutti. | Nomi rimossi dai registri. Conservati in memoria locale. |
| 13 | Ala di Rianimazione | Mi ha regalato la tazza il giorno che ho aperto la bottega con lei. Era già incrinata. Lo ha fatto apposta. | ... |
| 14 | Ascensore di servizio | Avevo paura di uscire. Anche prima. | Paura: invariata. Procedere comunque. |
| 15 | Reparto Bianco | Qui niente ha crepe. Non c'è niente da riparare. Non c'è niente. | Ambiente ostile. Preferenza dell'ospite: oro. |
| 16 | Sala Operatoria | Voglio tornare a casa. Non come prima. Come adesso. | ...Anche io. |

## Atto II — Le crepe

### Serbatoi della Piena, ingresso (`flood_enter`)

```
FIRMWARE: Livello idrico in aumento. Rischio di cortocircuito della resina.
ECO: Conosco quest'acqua.
FIRMWARE: Impossibile. Prima visita registrata.
ECO: Non qui. È la stessa acqua.
```

### Il cane (`dog_meet`)

Atto II, prima dei cani da traccia: sulla riva asciutta dello Sfioratore, davanti al suo vecchio
canile di laboratorio con la porta divelta e la catena spezzata, siede un prototipo canino con crepe
saldate come quelle di Elia. Non attacca. Quando Elia riparte, lo segue.

```
FIRMWARE: Unità canina, serie prototipo. Trattamento Kintsugi completo. Antecedente all'ospite.
FIRMWARE: Firmware compatibile. Segnale residuo presente.
ECO: Ha la stessa crepa sul muso. Mi annusa la mano come si annusa uno che si conosce.
FIRMWARE: L'unità segue l'ospite. Nessun comando inviato.
ECO: Lo so. Ha deciso lui.
```

### Primo gatto da corsia (`first_cat`)

Condotti o Sala di Contenimento: un gatto robot che non attacca, fa le fusa e scappa.

```
FIRMWARE: Unità di supporto emotivo, modello felino. Programma attivo: consolare il paziente.
ECO: Facevano così anche quelli veri. Ti guardano, poi decidono loro.
```

### Cani da traccia (`first_hounds`)

Serbatoi della Piena, prima del primo androide: il primo branco mandato dall'Aurea.

```
FIRMWARE: Tre unità quadrupedi in avvicinamento. Stanno seguendo la traccia della resina.
ECO: Mi stanno annusando. Come si annusa una cosa da riportare indietro.
```

### Primo androide dell'Aurea (`first_android`)

Il primo nemico costruito dopo il crollo: pulito, asciutto, nuovo.

```
FIRMWARE: Unità sconosciuta. Costruzione recente. Nessun danno da acqua.
ECO: Questo non è rimasto qui sotto. L'hanno mandato.
FIRMWARE: Trasmissione in uscita dall'unità. Qualcuno sta guardando.
FIRMWARE: In guardia respinge i colpi. Calcola dove si trova l'ospite e non corregge: quando manca il bersaglio, resta scoperta.
```

È il boss della Camera di Calata, tra Sala Pompe e Galleria. Dopo la sconfitta (`first_android_end`),
`[CARD]` — l'ufficio di Moretti, dalla riga di SISTEMA in poi: il monitor con Elia si spegne a scatti.

```
FIRMWARE: Unità inattiva. La trasmissione si chiude adesso.
SISTEMA: Un ufficio, in alto. Un monitor si spegne a scatti.
MORETTI: Due minuti e quaranta. La 13 ci metteva meno.
MORETTI: Mandate il modello successivo.
```

### Innesto — Filo d'oro (`grapple_unlock`)

```
SISTEMA: INNESTO ACQUISITO — FILO D'ORO
FIRMWARE: Filamento conduttivo esteso dal palmo. Aggancio ai punti metallici disponibile.
ECO: Come tenere una cosa che sta cadendo. Stavolta la tengo.
```

Nel gioco, fra la riga del FIRMWARE e quella di ECO, una riga SISTEMA spiega i tasti (come per la
saldatura): «Filo d'oro: tieni U vicino a un anello. Su/giù accorcia e allunga il filo, Spazio
salta e lascia la presa. Su un nemico lo strattona verso di te.»

### Strumento — Pistola a resina (`resin_unlock`)

Per ora solo nella stanza di prova `prova_resina`; il suo posto è il Laboratorio delle colture
della Serra.

```
SISTEMA: STRUMENTO ACQUISITO — PISTOLA A RESINA
FIRMWARE: Resina conduttiva a presa rapida. Uso previsto: sutura. Uso dell'ospite: non previsto.
ECO: Due gocce e si tiene. Lei diceva che ne mettevo troppa.
```

Nel gioco, prima di ECO, una riga SISTEMA spiega il tasto: «Pistola a resina: I. Ogni goccia
consuma overclock; colpire i nemici lo ricarica. Sul muro la goccia fa un gradino per pochi
secondi, sul nemico lo blocca.»

### Innesto — Guanto d'acido (`lavandaio_end`)

Il Lavandaio Capo, sconfitto nella Vasca di Bonifica, lascia il suo neutralizzatore.

```
FIRMWARE: Unità di bonifica ferma. Serbatoi d'acido scarichi.
ECO: Voleva che non restasse niente. Nemmeno le crepe.
FIRMWARE: Le crepe sono dati. Conservate.
SISTEMA: INNESTO ACQUISITO — GUANTO D'ACIDO
FIRMWARE: Neutralizzatore recuperato dall'unità. Il guanto assorbe una bruciatura d'acido o di resina nera, poi si ricarica.
ECO: Serviva a cancellare. Adesso serve a restare.
```

### Recinto — il gorilla Kintsugi (`gorilla_intro`, `gorilla_end`)

Proposta, già nel gioco. `gorilla_intro` quando Elia si avvicina:

```
FIRMWARE: Soggetto primate, prototipo P-3. Fratture saldate in oro: stessa tecnica dell'ospite.
ECO: Ha le crepe come le mie.
FIRMWARE: Il soggetto non riconosce l'ospite. Le saldature respingono i colpi.
FIRMWARE: Punto debole: a terra, dopo l'impatto. La resina lo terrebbe fermo.
```

`gorilla_end` quando è battuto (poi esce dal cancello):

```
FIRMWARE: Soggetto primate inattivo. Nessun danno strutturale grave.
ECO: Non voleva farmi male. Voleva solo che non entrassi.
SISTEMA: Elia apre il cancello del recinto.
ECO: Vai. Non serve restare dove ti hanno rotto.
FIRMWARE: ...Annotato.
```

### Cisterna — paratia della Serra (`cistern_end`)

Terminale accanto alla paratia, in cima alla Cisterna: ora la paratia è aperta verso la Serra
(porta 2), e la riga di fine slice è passata a `gorilla_end`.

```
SISTEMA: PARATIA — SERRA DEI TESSUTI — SBLOCCATA
FIRMWARE: Pressione oltre la paratia: aria umida, temperatura costante. Accesso consentito.
```

### Serra dei Tessuti — ingresso (`serra_enter`)

```
FIRMWARE: Umidità relativa: 96%. Impianto di coltura ancora attivo. Crescita non sorvegliata da nove anni.
ECO: Odora di terra bagnata. Di vasi sul davanzale.
```

## Atto III — Punto di non ritorno

### Centralino — ingresso (`centralino_enter`)

Nella Dorsale dei Cavi, appena oltre il cancello del Recinto.

```
FIRMWARE: Sezione comunicazioni. Linee esterne scollegate da nove anni. Una linea interna ancora attiva.
ECO: Da qualche parte suona un telefono. Non smette.
```

### Strumento — Osteotomo (`chisel_unlock`)

Sulla scrivania di Valli, nello Studio di Valli al Centralino (prima del centralino vero e proprio).

```
SISTEMA: STRUMENTO ACQUISITO — OSTEOTOMO
FIRMWARE: Strumento chirurgico per il taglio dell'osso. Proprietaria registrata: I.V.
SISTEMA: Osteotomo: tieni premuto J per caricare, lascia per un colpo forte. Apre i muri con le crepe d'oro.
ECO: Uno scalpello. Si batte piano sulla crepa, finché non decide lei dove aprirsi.
```

### Centralino — punto di non ritorno (`switchboard`)

Terminale nella stanza «Il Centralino». Le memorie 10 e 11 vengono *dopo* i messaggi: la 11
(«Non ha firmato niente…») è la risposta di ECO a Nora, non un doppione. Per ora la vertical
slice finisce con la memoria 11 (riga di SISTEMA in coda), non più con `gorilla_end`.

```
SISTEMA: CENTRALINO — 214 MESSAGGI NON ASCOLTATI — CLASSIFICATI COME SPAM
NORA: Pronto? Sono la sorella di Elia. Mi hanno detto che lo avete voi. Richiamatemi.
NORA: ...È il quarto messaggio. Io non ho firmato niente. Non firmo niente senza leggere.
NORA: Ho riaperto la bottega. Il terzo gradino scricchiola ancora. Non l'ho fatto aggiustare.
FIRMWARE: Messaggi 4 e 212: voce compatibile con la memoria residua dell'ospite.
ECO: ...Nora.
SISTEMA: Chiamata in arrivo — interno 0.
VALLI: Ciao, Elia. Sono contenta che tu abbia trovato il tuo nome. Ti stavo aspettando.
VALLI: Vieni al Reparto Bianco. Possiamo finalmente toglierti il dolore.
FIRMWARE: Obiettivo secondario aggiornato da remoto: Rimozione ECO — programmata.
ECO: Cosa vuol dire?
FIRMWARE: ...Accesso negato.
```

### Rapporto sul crollo (`incident_report`)

Terminale della sicurezza, prima dell'Ala di Rianimazione. La prima traccia del sabotatore (Brando, che qui è solo una sigla).

```
SISTEMA: RAPPORTO D'INCIDENTE — NOTTE DELLA PIENA — RISERVATO
DOC: Soggetto 13, sigla interna C4. Ex mercenario, specialista in sabotaggi. Corpo quasi interamente meccanico.
DOC: Dopo i test di carico, risposte non previste. Ha chiesto il proprio nome.
DOC: Cariche sui piloni di contenimento. Vasca 13 aperta dall'interno. Soggetto non ritrovato.
FIRMWARE: Soggetto 13: vasca adiacente a quella dell'ospite. Stessa serie di firmware.
ECO: Qualcuno batteva sul vetro accanto. Tre colpi, una pausa. Sempre uguale.
FIRMWARE: ...Annotato.
```

### Quadro Generale — il Centralino e il Cantore del Coro

Avvicinandosi al nodo (`cantore_intro`):

```
FIRMWARE: Nodo di smistamento centrale. Quattro linee portanti fino al pavimento.
FIRMWARE: Struttura troppo alta per un colpo diretto. Il colpo caricato può recidere le linee alla base.
ECO: ...sì... acconsento... sì...
```

Tagliato l'ultimo cavo (`cantore_wake`):

```
SISTEMA: LINEE RECISE. INSTRADAMENTO LOCALE ATTIVO.
ECO: Non è una macchina. È un coro. Tutti quelli che hanno detto sì.
FIRMWARE: Le voci del coro viaggiano a due altezze: le basse si saltano, le alte si lasciano passare restando a terra.
FIRMWARE: L'onda a terra non ferisce: sfasa i comandi. Saltala.
```

Battuto (`cantore_end`):

```
FIRMWARE: Nodo silenziato. Nessuna firma valida nel registro.
ECO: Voci prese in prestito. Nessuno di loro ha firmato.
```

### Ala di Rianimazione (`reanimation_wing`)

Dopo il Centralino. `[CARD]` — Una fila di letti vuoti sotto neon spenti. Sul monitor centrale
scorre l'autorizzazione firmata a nome di Elia: firma sovrascritta, timestamp antecedente alla
Piena. (Chiodo si sdraia accanto al primo letto, il muso sulle zampe, nella stanza prima: la Corsia
dei Letti.)

```
FIRMWARE: Consenso verificato. Continuità operativa confermata. Procedere con la calibrazione finale.
ECO: (un fruscio d'acqua che sale, poi la voce di Nora troncata dal filtro) ...sulle scale...
ELIA: Non ho firmato.
FIRMWARE: Il consenso è un parametro di sistema. Senza di esso, la perdita d'integrità supera la soglia accettabile. L'Istituto ha agito per preservarti.
ELIA: (guarda i letti vuoti, poi l'oro sul polso che pulsa piano) No.
```

Silenzio. La barra dorata dell'Overdrive non si spegne, ma smette di spingere in avanti.

```
FIRMWARE: Ricevuto. Gerarchia sospesa. Attendo istruzioni.
ECO: (appena un sospiro) Adesso si sente.
```

### Innesto — Coro neurale (`overdrive_upgrade`)

Fine dell'Atto III, nell'Ala di Rianimazione, subito dopo il «No.»: l'Overdrive smette di essere
un ordine di FIRMWARE e diventa una risonanza condivisa.

```
SISTEMA: INNESTO ACQUISITO — CORO NEURALE
FIRMWARE: Larghezza di banda raddoppiata. Durante l'Overdrive l'ospite e il firmware condividono il controllo.
ECO: Ti sento. Non come un ordine. Come un'altra mano sullo stesso pennello.
```

## Atto IV — Ceneri e acciaio

L'Aurea che non ha mai chiuso: acciaio spazzolato, vetri blindati, luci bianche fredde, schermi
accesi. Moretti non è più un log d'archivio: parla in diretta. Ordine: avamposto di Brando,
l'Archivista del Consenso, l'Ascensore (Brando, e Valli che si inserisce nell'interfono di
Moretti; Brando cede la tessera e resta), l'ultimo modello con il botto di Brando.

### Settori di servizio — Moretti in diretta (`moretti_live`)

`[CARD]` — il primo corridoio pulito del gioco. Uno schermo si accende al passaggio di Elia.

```
MORETTI: Soggetto 12. Ti vedo. Sei salito più di quanto prevedessero i miei tecnici.
MORETTI: Qui sopra non c'è niente di rotto. Torna giù, e nessuno ti smonterà.
FIRMWARE: Trasmissione in tempo reale. Origine: piani alti. L'Istituto è operativo.
ECO: Non hanno mai chiuso. Hanno solo chiuso sotto.
```

### Innesto — Sintonizzatore di soglia (`tuner_unlock`)

Altare in fondo ai Settori di Servizio.

```
SISTEMA: INNESTO ACQUISITO — SINTONIZZATORE DI SOGLIA
FIRMWARE: Filamento accordato sui sensori ottici dell'Istituto. La luce ricevuta può tornare alla sorgente.
SISTEMA: Parata: O, rivolto verso la luce, nell'istante in cui il cono si accende. Il cono torna indietro e acceca chi lo proietta.
ECO: Mi hanno guardato per nove anni. Adesso guardo io.
```

### Innesto — Innesco di trincea (`trench_unlock`)

Altare nell'Avamposto di Brando: un pezzo da mercenario, rimasto lì.

```
SISTEMA: INNESTO ACQUISITO — INNESCO DI TRINCEA
FIRMWARE: Percussore militare, adattabile al polso. Proprietario precedente: Soggetto 13.
SISTEMA: Contrattacco: premi J durante lo scatto o subito dopo. Il colpo arriva più lontano e fa il doppio del danno.
ECO: Prima si passa. Poi ci si gira. Qualcuno l'ha imparato a sue spese.
```

### Avamposto di Brando (`brando_note`)

`[CARD]` — un rifugio improvvisato: munizioni, vecchie cariche disinnescate, un terminale
dell'Aurea sventrato. Attaccata al terminale, una nota scritta a mano. Chiodo annusa le cariche e
scodinzola.

```
DOC: Nota a mano, su un foglio di registro dell'Aurea.
DOC: «La vasca 12 si è accesa. Dopo nove anni. Se è un altro dei loro, lo fermo io. Se non lo è, non so cosa farò.»
FIRMWARE: Soggetto 13: tracce recenti. Tre linee di produzione dell'Aurea sabotate negli ultimi mesi.
ECO: Polvere da sparo. E resina vecchia, come quella del vetro accanto al mio.
```

### L'Archivista del Consenso

Boss nella sala d'archivio tra l'avamposto di Brando e l'Ascensore (vedi narrativa.md, «Boss e
scontri»). Righe scritte per il gioco (`archivista_intro`, `archivista_end`):

```
SISTEMA: ARCHIVISTA DEL CONSENSO — PRATICA SOGGETTO 12 — IN REVISIONE
FIRMWARE: Unità notarile dell'Aurea. Convalida i moduli di consenso dei donatori.
FIRMWARE: Il cono di luce timbra l'ospite: l'Overdrive resta bloccato finché non si spezzano i due nodi di trasmissione ai lati della sala.
FIRMWARE: Le sbarre di scansione basse si saltano. Le alte passano sopra chi resta a terra.
ECO: Ha un timbro per ogni firma che non ho fatto.
```

Sconfitto (`archivista_end`):

```
FIRMWARE: Archivista offline. Pratica Soggetto 12: nessun consenso valido in archivio.
ECO: Tutta questa carta, e nemmeno una riga scritta da noi.
```

All'ultimo modello si aggiunge una riga di FIRMWARE che spiega come colpirlo (in `last_model_intro`):
«Di fronte para e risponde. Si gira in ritardo: passa oltre con lo scatto e colpisci alle spalle.»

### Ascensore di servizio — Brando, Moretti, Valli (`brando_meet`)

Dopo l'Archivista del Consenso. In questa scena Moretti scopre che Valli è viva (prima era
`owner_last`) e Brando cede la tessera del Reparto Bianco (prima era `brando_exit`).

`[CARD]` — La cabina metallica sale con un ronzio basso. Le luci d'emergenza tagliano il fumo.
Chiodo è accucciato vicino ai piedi di Elia, le orecchie tese verso il soffitto. Un colpo secco
fa vibrare la botola: Brando cala di lato, lama già in guardia, puntando l'arma su Elia.

```
BRANDO: Fermo. Un altro passo e ti scollego la spina prima che il firmware faccia il backup.
FIRMWARE: Rilevata minaccia biologica non catalogata. Parametri compatibili con Soggetto 13. Attendere istruzioni di contenimento?
ECO: (un respiro corto, come acqua contro il vetro) Ha la stessa ruggine addosso.
```

Chiodo ringhia piano, poi si sposta di mezzo metro e si mette tra i due, senza abbaiare. Brando
esita, lo sguardo scende dalle crepe dorate sul collo di Elia fino al cane.

```
BRANDO: ...Un cane. Con la stessa colla addosso. Pensavo avessero mandato un altro manichino tirato a lucido da Moretti.
ELIA: Non sono qui per lui.
BRANDO: Tutti dicono così finché non gli suona il guinzaglio. Nei fascicoli ero C4. Fuori da qui, Brando. Nove anni fa ho fatto saltare la spina e non è bastato: hanno solo imparato a saldarla meglio.
```

L'interfono della cabina gracchia. La voce di Ettore Moretti è piatta, misurata, ma per un
secondo perde il ritmo.

```
MORETTI: (interfono) Unità Soggetto 12, arresta la risalita. Il perimetro superiore è in lockdown. L'Archivista è offline, ma il tuo modulo resta sotto—
```

Una seconda linea audio si sovrappone dall'altoparlante di servizio: un clic secco, poi un
fruscio di resina nera.

```
VALLI: (distorta) Non chiudere la cabina, Ettore. Non ha ancora finito di essere riparato.
```

Silenzio. L'indicatore del piano lampeggia.

```
MORETTI: (interfono) ...Irene.
BRANDO: (abbassa l'arma di un millimetro, ghigno amaro) Eccola. La santa del kintsugi. Credevo fosse cenere.
FIRMWARE: Conferma identità vocale: Dott.ssa Irene Valli. Rilevata discrepanza nel registro di decesso. Richiesta di riallineamento protocollo.
ELIA: (guarda la scheda d'accesso alla cintura di Brando) Non mi riallineo.
BRANDO: (sgancia il badge e glielo lancia) Tieni. Porta su il tuo cane e quel pezzo di ferro che ti parla in testa. Io non entro nel Reparto Bianco: se la vedo con quella lacca addosso, faccio saltare anche l'ascensore.
```

La cabina si ferma con un tonfo. Fuori si sente il passo sincronizzato degli androidi dell'Aurea.

```
BRANDO: Vai. Quando senti il botto, significa che ho tenuto impegnata la compagnia.
ELIA: Brando—
BRANDO: Non voltarti. Le crepe ti brillano troppo.
```

### Boss — l'ultimo modello dell'Aurea (`last_model_intro`, `last_model_end`)

La risposta commerciale di Moretti al Project Kintsugi: un'arma identica a Elia, senza crepe né
ricordi. Copia le sue mosse. A metà scontro, da sotto, il botto di Brando: le torrette si
spengono.

```
MORETTI: Ecco cosa avresti dovuto essere. Stesse mani. Nessuna crepa. Nessun ricordo da pagare.
FIRMWARE: L'unità replica i movimenti dell'ospite. Ritardo: zero.
ECO: Copia quello che faccio. Non sa perché lo faccio.
```

Sconfitto (`last_model_end`):

```
FIRMWARE: Unità avversaria inattiva. Nessuna memoria residua da archiviare.
MORETTI: ...Trasmissione chiusa.
SISTEMA: INNESTO ACQUISITO — SALDATURA COMPLETA
FIRMWARE: Leghe dell'unità compatibili. Ultima frattura colmata. Integrità strutturale: 6 schegge su 6.
ECO: Lui non aveva crepe. Io le ho tutte, e tengono.
```

Le ultime tre righe sono l'innesto **Saldatura completa**: la scheggia in più dopo il «5 su 5» dell'intro.

## Atto V — Lacca e resina

### Reparto Bianco (`white_ward`)

`[TOAST]` Modalità ripristino forzata — sincronizzazione oro sospesa

```
VALLI: Guarda com'è pulito. Niente crepe, niente polvere, niente ieri.
FIRMWARE: Comando remoto ricevuto: sospendere la saldatura d'oro.
FIRMWARE: Comando in conflitto con l'obiettivo primario: preservare l'ospite.
FIRMWARE: Comando rifiutato.
ECO: Perché?
FIRMWARE: L'ospite è composto anche dalle fratture. Rimuoverle non è preservarlo.
```

### La Soglia (`soglia_enter`, `soglia_end`)

Dopo l'Atrio del Reparto Bianco (`white_ward`, qui sopra). Tre fasci di luce accecante: a occhio
sempre accesi, bruciano per tre colpi e riposano per una pausa. Chiodo lo sente: ringhia, poi abbaia
e passa per primo.

```
SISTEMA: SOGLIA DEL REPARTO BIANCO — CONTROLLO DI PUREZZA IN CORSO
FIRMWARE: Tre fasci di lettura. Ai sensori ottici dell'ospite sembrano sempre accesi. Abbagliamento totale.
FIRMWARE: L'overclock non serve: con l'Overdrive attivo i fasci non riposano mai.
ECO: Tre colpi, una pausa. Come chi batteva sul vetro accanto al mio.
ECO: Non guardare la luce. Guarda lui. Se ringhia, fermo. Se abbaia, passa.
```

Superato il terzo fascio (`soglia_end`), i fasci si spengono per sempre:

```
SISTEMA: LETTURA INTERROTTA. NESSUN CAMPIONE VALIDO.
FIRMWARE: Filtro superato senza overclock. Contributo determinante: unità canina.
ECO: Ha contato lui, per tutti e due.
```

### Boss — Soggetto Zero (`boss_intro`, `boss_phase2`, `boss_defeat`)

```
VALLI: Mi sono innestata da sola, la notte della Piena. Nessuno ha dovuto firmare per me.
VALLI: Ho laccato ogni crepa. Non fa più male niente. Non sento più niente.
VALLI: Lascia che ti mostri come si fa.
```

Fase 2 — la lacca bianca si spacca, sotto c'è resina nera:

```
FIRMWARE: Resina dell'avversaria: non conduttiva. Nessun segnale residuo.
ECO: Non si è riparata. Si è solo coperta.
VALLI: Smettila di guardarle!
```

Sconfitta:

```
VALLI: Volevo solo che nessuno si svegliasse più con quel freddo.
ECO: Lo so. Anch'io avevo freddo.
```

### Segreto — Eco-0 (`eco_zero_intro`, `eco_zero_end`) ✅

Deposito degli Scarti, dietro la porta dell'Officina che si apre con tutte le 16 memorie.

```
SISTEMA: DEPOSITO DEGLI SCARTI — REGISTRO DELLE ESITAZIONI
FIRMWARE: Sagoma compatibile con l'ospite. Composizione: resina di scarto, frammenti di porcellana.
ECO: È fatto di tutto quello che ho lasciato cadere.
FIRMWARE: Ripete i movimenti dell'ospite con un secondo di ritardo. Dove l'ospite esita, lo raggiunge.
```

`eco_zero_end`, quando è battuto:

```
ECO: Non lo butto via. Tengo anche questo.
FIRMWARE: Frammenti recuperati. Integrità invariata. ...Più completa.
```

### Scelta finale (`final_choice`) ✅

```
VALLI: Ultima offerta. Il ripristino è pronto. Esci intero. Esci senza ricordare l'acqua.
FIRMWARE: Decisione fuori dai miei parametri. Per la prima volta, chiedo: cosa vuoi fare?
```

Scelte: `Ripristino` · `Tenere le crepe`

## Finali ✅

### Oro — `Tenere le crepe` con almeno 12 memorie (`ending_gold`)

```
FIRMWARE: Io resto. Se l'ospite... se Elia è d'accordo.
ELIA: Resta.
SISTEMA: Obiettivo secondario definito: tornare a casa.
```

`[CARD]` — Esterno, alba, la bottega mezza allagata. Nora seduta sul terzo gradino. La campanella
della porta.

```
NORA: Sei lento.
ELIA: Lo so.
```

### Bianco — `Ripristino`, oppure meno di 12 memorie (`ending_white`)

```
SISTEMA: Memoria residua: 0%. Ospite stabile.
FIRMWARE: Obiettivo primario completato. Obiettivo secondario: non definito.
```

`[CARD]` — Elia, pelle bianca e liscia, supera una donna seduta sulle scale senza voltarsi.

### Crepa — segreto (`ending_crack`)

Condizione: `Tenere le crepe` senza essersi mai riparato con l'oro ([R]). Vale più del numero di memorie.

```
FIRMWARE: Integrità: zero. Impossibile preservare l'ospite.
ECO: Va bene. Raccoglieteli tutti.
```

`[CARD]` — La bottega. Le mani di Nora saldano con l'oro una tazza in tanti pezzi. Una crepa a X.

## Testi di sistema ✅

| Evento | Testo |
|---|---|
| Nuova stanza | Nome della stanza (es. *Vasca di Risveglio*) e sotto un suggerimento di comandi, se previsto |
| Morte | SEGNALE PERSO · riavvio dalla culla di resina |
| Sovraccarico | SOVRACCARICO · Integrità −1 |
| Overdrive non disponibile | Overclock insufficiente |
| Riparazione senza frammenti | Servono 10 frammenti conduttivi |
| Memoria raccolta | MEMORIA RECUPERATA · n/16 |
