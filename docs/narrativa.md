# Project Kintsugi — Bibbia narrativa

> *Riparare la frattura rendendola visibile.*

Documento di riferimento per trama, mondo, personaggi e tono. I testi effettivi del gioco
sono in [script.md](script.md); quelli già nel gioco vivono in `scripts/rooms_data.gd`.

## In una frase

Un uomo morto annegato si risveglia in una clinica abbandonata, ricucito con resina d'oro e
pilotato da un'IA medica: per uscire dovrà decidere se tornare com'era prima o accettare di
essere fatto anche delle sue crepe.

## Story spine

- **C'era una volta** Elia, restauratore di ceramiche nella bottega della sorella Nora, in una
  città costiera che affonda un quartiere alla volta.
- **Ogni giorno** riparava le cose degli altri col kintsugi e rimandava le proprie: un lavoro
  vero, una lite con Nora, il coraggio di lasciare la bottega.
- **Un giorno** arrivò la Piena. Nora gli urlò di salire; lui tornò giù a prendere una tazza
  rotta, il primo regalo di lei. Annegò.
- **Per questo** il suo corpo finì all'Istituto Aurea, che col *Progetto Kintsugi* rianimava i
  morti saldandone le fratture con resina conduttiva, guidati da un firmware.
- **Per questo** si risveglia come Soggetto 12, anni dopo il crollo dell'Istituto, con due voci
  in testa: FIRMWARE, che vuole preservare il corpo, ed ECO, quello che resta di lui.
- **Per questo** scopre che il consenso alla donazione è falso, che la dottoressa Valli è
  ancora dentro, e che il "ripristino" che lei promette cancellerebbe ECO per sempre.
- **Finché** nella Sala Operatoria Centrale affronta Soggetto Zero, il corpo perfetto e senza
  crepe visibili di Valli, e sceglie cosa tenere di sé.
- **Da allora** Elia esce in superficie con un nome, due voci e le cicatrici in vista.

## Temi

- **La frattura come storia, non come difetto.** Ogni meccanica ripete il tema: l'Integrità è
  fatta di schegge; ripararsi costa frammenti d'oro; più il corpo si è rotto, più il segnale
  corre veloce (Overdrive, scatto, barriere attraversate perché il corpo conduce).
- **Ripristino contro riparazione.** Valli vuole cancellare le crepe (lacca bianca, corpo
  liscio, nessun passato). Elia impara a mostrarle (oro). È il conflitto centrale e il boss.
- **Il consenso.** Chi decide cosa si fa di un corpo? L'Istituto ha falsificato firme; FIRMWARE
  "chiede il permesso" solo a fine gioco.
- **Lutto e colpa.** Elia è morto tornando indietro per un oggetto. Il gioco gli chiede di
  smettere di tornare indietro.

## Il mondo

- **Quando:** un futuro vicino, mai datato. Tecnologia clinica anni '90 decaduta: CRT, carte
  perforate, cavi, vasche di vetro. Niente ologrammi.
- **Dove:** l'Istituto Ricostruttivo Aurea, scavato sotto una città costiera allagata dalla
  Piena. Piani bassi sommersi, piani alti invasi da tessuto cresciuto fuori controllo.
- **Il Progetto Kintsugi:** rianimare corpi "donati", saldare le fratture con resina
  conduttiva, installare un firmware di controllo. Nato per dare una seconda vita, venduto come
  manodopera che non muore: i *Riparati*.
- **Il crollo:** nove anni prima, durante la Piena. Non un guasto: un sabotaggio. Brando, il
  Soggetto 13 (sigla C4), un ex mercenario rimesso in vita nella vasca accanto a quella di Elia,
  ha ripreso coscienza prima del tempo e ha fatto saltare i laboratori (vedi *Brando*). Nel
  crollo Valli si è innestata da sola per salvarsi. Dopo il crollo se ne sono perse le tracce. I Riparati
  rifiutati (*Rigetti*) e i sistemi di sicurezza (*Custodi*) sono rimasti attivi. Lo staff è
  fuggito. Valli no.
