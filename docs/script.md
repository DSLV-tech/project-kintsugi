# Project Kintsugi — Script dei testi

Testi del gioco, in ordine di apparizione. Personaggi e regole di scrittura in
[narrativa.md](narrativa.md).

**Convenzioni**

- `SPEAKER: testo` è una riga del box di dialogo. Speaker: `FIRMWARE`, `ECO`, `DOC` (cartelle
  e note a mano), `SISTEMA` (scritte neutre), `VALLI` (dal vivo; `VOCE` nelle registrazioni, etichetta «VOCE REGISTRATA»), `NORA` (messaggi
  vocali; al Centralino l'etichetta è `MESSAGGIO`, perché il nome lo dice ECO), `ELIA` (muto negli Atti I e II; dall'Ala di Rianimazione poche battute brevi, solo nei momenti che contano), `MORETTI` (Ettore Moretti, il capo dell'Aurea, nelle
  scene dal suo ufficio e, nell'Atto IV, in diretta sugli schermi, poi di persona), `BRANDO` (`C4` finché non dice il suo nome), `SICUREZZA` (i suoi addetti).
- `[CARD]` è una schermata illustrata a tutto schermo (vedi le immagini di copertina e intro).
- `[TOAST]` è il messaggio breve al centro dello schermo.
- Gli **ID** tra parentesi sono le chiavi di `RoomsData.DIALOGUES`. Le righe marcate ✅ sono già
  nel gioco.

---

## Copertina e schermata del titolo ✅

- Titolo: **PROJECT KINTSUGI**
- Sotto il titolo, a schermo: *Istituto Ricostruttivo Aurea · Ala di Risveglio*. Il motto
  (*Riparare la frattura rendendola visibile.*) resta nei documenti: a schermo l'autore non lo vuole.
- Menu: `Riattiva` · `Continua` · `Opzioni` · `Crediti` · `Spegni` (con un file danneggiato: `Continua: salvataggio illeggibile`, spento)
- Accanto a `Continua`, in piccolo: il nome della stanza dell'ultima culla. Accanto a `Riattiva`, se c'è già un salvataggio, alla prima pressione: `I progressi andranno persi. Conferma?`
- Riga in basso a schermata ferma per 20 secondi: `ECO: ...c'è qualcuno?`

## Atto I — Risveglio

### Intro (`intro`) ✅

`[CARD]` — Su nero il monitor cardiaco della Vasca 12 (`VASCA 12 · MONITOR OSPITE`, `BPM ---`),
linea piatta (`RITMO ASSENTE`); poi i battiti (`RITMO RILEVATO`), e a ognuno le vene d'oro di Elia
si accendono nel nero. Al terzo lo schermo si accende su di lui, dalla mano al viso, e in alto il
firmware si avvia. Quando parla ECO, primissimo piano:

```
SYSTEM REBOOTING...
RESINA CONDUTTIVA ......... OK
POMPA CARDIACA ............ AVVIATA
NEURAL LINK ............... ACTIVE
...c'è qualcuno?                      (ECO, in ambra, grande sotto il viso; poi si torna al log)
SEGNALE ESTRANEO .......... FILTRATO
FIRMWARE .................. OPERATIVO
```

Stacco sull'illustrazione intera, e in basso: **VASCA 12 · OSPITE RIATTIVATO**. La stanza si spegne,
l'oro per ultimo. In basso a destra, sempre: `[E] Salta`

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

### Primo colpo a segno da ferito (`open_cracks`) ✅

```
FIRMWARE: Fratture aperte: il segnale incontra meno resistenza. Ogni colpo a segno carica più overclock.
ECO: Dalle crepe passa di più. Lo sento nelle mani.
FIRMWARE: Rischio di perdita dell'ospite in aumento. Saldatura consigliata.
ECO: Non ancora.
```

### Culla di resina, primo riposo (`first_cradle`) ✅

```
FIRMWARE: Resina assorbita. Integrità ripristinata. Punto di riattivazione registrato.
ECO: Odora di colla calda. Di bottega.
```

### Seconda culla: la rete delle culle (`cradle_network`) ✅

```
FIRMWARE: Seconda culla registrata. Le vasche condividono la stessa resina: l'ospite può essere sciolto qui e ricomposto là.
ECO: E chi si rialza sono ancora io?
FIRMWARE: Perdita stimata per trasferimento: trascurabile.
ECO: Trascurabile per chi?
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

### Condotti — il segno di C4 (`c4_mark`) ✅

Entrando nei Condotti. Inciso sul muro: tre graffi, uno spazio, tre graffi. Lo stesso segno torna
nella Galleria dei Serbatoi, nel Varco e nel Montacarichi della Direzione, senza più commenti.

```
ECO: Tre graffi sul muro, poi uno spazio. Poi di nuovo tre.
FIRMWARE: Incisione da lama militare. Età: nove anni. Motivo: sconosciuto.
ECO: Qualcuno contava. O chiamava.
```

### Sala di Contenimento — prima registrazione (`voce_1`) ✅

Entrando. È Valli, ma l'etichetta dice solo «VOCE REGISTRATA»: il suo nome arriva con la telefonata al
Centralino. Le tre registrazioni sono lei che parla alla vasca di Elia, prima di trovare il coraggio di svegliarlo.

```
VOCE: Buongiorno, Dodici. Oggi il battito è rimasto quasi un minuto.
VOCE: Non avere fretta. Qui fuori fa ancora freddo.
FIRMWARE: Voce associata a personale deceduto. Data del file: quattro mesi fa.
ECO: I morti non dicono buongiorno.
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
| 9 | Serra dei Tessuti | Un litigio. Volevo andarmene. Lei ha rotto la tazza per sbaglio, dopo. | Correlazione: oggetto del litigio = oggetto recuperato. Riparazione: mai completata. |
| 10 | Centralino | La sua voce al telefono è più bassa di come la ricordo. | Nove anni. Le voci cambiano. |
| 11 | Centralino | Non ha firmato niente. Lei non firma mai niente senza leggere. | Consenso falsificato. Registrato. |
| 12 | Ala di Rianimazione | Gli altri letti hanno ancora i nomi scritti a pennarello. Li leggo tutti. | Nomi rimossi dai registri. Conservati in memoria locale. |
| 13 | Ala di Rianimazione | Mi ha regalato la tazza il giorno che ho aperto la bottega con lei. Era già incrinata. Lo ha fatto apposta. | ... |
| 14 | Ascensore di servizio | Avevo paura di uscire. Anche prima. | Paura: invariata. Procedere comunque. |
| 15 | Reparto Bianco | Qui niente ha crepe. Non c'è niente da riparare. Non c'è niente. | Ambiente ostile. Preferenza dell'ospite: oro. |
| 16 | Sala Operatoria | Voglio tornare a casa. Non come prima. Come adesso. | Destinazione: condivisa. |

## Atto II — Le crepe

### Serbatoi della Piena, ingresso (`flood_enter`) ✅

A metà, l'ufficio di Moretti a tutto schermo (`owner_office`), fermo, senza lo sfarfallio del guasto:
la sicurezza lo avvisa, e lui manda giù i cani e gli androidi.

```
FIRMWARE: Livello idrico in aumento. Rischio di cortocircuito della resina.
ECO: Conosco quest'acqua.
FIRMWARE: Impossibile. Prima visita registrata.
ECO: Non qui. È la stessa acqua.
SISTEMA: Un ufficio, in alto. Su un monitor, piccolo e sgranato, un uomo con le crepe d'oro.
SICUREZZA: Signore, movimento nel vecchio Istituto. Ala di Risveglio.
MORETTI: Vecchi droidi, terminali che si riaccendono. Succede da nove anni.
SICUREZZA: Questo cammina da solo. E sceglie le porte.
MORETTI: Ingrandisci. ...Vasca 12. Stessa sezione della 13, stessa resina.
MORETTI: Mandate giù qualcosa di nuovo. Voglio vedere cosa sa fare.
```

### Vasca di Decantazione — seconda registrazione (`voce_2`) ✅

Entrando.

```
VOCE: Ho acceso la pompa e l'ho spenta. È la terza volta. Scusami, Dodici.
VOCE: Se ti sveglio, la prima cosa che senti è l'acqua. Non so ancora come togliertela.
ECO: C'era qualcuno, dall'altra parte del vetro.
```

### Il cane (`dog_meet`)

Atto II, prima dei cani da traccia: sulla riva asciutta dello Sfioratore, davanti al suo vecchio
canile di laboratorio con la porta divelta e la catena spezzata, siede un prototipo canino con crepe
saldate come quelle di Elia. Non attacca. Quando Elia riparte, lo segue.

```
FIRMWARE: Unità canina, serie prototipo. Trattamento Kintsugi completo. Antecedente all'ospite.
FIRMWARE: Firmware compatibile. Segnale residuo presente.
SISTEMA: Targhetta sul canile, a pennarello: «Chiodo. Non si stacca.»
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
ECO: Il pezzo dell'acqua si può togliere?
FIRMWARE: Rimozione selettiva non disponibile.
ECO: Peccato.
```

### Serra dei Tessuti — ingresso (`serra_enter`)

```
FIRMWARE: Umidità relativa: 96%. Impianto di coltura ancora attivo. Crescita non sorvegliata da nove anni.
ECO: Odora di terra bagnata. Di vasi sul davanzale.
```

### Laboratorio delle Colture — terza registrazione (`voce_3`) ✅

Entrando. Smentisce la «Crescita non sorvegliata» di `serra_enter`, e l'ultima riga risponde al
«...c'è qualcuno?» dell'intro.

```
VOCE: Le piante le annaffio io. Sono le uniche che non mi chiedono chi erano.
VOCE: Tu me lo chiederai. Vorrei una risposta che non faccia male.
FIRMWARE: Correzione: impianto di coltura sorvegliato. Ultima annaffiatura: ieri.
ECO: ...c'è qualcuno.
```

## Atto III — Punto di non ritorno

### Centralino — ingresso (`centralino_enter`)

Nella Dorsale dei Cavi, appena oltre il cancello del Recinto.

```
FIRMWARE: Sezione comunicazioni. Linee esterne in sola ricezione da nove anni. Nessuno ha mai risposto.
ECO: Da qualche parte suona un telefono. Non smette.
```

### Strumento — Osteotomo (`chisel_unlock`)

Sulla scrivania di Valli, nel suo studio al Centralino (prima del centralino vero e proprio). A schermo la
stanza si chiama «Studio I.V.»: il nome arriva con la telefonata.

```
SISTEMA: STRUMENTO ACQUISITO — OSTEOTOMO
FIRMWARE: Strumento chirurgico per il taglio dell'osso. Proprietaria registrata: I.V.
SISTEMA: Osteotomo: tieni premuto J per caricare, lascia per un colpo forte. Apre i muri con le crepe d'oro.
ECO: Uno scalpello. Si batte piano sulla crepa, finché non decide lei dove aprirsi.
```

### Centralino — punto di non ritorno (`switchboard`)

Terminale nella stanza «Il Centralino». L'uscita resta chiusa finché non lo si ascolta. Le memorie 10 e 11 vengono *dopo* i messaggi (la 10 nel gioco compare solo allora): la 11
(«Non ha firmato niente…») è la risposta di ECO a Nora, non un doppione. Per ora la vertical
slice finisce con la memoria 11 (riga di SISTEMA in coda), non più con `gorilla_end`.

```
SISTEMA: CENTRALINO — 214 MESSAGGI NON ASCOLTATI — CLASSIFICATI COME SPAM
MESSAGGIO: Pronto? Sono la sorella di Elia. Mi hanno detto che lo avete voi. Richiamatemi.
MESSAGGIO: ...È il quarto messaggio. Io non ho firmato niente. Non firmo niente senza leggere.
MESSAGGIO: Dicono che la chiusa ha ceduto da sola. Io quella notte ho sentito tre botti. Poi l'acqua.
MESSAGGIO: Ho riaperto la bottega. Il terzo gradino scricchiola ancora. Non l'ho fatto aggiustare.
FIRMWARE: Messaggi 4 e 212: voce compatibile con la memoria residua dell'ospite.
ECO: ...Nora.
SISTEMA: Chiamata in arrivo — interno 0.
VALLI: Ciao, Elia. Sono contenta che tu abbia trovato il tuo nome. Ti stavo aspettando.
VALLI: Vieni al Reparto Bianco. Possiamo finalmente toglierti il dolore.
FIRMWARE: Obiettivo secondario aggiornato da remoto: Rimozione ECO — programmata.
ECO: Cosa vuol dire?
FIRMWARE: ...Accesso negato.
```

### Centralino — la porta chiusa (`switchboard_wait`)

Una volta sola, a chi arriva alla porta in alto senza aver ascoltato il terminale. Riprende il telefono di `centralino_enter`.

```
FIRMWARE: Uscita bloccata. Messaggi in attesa di ascolto.
ECO: Il telefono. Suona ancora.
```

### Rapporto sul crollo (`incident_report`)

Terminale della sicurezza, prima dell'Ala di Rianimazione. La prima traccia del sabotatore (Brando, che qui è solo una sigla).

```
SISTEMA: RAPPORTO D'INCIDENTE — UNDICESIMA NOTTE DELLA PIENA — RISERVATO
DOC: Soggetto 13, sigla interna C4. Ex mercenario. Deceduto la prima notte, durante un incarico per la Direzione. Incarico: omissis.
DOC: Dopo i test di carico, risposte non previste. Ha chiesto il proprio nome.
DOC: Cariche sui piloni. Vasca 13 aperta dall'interno. Soggetto non ritrovato. Vasca 12 data per persa.
FIRMWARE: Soggetto 13: vasca adiacente a quella dell'ospite. Stessa serie di firmware.
ECO: Qualcuno batteva sul vetro accanto. Tre colpi, una pausa. Ogni notte.
ECO: Volevo rispondere. Non avevo ancora le mani.
FIRMWARE: ...Annotato.
```

### Varco di Sicurezza — messaggio 19 (`nora_1`) ✅

I quattro messaggi `nora_*` suonano al primo riposo nella culla della stanza, e solo dopo aver ascoltato il
Centralino (`switchboard`). Qui FIRMWARE cede perché ECO insiste; dopo il «No.» li fa sentire di sua iniziativa.

```
ECO: Ce n'erano altri, di messaggi.
FIRMWARE: Duecentodieci. Archiviati come spam.
ECO: Uno.
FIRMWARE: ...Accesso consentito. Messaggio 19.
NORA: Oggi è passato uno a chiedere di te. Gli ho detto che eri in ritardo.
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
SISTEMA: AUTORIZZAZIONE AL TRATTAMENTO — SOGGETTO 12 — FIRMATA DUE GIORNI PRIMA DELLA PIENA
FIRMWARE: Consenso verificato. Continuità operativa confermata. Procedere con la calibrazione finale.
ECO: ...sulle scale...
ELIA: Non ho firmato.
FIRMWARE: Il consenso è un parametro di sistema. Senza, la perdita d'integrità supera la soglia. L'Istituto ha agito per preservarti.
ELIA: No.
FIRMWARE: Ricevuto. Gerarchia sospesa. Attendo istruzioni.
ECO: Adesso si sente.
FIRMWARE: Discrepanza rilevata: alla data della firma, l'ospite era vivo.
FIRMWARE: Firma del familiare e firma dell'ospite: stessa mano.
ELIA: Di chi?
FIRMWARE: Originale conservato nel Reparto Bianco.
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
FIRMWARE: Domanda in sospeso dal Centralino: «Cosa vuol dire?». Risposta: cancellare ECO.
ECO: Lo sapevi.
FIRMWARE: Sì. La procedura è ferma. Non è annullata.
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
MORETTI: Soggetto 12. Sei salito più di quanto prevedessero i miei tecnici.
MORETTI: Qui sopra non c'è niente di rotto. Quello che si rompe, lo sostituisco.
MORETTI: Torna giù, e nessuno ti smonterà.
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

A schermo la stanza si chiama «Avamposto»: il nome lo dice lui, nell'Ascensore.

`[CARD]` — un rifugio improvvisato: munizioni, vecchie cariche disinnescate, un terminale
dell'Aurea sventrato. Attaccata al terminale, una nota scritta a mano. Chiodo annusa le cariche e
scodinzola.

```
DOC: Nota a mano, su un foglio di registro dell'Aurea. In cima tre tacche, poi uno spazio.
DOC: «La vasca 12 si è accesa. L'avevo data per morta. L'ho lasciata lì sotto, quando ho fatto saltare tutto.»
DOC: «Se è un altro dei loro, lo fermo io. Se è lui, non so come guardarlo in faccia.»
FIRMWARE: Soggetto 13: tracce recenti. Tre linee di produzione dell'Aurea sabotate negli ultimi mesi.
ECO: Polvere da sparo. E resina vecchia, come quella del vetro accanto al mio.
```

### Avamposto — messaggio 88 (`nora_2`) ✅

Il litigio della memoria 9, visto da Nora.

```
FIRMWARE: Messaggio 88. Non richiesto. Riproduzione comunque.
NORA: Quel pomeriggio ti ho detto: allora vattene. Intendevo dalla bottega. Non così.
ECO: Avevo già il giubbotto addosso.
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

### Ascensore di servizio — Brando, Moretti, Valli (`brando_meet`) ✅

Brando è in scena, in piedi davanti a Elia. Chiodo si mette tra i due senza abbaiare. Alla fine
Brando se ne va verso la Sala di Collaudo e non si vede più fino all'ufficio di Moretti.

```
C4: Fermo. Un altro passo e ti stacco la spina, prima che il firmware faccia il backup.
FIRMWARE: Minaccia non catalogata. Parametri compatibili: Soggetto 13. Richiesta istruzioni.
ECO: Ha la stessa ruggine addosso.
C4: ...Un cane. Con la stessa colla addosso. Se non ti morde, qualcosa di tuo è rimasto.
C4: Da che vasca vieni?
ELIA: Dodici.
C4: ...Undici notti ho battuto su quel vetro. Non ha mai risposto nessuno.
ECO: Io sentivo. Diglielo.
C4: Nei fascicoli ero C4. Fuori da qui, Brando.
MORETTI: Soggetto 12, arresta la risalita. L'Archivista è offline, ma il tuo modulo è valido. Porta la mia—
VALLI: Non chiudere la cabina, Ettore. Non ha ancora finito di essere riparato.
MORETTI: ...Irene.
BRANDO: La santa del kintsugi. Credevo fosse cenere.
FIRMWARE: Identità vocale confermata: Dott.ssa Irene Valli. Registro dei decessi: errato. Riallineamento richiesto.
ELIA: Non mi riallineo.
BRANDO: Tieni il badge del Reparto Bianco. Io lì non entro. Il mio nome me l'ha detto lei: non so se ringraziarla o spararle.
BRANDO: Quando senti il botto, vuol dire che ho tenuto occupata la compagnia.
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
MORETTI: Regge. Con tutte quelle crepe, regge.
MORETTI: Cambio di programma: quello lo voglio io. ...Trasmissione chiusa.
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
FIRMWARE: Comando remoto ricevuto: eseguire Rimozione ECO.
FIRMWARE: Comando in conflitto con l'obiettivo primario: preservare l'ospite.
FIRMWARE: Comando rifiutato.
ECO: Perché?
FIRMWARE: L'ospite è composto anche dalle fratture. Rimuoverle non è preservarlo.
FIRMWARE: L'oro lo spegne la sala. ECO resta.
```

### Atrio del Reparto Bianco — messaggio 160 (`nora_3`) ✅

```
FIRMWARE: Messaggio 160. La sala chiede silenzio. Richiesta rifiutata.
NORA: Non ho più niente da chiedere. Volevo dirti che oggi c'era il sole sul bancone.
ECO: Quello basso.
```

### La Soglia (`soglia_enter`, `soglia_end`)

Dopo l'Atrio del Reparto Bianco (`white_ward`, qui sopra). Tre fasci di luce accecante: a occhio
sempre accesi, bruciano per tre colpi e riposano per una pausa. Chiodo lo sente: ringhia, poi abbaia
e passa per primo.

```
SISTEMA: SOGLIA DEL REPARTO BIANCO — CONTROLLO DI PUREZZA IN CORSO
FIRMWARE: Tre fasci di lettura. Ai sensori ottici dell'ospite sembrano sempre accesi. Abbagliamento totale.
FIRMWARE: L'overclock non serve: con l'Overdrive attivo i fasci non riposano mai.
ECO: Tre colpi, una pausa. Come Brando, sul vetro.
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
VALLI: Ti ho svegliato io, Elia. Ci ho messo nove anni a trovare il coraggio.
VALLI: Io mi sono innestata da sola, l'ultima notte della Piena. Nessuno ha dovuto firmare per me.
VALLI: Ho laccato ogni crepa. Non fa più male niente. Non sento più niente.
VALLI: Lascia che ti mostri come si fa.
```

Fase 2 — la lacca bianca si spacca, sotto c'è resina nera:

```
FIRMWARE: Resina dell'avversaria: non conduttiva. Nessun segnale residuo.
ECO: Non si è riparata. Si è solo coperta.
VALLI: Smettila di guardarle!
```

Sconfitta, resta in ginocchio:

```
VALLI: Volevo solo che nessuno si svegliasse più con quel freddo.
ECO: Lo so. Anch'io avevo freddo.
VALLI: Avvicinati. C'è una cosa che non ho mai scritto in cartella.
```

### Sala Operatoria — la verità di Valli (`valli_truth`) ✅

`[E] Ascolta Valli`. Alla fine si apre la porta a sinistra, verso il Montacarichi della Direzione.

```
VALLI: La tua firma era pronta due giorni prima dell'acqua. L'ho vista. Ho operato lo stesso.
ELIA: Di chi è?
VALLI: Di Ettore. Tutte. Gli serviva un quartiere vuoto e una corsia piena.
VALLI: Fu il mio primo paziente. Gli saldai il cuore con l'oro. Si vergognò della crepa.
VALLI: Da allora non si ripara più: si sostituisce. Una versione dopo l'altra.
VALLI: Ma il cuore se lo porta dietro. Cerca l'oro. È l'unica cosa sua che gli è rimasta.
FIRMWARE: Montacarichi della Direzione: sbloccato.
ECO: Non ha chiesto scusa. Però ha aperto la porta.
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

### Montacarichi della Direzione — Brando alla radio (`brando_radio`) ✅

Fuori dal Reparto Bianco: l'oro torna sull'HUD. Ultima culla del gioco, e il segno di Brando sul muro.

```
BRANDO: Ragazzo, mi senti? La compagnia è a terra. Quasi tutta.
BRANDO: Ho messo una carica sotto l'ufficio di Moretti. Quando sei fuori, la faccio saltare.
ELIA: E tu?
BRANDO: Qualcuno deve tenere premuto.
BRANDO: Senti. C'è una cosa che devi sapere. La prima notte, alla chiusa, io—
FIRMWARE: Segnale interrotto. Origine del disturbo: piani alti.
ECO: Tre botti, poi l'acqua. Lo diceva Nora.
```

### Ultima culla — messaggio 214 (`nora_4`) ✅

Prepara il «Sei lento.» / «Lo so.» del finale Oro.

```
FIRMWARE: Messaggio 214. Ricevuto ieri. Non è spam.
NORA: A fine mese staccano la linea. Se devi dirmi qualcosa, sbrigati. Per una volta.
ECO: Arrivo.
```

### Ultima culla: mancano dei pezzi (`missing_pieces`) ✅

Subito dopo il messaggio 214, nello stesso riposo, solo se con le memorie trovate fin lì `Tenere le crepe`
porterebbe al finale Bianco. Non si dice quante ne mancano.

```
ECO: Mancano dei pezzi. Li sento, giù.
FIRMWARE: Le culle sono collegate. Tornare indietro è ancora possibile.
```

### Boss finale — Ettore Moretti (`moretti_intro`, `moretti_form2`, `moretti_form3`, `moretti_answer`, `moretti_end`) ✅

Ufficio di Moretti, vetrata sulla città allagata. Tre corpi, tre barre: *Ettore Moretti*,
*Moretti, modello successivo*, *Moretti, tutte le versioni*.

```
MORETTI: Soggetto 12. Anzi, Elia. Con un nome vali di più.
MORETTI: Ogni mia versione dura meno della precedente. Tu sei tutto crepe e non cedi. Voglio quella voce che hai dentro.
ELIA: Hai firmato tu.
MORETTI: Ho firmato per tutti. È quello che fa un presidente.
FIRMWARE: Nessun battito rilevato. Non è un corpo. È un aggiornamento.
FIRMWARE: La lama va dritta: saltala, o attraversala con lo scatto. Dove indica, gli schermi scaricano corrente: spostati.
```

Battuto l'uomo (`moretti_form2`): la pelle si strappa, sotto c'è il telaio.

```
MORETTI: Questa versione è esaurita. Passiamo alla successiva.
ECO: Sotto la faccia ce n'era un'altra. Non è sua nemmeno quella.
FIRMWARE: Modello da combattimento. Dove atterra manda un'onda sul pavimento: saltala. Poi la lama resta piantata.
MORETTI: Chiedi al tuo amico chi ha aperto la chiusa del quartiere basso. Chiedigli quanto l'ho pagato.
```

Battuto il modello (`moretti_form3`): Brando è sulla porta, chino sulla carica. Alla seconda riga le crepe
di Elia si spengono, alla quarta si riaccendono; quando Brando confessa la musica tace e l'inquadratura va su
di lui.

```
MORETTI: Versione successiva. Successiva. Successiva.
MORETTI: Firmware Aurea, protocollo del proprietario: consegna la memoria residua.
FIRMWARE: Accesso negato.
MORETTI: Ti ho costruito io.
FIRMWARE: ...Annotato.
BRANDO: È vero, ragazzo. La chiusa l'ho aperta io. Mi avevano detto che il quartiere era vuoto.
BRANDO: Poi ho battuto undici notti su un vetro, e dietro c'eri tu.
```

**Scena giocata** (`scripts/entities/answer.gd`): niente riquadri, niente indicatori, silenzio. Elia è in
ginocchio e il giocatore può solo battere: tre pressioni qualsiasi di attacco, salto o interagisci, senza
tempo. Se nessuno batte, dopo 4 s `[TOAST]` ECO · Adesso le mani le hai. Dopo 8 s compare `[{attack}] Batti`.
Poi la pausa della Soglia, e Brando batte tre colpi a sua volta.

Dopo (`moretti_answer`), poi tutte le versioni scartate, insieme:

```
BRANDO: ...Eri sveglio.
ECO: Tre colpi, una pausa. Anche lui fa così, guardalo. Nella pausa si apre l'oro.
```

A metà della terza barra, `[TOAST]` La carica di Brando: tre colpi

Battuto (`moretti_end`):

```
MORETTI: Ho firmato tante volte. ...Com'era, il mio nome?
VALLI: Ettore. Ti chiami Ettore.
MORETTI: Irene. Ho freddo.
FIRMWARE: Attività cessata. Nel petto, una saldatura d'oro. Ha nove anni più di tutto il resto. Integra.
ECO: Ha buttato ogni pezzo che si rompeva. Alla fine era rimasto solo quello.
BRANDO: La carica è pronta. Andate. Io tengo premuto.
ELIA: No.
BRANDO: Quella notte, l'acqua—
ELIA: Giù ci sono tornato io. Vieni via.
SISTEMA: Brando stacca il filo dal detonatore. Ci mette molto.
```

### Scelta finale (`final_choice`) ✅

`[E] Rispondi all'interfono`, sulla scrivania di Moretti.

```
SISTEMA: INTERFONO — INTERNO 0
VALLI: Il ripristino è pronto. Stavolta te lo chiedo. Esci intero. Esci senza ricordare l'acqua.
VALLI: Perdi anche le scale. E chi ti chiamava. Stavolta te lo dico prima.
ECO: Se non so chi è, non le devo delle scuse.
FIRMWARE: Decisione fuori dai parametri. Per la prima volta, una domanda: cosa vuoi fare?
```

Scelte: `Ripristino` · `Tenere le crepe`

## Finali ✅

### Il passato (`past`)

Dopo la scelta, prima delle battute di ogni finale: sei quadri, una riga di ECO sotto ciascuno. Nell'Oro
le schegge si saldano, nel Bianco le persone svaniscono e poi i colori, nella Crepa i pezzi restano
staccati e cadono.

```
ECO: Me l'hai regalata già rotta. «Così hai qualcosa da fare.»
ECO: Due giorni prima dell'acqua, le nostre firme c'erano già.
ECO: Gli avevano detto che non ci abitava nessuno.
ECO: Ero già in salvo. Sono tornato giù per una tazza.
ECO: Undici notti. Tre colpi, una pausa. Io sentivo.
ECO: Scapparono tutti. Lei rimase, con la mano sul vetro.
```

1. La bottega nuova: Nora porge a Elia una tazza crepata. 2. Moretti firma i consensi falsi, Valli capisce
e tace. 3. Brando ha fatto saltare la chiusa e vede le finestre accese. 4. Elia torna giù per la tazza,
Nora grida dalle scale. 5. Le vasche 13 e 12: Brando batte sul vetro. 6. Il crollo: tutti scappano,
Valli resta alla vasca di Elia, Chiodo è fuori dalle gabbie.

### Oro — `Tenere le crepe` con almeno 12 memorie (`ending_gold`)

```
FIRMWARE: Segnale ECO: non rilevato.
ELIA: Sono io.
FIRMWARE: ...Annotato.
FIRMWARE: Io resto. Se l'ospite... se Elia è d'accordo.
ELIA: Resta.
VALLI: Ho una lista di nomi e una linea che funziona. Comincio dal primo messaggio.
BRANDO: Io un posto dove tornare non ce l'ho.
ELIA: Il terzo gradino scricchiola. Saltalo.
SISTEMA: Obiettivo secondario ridefinito: tornare a casa.
```

`[CARD]` — La chiusa rotta, alba. Chiodo ed Elia vanno verso le case, Brando si è fermato a guardarla.

```
BRANDO: È qui che l'ho aperta.
ELIA: Lo so. Cammina.
```

`[CARD]` — La bottega riaperta, alba. L'acqua si è ritirata da anni: resta il segno sui muri. Nora seduta sul
terzo gradino, Elia davanti a lei, Brando fermo fuori dalla porta.

```
NORA: Sei lento.
ELIA: Lo so.
```

### Bianco — `Ripristino`, oppure meno di 12 memorie (`ending_white`)

Se Elia ha scelto `Tenere le crepe` ma ha meno di 12 memorie, prima si dice perché non basta
(`ending_faded`):

```
FIRMWARE: Memoria residua insufficiente. Mancano troppi pezzi: le saldature non tengono.
ECO: ...chi era, che mi chiamava dalle scale?
VALLI: Va bene così. Non sentirai niente.
```

Poi, in ogni caso:

```
SISTEMA: Memoria residua: 0%. Ospite stabile.
FIRMWARE: Obiettivo primario completato. Obiettivo secondario: completato.
```

`[CARD]` — Reparto Bianco. Brando batte sul vetro, Elia guarda davanti a sé.

```
BRANDO: Ragazzo. Tre colpi, dai. ...Rispondi.
```

`[CARD]` — La bottega, mattina bianca. Elia esce dalla porta senza voltarsi, Nora lo chiama dalle scale.

```
NORA: Elia?
SISTEMA: Voce non in archivio. Proseguire.
```

### Crepa — segreto (`ending_crack`)

Condizione: `Tenere le crepe` senza essersi mai riparato con l'oro ([R]). Vale più del numero di memorie.
È Brando a portare i pezzi a Nora.

```
FIRMWARE: Integrità: zero. Impossibile preservare l'ospite.
ECO: Va bene. Raccoglieteli tutti.
BRANDO: Tutti. So a chi portarli.
```

`[CARD]` — La bottega, notte di pioggia. Brando porta i pezzi avvolti nella giacca di Elia, Nora la riconosce.

```
BRANDO: Non ne manca nessuno. Li ho contati.
```

`[CARD]` — Nora sola al banco, la tazza intera fra le mani, una saldatura d'oro a X. Sullo sgabello la giacca.

```
NORA: ...Così ho qualcosa da fare.
```

È la risposta alla prima riga del passato («Così hai qualcosa da fare»).

## Testi di sistema ✅

| Evento | Testo |
|---|---|
| Nuova stanza | Nome della stanza (es. *Vasca di Risveglio*) e sotto un suggerimento di comandi, se previsto |
| Morte | SEGNALE PERSO · riavvio dalla culla di resina |
| Sovraccarico | SOVRACCARICO · Integrità −1 |
| Overdrive non disponibile | Overclock insufficiente |
| Riparazione senza frammenti | Servono 10 frammenti conduttivi |
| Memoria raccolta | MEMORIA RECUPERATA · n/16 |
