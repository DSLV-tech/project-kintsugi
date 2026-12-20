# Project Kintsugi — Script dei testi

Testi del gioco, in ordine di apparizione. Personaggi e regole di scrittura in
[narrativa.md](narrativa.md).

**Convenzioni**

- `SPEAKER: testo` è una riga del box di dialogo. Speaker: `FIRMWARE`, `ECO`, `DOC` (cartelle
  e note a mano), `SISTEMA` (scritte neutre), `VALLI` (registrazioni e voce), `NORA` (messaggi
  vocali), `ELIA` (parla tre volte in tutto il gioco), `PROPRIETARIO` (il capo dell'Aurea, nelle
  scene dal suo ufficio), `SICUREZZA` (i suoi addetti).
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
SISTEMA: Fine della vertical slice di Project Kintsugi. Grazie per aver giocato.
```

### Ufficio dell'Aurea — la sicurezza avvisa (`owner_watch`)

Dopo l'Archivio, prima dei Serbatoi. `[CARD]` — Un ufficio in alto sopra la città allagata. Una
parete di monitor a tubo catodico; su uno, piccolo e sgranato, Elia davanti al terminale.

```
SICUREZZA: Signore, movimento nel vecchio Istituto. Ala di Risveglio.
PROPRIETARIO: Droidi. Terminali che si riaccendono. Succede da nove anni.
SICUREZZA: Questo cammina da solo. E ha appena letto un fascicolo.
PROPRIETARIO: Ingrandisci. ...Vasca 12.
PROPRIETARIO: Stessa sezione della 11. Stessa resina, stesso firmware.
PROPRIETARIO: Mandate giù qualcosa di nuovo. Voglio vedere cosa sa fare.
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
| 10 | Ala di Rianimazione | Gli altri letti hanno ancora i nomi scritti a pennarello. Li leggo tutti. | Nomi rimossi dai registri. Conservati in memoria locale. |
| 11 | Ala di Rianimazione | Mi ha regalato la tazza il giorno che ho aperto la bottega con lei. Era già incrinata. Lo ha fatto apposta. | ... |
| 12 | Centralino | La sua voce al telefono è più bassa di come la ricordo. | Nove anni. Le voci cambiano. |
| 13 | Centralino | Non ha firmato niente. Lei non firma mai niente senza leggere. | Consenso falsificato. Registrato. |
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

Atto II, prima dei cani da traccia: in un canile di laboratorio allagato, un vecchio prototipo
canino con crepe saldate come quelle di Elia. Non attacca. Quando Elia riparte, lo segue.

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
```

Dopo la sconfitta, `[CARD]` — l'ufficio, il monitor spento a scatti.

```
PROPRIETARIO: Due minuti e quaranta. La 11 ci metteva meno.
PROPRIETARIO: Mandate il modello successivo.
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

### Recinto — il gorilla Kintsugi (`gorilla_intro`, `gorilla_end`)

Proposta, già nel gioco. `gorilla_intro` quando Elia si avvicina:

```
FIRMWARE: Soggetto primate, prototipo P-3. Fratture saldate in oro: stessa tecnica dell'ospite.
ECO: Ha le crepe come le mie.
FIRMWARE: Il soggetto non riconosce l'ospite. Le saldature respingono i colpi.
FIRMWARE: Punto debole: a terra, dopo l'impatto. La resina lo terrebbe fermo.
```

`gorilla_end` quando è battuto (poi esce dal cancello; per ora qui finisce la vertical slice):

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

### Centralino — midpoint (`switchboard`)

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

Terminale della sicurezza, prima dell'Ala di Rianimazione. La prima traccia del sabotatore.

```
SISTEMA: RAPPORTO D'INCIDENTE — NOTTE DELLA PIENA — RISERVATO
DOC: Soggetto 11. Ex mercenario, specialista in sabotaggi. Corpo quasi interamente meccanico.
DOC: Dopo i test di carico, risposte non previste. Ha chiesto il proprio nome.
DOC: Cariche sui piloni di contenimento. Vasca 11 aperta dall'interno. Soggetto non ritrovato.
FIRMWARE: Soggetto 11: stessa sezione dell'ospite. Stessa serie di firmware.
ECO: Qualcuno batteva sul vetro accanto. Tre colpi, una pausa. Sempre uguale.
FIRMWARE: ...Annotato.
```

### Ala di Rianimazione (`reanimation_wing`)

`[CARD]` — L'Ala di Rianimazione: file di lettini vuoti, cavi d'oro spenti.

```
DOC: Soggetti 1-6: memoria residua azzerata. Stabili. Venduti.
VALLI: Erano bravi. Silenziosi. Nessuno di loro sognava.
VALLI: Tu invece sogni, Elia. È questo che ti fa male. Lascia che finisca il lavoro.
ELIA: No.
FIRMWARE: Prima vocalizzazione volontaria dell'ospite. ...Annotato.
```

### Innesto — Coro neurale (`overdrive_upgrade`)

```
SISTEMA: INNESTO ACQUISITO — CORO NEURALE
FIRMWARE: Larghezza di banda raddoppiata. Durante l'Overdrive l'ospite e il firmware condividono il controllo.
ECO: Ti sento. Non come un ordine. Come un'altra mano sullo stesso pennello.
```

## Atto III — La saldatura

### Ufficio dell'Aurea — l'ultimo modello (`owner_last`)

Nell'ascensore di servizio. `[CARD]` — l'ufficio, tre monitor con tre androidi a pezzi.

```
PROPRIETARIO: Tre modelli. Tre rottami. E ogni volta è più veloce.
SICUREZZA: Signore, un'altra firma termica. Reparto Bianco. È lì da nove anni.
PROPRIETARIO: ...Irene.
PROPRIETARIO: Non mandate niente. Voglio vedere chi dei due resta in piedi.
```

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

### Scelta finale (`final_choice`)

```
VALLI: Ultima offerta. Il ripristino è pronto. Esci intero. Esci senza ricordare l'acqua.
FIRMWARE: Decisione fuori dai miei parametri. Per la prima volta, chiedo: cosa vuoi fare?
```

Scelte: `Ripristino` · `Tenere le crepe`

## Finali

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

Condizione: arrivare al boss senza aver mai usato la saldatura d'oro.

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