- **L'Aurea esiste ancora.** L'Istituto è in rovina, l'azienda no. Il suo proprietario credeva
  che tra le rovine fossero rimasti solo vecchi droidi e terminali guasti.
- **Il logo dell'Aurea** è un esagono bianco pieno, attraversato da quattro tagli sottili (in alto, in basso e due obliqui ai lati), con un anello esagonale e il centro vuoto, come sul monitor dei Settori di Servizio (`bg_settori`, scelto dall'autore). Si ripete negli ambienti dell'Aurea (Atti IV e V), sugli schermi e nel Reparto Bianco.
- **Regole del mondo:**
  - La resina conduce meglio dei nervi: dove un corpo si è rotto il segnale è più veloce.
  - Le barriere ad arco fermano i corpi vivi, non quelli che conducono.
  - Il firmware non può mentire, ma può non rispondere ("Accesso negato").
  - Un Riparato senza memoria residua (ECO) è stabile e obbediente. Con ECO è imprevedibile:
    per l'Istituto, un difetto.

## Personaggi

### Elia — Soggetto 12 (protagonista)

- 29 anni, restauratore. Giacca bomber verde militare, maglietta nera, cargo strappati,
  anfibi. Crepe d'oro su viso, collo, petto (a X) e avambracci.
- **Vuole:** uscire e ricordare chi era.
- **Ha bisogno di:** smettere di voler tornare "come prima".
- **Difetto:** torna sempre indietro: per gli oggetti, per le scuse, per il passato.
- **Ferita:** è morto tornando a prendere la tazza di Nora mentre lei lo chiamava.
- **Voce:** quasi muto in gioco. Tace per tutti gli Atti I e II; parla per la prima volta
  nell'Ala di Rianimazione («Non ho firmato.») e da lì solo poche battute brevi, sempre nei
  momenti che contano (vedi script). Il silenzio è un'emozione, non un'assenza.

### FIRMWARE (l'IA medica)

- Voce clinica, frasi brevi, numeri, nessun "io" all'inizio.
- **Obiettivo primario:** preservare l'ospite. **Secondario:** "non definito".
- **Arco:** dalla manutenzione alla scelta. Impara la parola *kintsugi* da ECO, poi il concetto
  di consenso. Nel finale usa "io" per la prima volta e chiede il permesso.
- **Regola di scrittura:** non mente mai; quando non vuole rispondere dice "Accesso negato".
  Ogni sua concessione è un "...Annotato." o un "...Accesso consentito."

### ECO (la memoria del corpo)

- Frammenti sensoriali, presente indicativo o imperfetto, mai spiegazioni. Odori, mani, freddo.
- **Arco:** da rumore (ricordi senza senso) a voce (un nome, una scelta). Ogni memoria
  raccolta la rende più nitida.
- **Regola di scrittura:** ECO non sa le cose, le sente. Non usa mai nomi propri prima della
  metà del gioco tranne uno: il suo.

### Dott.ssa Irene Valli — Soggetto Zero (antagonista)

- Chirurga capo del Progetto. Scrive le note a mano nelle cartelle ("La resina conduce meglio
  dei nervi"). Idealista tradita dal consiglio dell'Aurea (cioè dal suo proprietario), poi peggio di loro.
- Si è innestata da sola durante il crollo: corpo laccato di bianco, crepe nascoste. Crede che
  la memoria sia il rigetto e che il dolore sia un errore da correggere.
- **Vuole:** completare Soggetto 12, il primo Riparato stabile *con* ECO, per poi cancellarla e
  avere la prova che si può "ripristinare" un essere umano.
- **Voce:** calda, materna, convincente. Non urla mai. Le sue registrazioni sono la cosa più
  gentile del gioco, ed è questo che le rende inquietanti.

### Brando — il sabotatore (Soggetto 13, sigla interna C4)

- **Chi è:** ex mercenario, sopravvissuto ai test dell'Aurea, nella vasca accanto a quella di
  Elia, con la stessa tecnologia. Ha ripreso coscienza prima del tempo e nove anni fa ha
  sabotato i laboratori: il crollo che ha costretto Valli a innestarsi da sola. Poi è sparito.
- **Ruolo:** il fratello maggiore spezzato di Elia. Stessa vasca, stesso firmware, scelta
  opposta: lui ha distrutto per fermare il progetto, Elia cerca di uscirne senza rompere altro.
- **Prima dell'incontro (Atti I e II) non si vede**, lascia solo tracce:
  - nei terminali dell'Aurea è solo «C4» o «Soggetto 13», nei rapporti sul sabotaggio
    (`incident_report`);
  - nelle stanze: porte forzate, sicurezze aggirate con metodi grezzi da mercenario, vecchi segni
    di detonazione vicino ai condotti.
- **L'arco nell'Atto IV** (un atto tutto per lui: da cameo a comprimario):
  1. **Il rifugio** (`brando_note`): prima dell'Ascensore, Elia trova il suo avamposto
     improvvisato (munizioni, cariche disinnescate, un terminale dell'Aurea sventrato) e una
     nota scritta a mano su Soggetto 12. Nove anni nell'ombra, a mangiare ruggine e sabotare le
     linee di Moretti.
  2. **Il duello interrotto** (`brando_meet`, dopo l'Archivista del Consenso): cala dalla botola
     della cabina e punta l'arma su Elia, credendolo un manichino di Moretti. Chiodo si mette tra
     i due senza abbaiare; Brando vede le crepe d'oro e il cane «con la stessa colla addosso», e
     si ferma. «Nei fascicoli ero C4. Fuori da qui, Brando.»
  3. **La voce di Valli**: nella stessa salita Valli si inserisce nell'interfono di Moretti («Non
     chiudere la cabina, Ettore»). Brando: «La santa del kintsugi. Credevo fosse cenere.»
  4. **L'uscita di scena**: quando la cabina si ferma, gli lancia il badge del Reparto Bianco e
     resta a tenere impegnati gli androidi. Lì dentro non entra: se vedesse Valli con quella lacca,
     farebbe saltare anche l'ascensore. Contro l'ultimo modello dell'Aurea il suo aiuto è «il
     botto»: le torrette si spengono. «Non voltarti. Le crepe ti brillano troppo.»
- **Non muore e non è un boss da battere.** Capisce che Elia ha tenuto qualcosa che lui ha perso.
- **Voce:** secca, stanca, da soldato. Frasi tipo:
  - «Nove anni fa ho fatto saltare la spina e non è bastato. Hanno solo imparato a saldarla meglio.»
  - «Quello che hai addosso non è oro, ragazzo. È un guinzaglio che brilla.»
  - (guardando Chiodo) «Se il cane non ti morde, allora qualcosa di tuo è rimasto.»

### Ettore Moretti — il proprietario dell'Aurea

- Guarda Elia dai monitor del suo ufficio, avvisato dalla sicurezza. È sorpreso: pensava che
  laggiù non ci fosse più niente di vivo.
- Elia viene dalla stessa sezione di Brando, con la stessa tecnologia. Per curiosità, il
  capo dell'Aurea gli manda contro androidi sempre più sofisticati, per misurare cosa sa fare
  davvero.
- Sta sopra Valli: è a capo del consiglio che l'ha tradita. Crede che tra le rovine non sia
  rimasto nessuno, quindi non sa che lei è ancora dentro: lo scopre nell'Atto IV, durante la
  salita di Elia nell'Ascensore, quando la voce di lei entra nel suo interfono (`brando_meet`).
- **Voce:** distaccata, educata, precisa. Misura Elia in tempi e modelli, come un prodotto. È il
  contrario di Valli: lei è calda e vuole curarlo, lui è freddo e vuole solo sapere quanto vale.

### Chiodo (il cane compagno)

- Uno dei vecchi prototipi canini del Progetto, sottoposto allo stesso trattamento di Elia:
  corpo rianimato, fratture saldate con la resina, un firmware. Prima dei Soggetti umani si
  provava sui cani.
- Elia lo incontra nell'Atto II, seduto davanti al suo vecchio canile sulla riva dello Sfioratore, prima dei cani da traccia
  (`dog_meet`). Non attacca; quando Elia riparte, lo segue in ogni stanza.
- Nei combattimenti lo aiuta quando può: non sempre, ha i suoi tempi e le sue paure. Ogni tanto
  ringhia e salta a mordere un nemico vicino. Mai un boss: davanti a quelli resta indietro,
  accucciato, e ringhia. Evita l'acqua. Nessuno lo ferisce.
- Per FIRMWARE è un'anomalia come Elia: un Riparato che si comporta come se ricordasse.
- Per il tema: è la prova che la crepa non è un difetto. Non parla, ma sceglie.
- **Nell'Atto IV**, mentre tutto diventa sterile e metallico, reagisce col corpo: abbaia ai
  vetri blindati, evita il pavimento troppo lucido, si avvicina d'istinto a Brando quando
  riconosce l'odore di polvere da sparo e di vecchia resina della vasca accanto. Nessuna riga di
  dialogo in più: racconta nove anni di storia condivisa.

### Nora (la sorella)

- Mai vista fino al finale. Presente in messaggi vocali lasciati per anni al centralino
  dell'Istituto, che FIRMWARE archivia come "spam".
- È lei che ha urlato il nome dalle scale. È lei che non ha mai firmato nulla.

### Nemici (lore)

- **Rigetti** (crawler): Riparati che il corpo ha rifiutato. Busto di manichino chirurgico su
  telaio da strumentario, crepe rattoppate male con resina rossa. Sono ciò che Elia sarebbe
  senza ECO e senza oro.
- **Custodi** (droni): lampade operatorie armate, sistema di sicurezza ancora convinto che
  l'Istituto sia aperto. Parlano solo con toni di allarme.
- **Gatti da corsia:** gatti robot della pet therapy dell'Istituto, rimasti tra le rovine. Pelo
  sintetico consumato, fusa che gracchiano. Quasi tutti scappano; quelli col firmware guasto
  graffiano. Sono tra i "vecchi droidi" che il proprietario crede di avere laggiù.
- **Cani da traccia:** cani robot che l'Aurea manda giù prima degli androidi, per trovare Elia.
  Nuovi, veloci, a branco; fiutano la resina conduttiva.
- **Androidi dell'Aurea:** mandati dal proprietario per mettere alla prova Elia, sempre più
  sofisticati. Sono gli unici nemici nuovi, costruiti dopo il crollo.
- **Più avanti:** *Lavandai* (pulitori che sciolgono i corpi nell'acido), *Coro* (Riparati
  collegati in rete che ripetono frasi di pazienti), *Soggetto Zero* (boss finale).

## Fascicoli dell'Aurea

Come l'Istituto archivia i personaggi: schede di sistema, da usare per terminali, rapporti e
file recuperati. Sono la voce dell'Aurea, non la verità: dove mentono, lo scopre il giocatore.

**1. Elia — Soggetto 12.** DOC-LAB // S12-ELIA — Stato: Attivo (anomalia rilevata).
Ex restauratore di ceramiche, 29 anni. Recuperato in seguito ad annegamento nella città costiera,
dopo il rientro in una bottega allagata per recuperare un oggetto personale (una tazza rotta).
Il consenso alla rianimazione risulta protocollato e valido. *(Nota a margine, grafia ignota:
verificare firma al Centralino.)* Le fratture strutturali sono state sigillate con resina
conduttiva d'oro. A differenza dei modelli precedenti, il soggetto presenta una persistenza
anomala dell'eco biologica e una risposta non lineare agli ordini di contenimento.

**2. ECO — voce interna (residuo biologico).** LOG-NEUR // ECO-01 — Classificazione:
interferenza residua. Non è un modulo installato dall'Istituto: è ciò che resta della memoria
motoria ed emotiva dell'ospite prima del decesso. Non elabora dati, ma reagisce agli stimoli
(suoni d'acqua, ceramiche, nomi propri). Ha introdotto nel lessico operativo del sistema ospite il
termine «kintsugi». Si raccomanda la soppressione definitiva al completamento della calibrazione.

**3. FIRMWARE — voce interna (IA medica).** LOG-NEUR // FW-12.4 — Classificazione: sistema di
preservazione. Direttiva primaria: mantenere integro l'ospite, gestire la temperatura neurale,
riparare i tessuti danneggiati. Anomalia: il modulo non è programmato per mentire, ma è vincolato
a un parametro di consenso precaricato. Se il soggetto scoprisse che l'autorizzazione d'origine è
alterata, la gerarchia di comando potrebbe invertirsi.

**4. Chiodo — il cane.** DOC-LAB // P-CAN-04 — Stato: disattivo / disperso nei settori bassi.
Vecchio prototipo di validazione per la resina conduttiva. Stesso trattamento applicato a
Soggetto 12, ma privo di interfaccia vocale e di modulo di controllo avanzato. Nota del
personale: «Risponde meglio alle mani sporche di terra che ai comandi del terminale. Lo
chiamavamo Chiodo perché non si stacca da chi decide di seguire.» Segue le tracce olfattive della
resina d'oro nei condotti.

**5. Brando — Soggetto 13 / C4.** DOC-SEC // S13-C4 — Stato: latitante / pericolosità massima.
Ex mercenario. Ospitato nella vasca adiacente a Soggetto 12 durante la prima fase del progetto.
Rapporto d'incidente (nove anni fa): i test hanno indotto una ripresa precoce della coscienza. Il
soggetto ha sabotato le linee di contenimento dei laboratori inferiori causando il crollo
strutturale e la perdita del settore. Nei fascicoli di sicurezza viene identificato
esclusivamente con la sigla C4.

**6. Dott.ssa Irene Valli — Soggetto Zero.** DOC-AUR // ARCH-VALLI — Stato: deceduta durante il
crollo (archivio chiuso). Chirurga capo e mente teorica del Project Kintsugi. Sollevata
dall'incarico dal consiglio d'amministrazione prima dell'incidente. File corrotto (recuperato nel
Reparto Bianco): «Nessuna evacuazione registrata per la Dott.ssa Valli. Rilevati accessi interni
ai sistemi di auto-innesto nove anni fa. Sotto la lacca bianca, i sensori non leggono oro.
Leggono resina nera.»

**7. Ettore Moretti — proprietario dell'Aurea.** DIR-AUR // E.MORETTI — Accesso: livello
Consiglio. Presidente e proprietario dell'Istituto Aurea. Dopo il crollo ha spostato i fondi dalla
bio-riparazione alla robotica di sicurezza e alla sorveglianza autonoma. Comunicazione interna:
«Il passato si archivia. I vecchi prototipi e le falle di contenimento restano sigillati nei
livelli bassi. Se Soggetto 12 risale la struttura, recuperate il telaio. Non voglio più crepe nel
bilancio.»

**8. Nora — sorella di Elia.** MSG-EXT // FILTRO-SPAM — Origine: rete civile esterna
(archiviato). Decine di messaggi vocali e testuali indirizzati a Elia, classificati
automaticamente come spam / interferenza esterna dai filtri dell'Istituto Aurea. Ultimo frammento
leggibile: «...lasciala lì, sta salendo l'acqua. Torna sulle scale, ti prego.»

## Struttura

Cinque atti. L'Atto II è quello già costruito (Serbatoi, Serra, gorilla); la seconda metà è
divisa in tre per dare spazio al punto di non ritorno (III), allo scontro tra Brando e l'Aurea
(IV) e al Reparto Bianco (V). Il piano di dettaglio di Serbatoi, Serra e Centralino è in
[atto-ii.md](atto-ii.md).

**Progressione:** dalla riscoperta della memoria (I–II) alla rottura del controllo (III), la
contro-offensiva con Brando (IV) e la scelta finale nel Reparto Bianco (V).

| Atto | Zone | Innesti e attrezzi | Boss e scontri | Svolta |
|---|---|---|---|---|
| I — Risveglio e debito | Vasca di Risveglio, Condotti, Contenimento, Officina, Archivio | **Saldatura d'oro** (scatto: breve, invulnerabile, attraversa i fasci e rompe le barriere) | Custode Primario (base, tutorial dello scatto) | Elia si sveglia con ECO e FIRMWARE; tracce di C4 nei condotti; la sicurezza avvisa Moretti. |
| II — Le crepe | Serbatoi della Piena, Serra dei Tessuti | **Guanto d'acido / Neutralizzatore** (riduce la corrosione), **Filo d'oro**, **Pistola a resina** | Lavandaio Capo (nuovo, opzionale), Androide Modello 1 (base), gorilla Kintsugi (base, salvato) | ECO ricorda l'annegamento; nello Sfioratore Chiodo comincia a seguire Elia; i cani da traccia dell'Aurea in caccia. |
| III — Punto di non ritorno | Centralino, Ala di Rianimazione | **Osteotomo** (frantuma corazze, recide cavi e nodi di latenza), **Coro neurale** (Overdrive come risonanza condivisa, nell'Ala subito dopo il «No.») | Il Centralino (fase 1, taglio dei cavi) e il Cantore del Coro (fase 2 acustica, nuovo principale) | Il consenso è falso; Valli al telefono; nell'Ala Elia dice «No.»; FIRMWARE impara a chiedere il permesso. |
| IV — Ceneri e acciaio | Settori di servizio, Ascensore di servizio | **Sintonizzatore di soglia** (parata: riflette i coni di luce), **Innesco di trincea** (contrattacco dopo lo scatto), **Saldatura completa** (tetto massimo di slot d'oro, sull'ultimo modello dell'Aurea, prima del Reparto Bianco) | L'Archivista del Consenso (nuovo principale), Brando (duello interrotto), l'ultimo modello dell'Aurea (base, copia le mosse) | L'avamposto di Brando; tregua; Moretti scopre Valli («...Irene.»). |
| V — Lacca e resina | Reparto Bianco, Sala Operatoria Centrale | Nessuno: esito finale, il Sigillo di Kintsugi | La Soglia del Reparto Bianco (filtro sensoriale), Dott.ssa Irene Valli (boss finale), Eco-0 (segreto, nel Deposito degli Scarti dietro l'Officina) | L'oro sparisce dall'HUD: si gioca a ritmo, audio e Chiodo; completare Elia o salvare ECO; epilogo nella bottega di Nora. |

**Coro neurale e Saldatura completa.** Il Coro neurale arriva alla fine dell'Atto III, nell'Ala
di Rianimazione subito dopo il «No.»: è il ponte che trasforma l'Overdrive da guinzaglio di
FIRMWARE a risonanza condivisa con le voci rimaste nell'Istituto. Prima del «No.» l'Overdrive
spingeva a forza; dopo, apre la finestra di risposta neurale con un costo più leggibile, quasi
negoziato. La Saldatura completa (Atto IV, sull'ultimo modello dell'Aurea) è il tetto massimo di
slot d'oro, poco prima che l'HUD dorato sparisca nel Reparto Bianco.

### Boss e scontri

Legenda: **base** = scontri della struttura originale; **nuovo** = aggiunti per il gameplay
(principali o opzionali); **filtro / segreto** = prove speciali e boss nascosti. Ogni boss nuovo è uno
specchio di Elia: un modo sbagliato di essere riparati.

- **Lavandaio Capo / Colosso della Piena** (Atto II, nuovo, opzionale). In una diramazione dei
  Serbatoi, prima o dopo l'Androide Modello 1. Un'unità di bonifica gigantesca: getti d'acido e
  correnti per «ripulire» le vasche. Si vince col posizionamento (pilastri, paratie per non farsi
  sciogliere) più che col danno. Tema: l'ossessione igienica dell'Istituto, che vuole cancellare i
  corpi invece di capirli.
- **Androide Modello 1** (Atto II, base). Nella Camera di Calata, tra Sala Pompe e Galleria dei
  Serbatoi: la prima macchina che Moretti manda giù. In guardia non passa niente; calcola dove sta
  Elia e non corregge più, quindi ogni affondo a vuoto lo lascia scoperto. Tema: la precisione senza
  ripensamento, l'opposto di chi ripara provando e sbagliando.
- **Il Cantore del Coro** (Atto III, nuovo principale: fase 2 del Centralino, subito dopo il
  taglio dei cavi). Un nodo vocale di Coro e cavi strappati che non attacca coi pugni ma con eco,
  latenza e frasi di pazienti: onde sonore che sfasano i comandi o impongono finestre di parata.
  Tema: la memoria collettiva senza un «io», l'opposto di Elia che tiene insieme ECO e FIRMWARE.
  Rende palpabile la scoperta del falso consenso.
- **L'Archivista del Consenso** (Atto IV, nuovo principale). In una sala d'archivio tra
  l'avamposto di Brando e l'Ascensore. Un automa burocratico e chirurgico, con bisturi-scanner e
  proiettori di moduli: «timbra» Elia con coni di luce che bloccano l'Overdrive finché non spezza
  i nodi di trasmissione; sbarre laser. Tema: la carta bollata che rende legale l'abuso.
- **La Soglia del Reparto Bianco** (Atto V, filtro sensoriale, non un boss classico). Nell'atrio
  del Reparto Bianco, appena l'oro sparisce dall'HUD: luci che accecano, sensori di «purezza»,
  allarmi. Si passa con i sensi di Chiodo e il ritmo di ECO, non con l'overclock. Prepara a Valli.
  Nel gioco: tre fasci che a occhio sembrano sempre accesi, sul ritmo «tre colpi, una pausa» (lo
  stesso di chi batteva sul vetro accanto a Elia); Chiodo ringhia mentre bruciano, abbaia e passa
  quando riposano. Nessun nemico nella stanza.
- **Eco-0, il doppio di resina** (segreto). Nel Deposito degli Scarti, dietro una porta
  dell'Officina che si apre solo con tutte le 16 memorie di ECO (l'ultima è nella Sala
  Operatoria). La sagoma di Elia fatta di resina di scarto e frammenti di porcellana: non ha mosse
  sue, ripete quelle di Elia poco più di un secondo dopo, sulle sue stesse orme. Dove lui si è
  fermato lo raggiunge, dove ha colpito colpisce, dove ha fatto lo scatto lascia gocce di resina.
  Le esitazioni della run, messe in scena. Sconfitto si scioglie, e ECO: «Non lo butto via. Tengo
  anche questo.»

### L'Atto IV: l'Aurea come macchina fredda

- **L'ambiente cambia pelle.** La ruggine lascia il posto ad acciaio spazzolato, vetri blindati,
  luci bianche fredde, schermi accesi. L'Aurea non ha mai chiuso: ha sigillato il fallimento
  sotto terra e ha continuato a produrre androidi sopra.
- **Moretti in diretta** (`moretti_live`): non più log d'archivio, ma comunicazioni in tempo
  reale sugli schermi.
- **Il colpo di scena** (`brando_meet`): durante la salita nell'Ascensore la voce distorta di
  Valli si sovrappone all'interfono di Moretti. «...Irene.» Per la prima volta la sua voce
  burocratica si incrina.
- **L'ultimo modello dell'Aurea** non è solo un boss: è la risposta commerciale di Moretti al
  Project Kintsugi. Un'arma identica a Elia, ma senza crepe né ricordi: ciò che l'Aurea vorrebbe
  che fosse. Copia le sue mosse; Brando spegne le torrette dall'alto.

### Beat principali

**Atto I**
1. **Intro** — Riattivazione nella Vasca 12. Prima riga di FIRMWARE, prima di ECO (vedi script).
2. **Officina** — Prima saldatura d'oro. ECO: la tazza rotta. FIRMWARE: "kintsugi".
3. **Archivio** — Il nome: Elia. FIRMWARE lo concede per la prima volta.

**Atto II**
4. **Serbatoi della Piena** — Il livello d'acqua sale a ogni ritorno: ECO ricorda l'annegamento
   a pezzi, una stanza alla volta.
5. **Recinto** — Il gorilla Kintsugi: battuto, non muore; Elia apre il cancello e lo lascia andare.

**Atto III**
6. **Centralino (punto di non ritorno)** — Decine di messaggi vocali di Nora. Il consenso non è
   suo. Valli risponde al telefono.
7. **Ala di Rianimazione** — Il luogo della copertina: i letti vuoti degli altri Soggetti. Sul
   monitor la firma di Elia, sovrascritta, con una data precedente alla Piena. «Non ho firmato.»
   FIRMWARE difende il consenso come parametro di sistema; Elia: «No.» La gerarchia si sospende e
   l'Overdrive smette di spingere (`reanimation_wing`); subito dopo, il Coro neurale.

**Atto IV**
8. **Settori di servizio** — Moretti parla in diretta dagli schermi (`moretti_live`). L'avamposto
   di Brando e la sua nota su Soggetto 12 (`brando_note`).
9. **Ascensore di servizio** — Dopo l'Archivista del Consenso, l'imboscata di Brando, fermata
   dalle crepe d'oro e da Chiodo. Valli si inserisce nell'interfono di Moretti: «...Irene.»
   Brando lancia a Elia il badge del Reparto Bianco e resta a fermare gli androidi
   (`brando_meet`). L'ultimo modello dell'Aurea, con il botto di Brando che spegne le torrette.

**Atto V**
10. **Reparto Bianco** — Tutto è liscio, laccato, senza crepe. Il colore oro sparisce dall'HUD:
   FIRMWARE viene forzato in modalità "ripristino".
11. **Sala Operatoria** — Soggetto Zero. Durante lo scontro la lacca di Valli si spacca e sotto
   c'è resina nera: non oro.
12. **Scelta** — Valli offre il ripristino: completare Elia o salvare ECO. Il finale dipende da
   quante memorie di ECO il giocatore ha recuperato.

### Finali

- **Oro (finale vero, ≥ 12 memorie di ECO):** Elia rifiuta. FIRMWARE, per la prima volta, dice
  "io" e chiede il permesso di restare. In superficie c'è la bottega, mezza allagata. Nora sul
  terzo gradino delle scale.
- **Bianco (ripristino, oppure < 12 memorie):** Elia torna intero. Esce perfetto, silenzioso, obbediente.
  Supera Nora sulle scale senza riconoscerla. FIRMWARE: "Obiettivo primario completato.
  Obiettivo secondario: non definito."
- **Crepa (segreto, tenere le crepe senza essersi mai riparato con l'oro):** Elia si rompe del tutto e i
  frammenti vengono raccolti da Nora, che li salda nella bottega. Ultimo frame: una tazza con
  una crepa d'oro a forma di X.

## Regole di scrittura

- **Italiano asciutto.** Frasi corte. Nessuna spiegazione che il gioco può mostrare.
- **Una idea per riga di dialogo**, massimo ~120 caratteri (sta nel box a 640×360).
- **Sottotesto:** ECO non dice mai "mi manca mia sorella". Dice "Il terzo gradino scricchiolava".
- **FIRMWARE non ha emozioni, ha anomalie.** Le sue "emozioni" sono pause ("...") e concessioni.
- **Valli non è mai crudele in modo esplicito.** È gentile e sbagliata.
- **I nomi propri sono ricompense:** "Elia", "Nora" e "Valli" compaiono la prima volta come
  momenti, non come informazioni.
- **Niente testi in inglese nel gioco**, salvo le scritte di sistema già stampate dall'Istituto.
