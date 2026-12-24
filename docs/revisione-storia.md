# Project Kintsugi — Revisione della storia (proposta)

Proposta del 24/12/2026. **Nel gioco:** tutto, cioè parte A, B1–B5 e lo storyboard C (approvati dall'autore).
**Da provare:** il ritmo della scena dei tre colpi.
Riferimenti: [narrativa.md](narrativa.md), [script.md](script.md), `DIALOGUES` in
`scripts/rooms_data.gd`. Le righe con ➕ sono nuove, quelle con ✏️ cambiano, le altre restano.

## In breve

La storia regge: tema, antagonisti e motivo dei tre colpi sono solidi, e non vanno toccati. I problemi
sono quattro.

1. **La scelta finale è troppo facile.** Nessuno sceglierebbe il Ripristino: il gioco non fa mai venire
   voglia di dimenticare, e non dice mai che ripristinare vuol dire cancellare ECO e Nora.
2. **Valli e Nora mancano per metà gioco.** Prima dell'Atto V Valli ha 3 battute in tutto. Nora ha 4
   messaggi nel Centralino, poi sparisce fino ai finali.
3. **Due fili si perdono.** «Rimozione ECO — programmata» non ha seguito. Il litigio con Nora nemmeno.
4. **Elia sale senza dire perché.** Dopo il «No.» nessuna riga spiega cosa va a cercare nel Reparto Bianco.

## A. Incoerenze da correggere

Tutte verificate nei testi del gioco. Sono modifiche di una o due righe.

| # | Dove | Problema | Correzione |
|---|---|---|---|
| A1 | `centralino_enter` | FIRMWARE dice «Linee esterne scollegate da nove anni», ma Nora ha lasciato 214 messaggi per anni. FIRMWARE non può mentire | ✏️ «Sezione comunicazioni. Linee esterne in sola ricezione da nove anni. Nessuno ha mai risposto.» |
| A2 | `archive_file`, `reanimation_wing` | Nell'Archivio firma «un familiare», nell'Ala firma Elia. Nessuno nota che i moduli sono due | Vedi B2: «stessa mano» |
| A3 | `switchboard`, `ending_white` | L'obiettivo secondario diventa «Rimozione ECO», ma nel finale Bianco torna «non definito» | Vedi B1 |
| A4 | `white_ward` | «Comando rifiutato», eppure l'oro sparisce lo stesso dall'HUD | Vedi B1 |
| A5 | `memory_16` | «...Anche io.» brucia il primo «io» di FIRMWARE, che la bibbia riserva al finale Oro | ✏️ «Destinazione: condivisa.» |
| A6 | `final_choice` | «Fuori dai miei parametri»: stesso problema | ✏️ «Decisione fuori dai parametri. Per la prima volta, una domanda: cosa vuoi fare?» |
| A7 | `memory_9` | La tazza è «oggetto riparato», ma Elia torna giù proprio perché è ancora rotta | ✏️ «Correlazione: oggetto del litigio = oggetto recuperato. Riparazione: mai completata.» |
| A8 | Riquadro dei dialoghi | L'etichetta `NORA` compare tre righe prima che ECO dica «...Nora.», e svela il nome | Etichetta `MESSAGGIO` fino a quella riga |
| A9 | Nomi delle stanze | «Studio di Valli» e «Avamposto di Brando» svelano due nomi prima delle loro scene | «Studio I.V.», «Avamposto». In `brando_meet` etichetta `C4` finché non dice «Brando» |
| A10 | `dog_meet` | Il nome di Chiodo non compare mai a schermo | ➕ `SISTEMA: Targhetta sul canile, a pennarello: «Chiodo. Non si stacca.»` |

## B. Cinque interventi

### B1. Il conto aperto fra ECO e FIRMWARE

*Solo testi.* Nel Centralino ECO chiede «Cosa vuol dire?» e FIRMWARE risponde «Accesso negato». È la
promessa migliore del gioco, e oggi non viene mantenuta. Dopo il «No.» la gerarchia è sospesa: adesso
può rispondere.

`overdrive_upgrade`:

```
SISTEMA: INNESTO ACQUISITO — CORO NEURALE
➕ FIRMWARE: Domanda in sospeso dal Centralino: «Cosa vuol dire?». Risposta: cancellare ECO.
➕ ECO: Lo sapevi.
➕ FIRMWARE: Sì. La procedura è ferma. Non è annullata.
FIRMWARE: Larghezza di banda raddoppiata. Durante l'Overdrive l'ospite e il firmware condividono il controllo.
ECO: Ti sento. Non come un ordine. Come un'altra mano sullo stesso pennello.
```

`white_ward`: l'ordine che arriva da Valli è quello, non un generico «sospendere la saldatura».

```
SISTEMA: Modalità ripristino forzata — sincronizzazione oro sospesa
VALLI: Guarda com'è pulito. Niente crepe, niente polvere, niente ieri.
✏️ FIRMWARE: Comando remoto ricevuto: eseguire Rimozione ECO.
FIRMWARE: Comando in conflitto con l'obiettivo primario: preservare l'ospite.
FIRMWARE: Comando rifiutato.
ECO: Perché?
FIRMWARE: L'ospite è composto anche dalle fratture. Rimuoverle non è preservarlo.
➕ FIRMWARE: L'oro lo spegne la sala. ECO resta.
```

`ending_white`: la procedura arriva in fondo.

```
SISTEMA: Memoria residua: 0%. Ospite stabile.
✏️ FIRMWARE: Obiettivo primario completato. Obiettivo secondario: completato.
```

`ending_gold`: oggi ECO, dopo aver raccontato tutto il passato, tace senza un motivo. Il motivo c'è: non
è più una voce separata.

```
➕ FIRMWARE: Segnale ECO: non rilevato.
➕ ELIA: Sono io.
➕ FIRMWARE: ...Annotato.
FIRMWARE: Io resto. Se l'ospite... se Elia è d'accordo.
ELIA: Resta.
```

### B2. Una domanda che porti Elia in cima

*Solo testi.* In fondo a `reanimation_wing`:

```
FIRMWARE: Discrepanza rilevata: alla data della firma, l'ospite era vivo.
➕ FIRMWARE: Firma del familiare e firma dell'ospite: stessa mano.
➕ ELIA: Di chi?
➕ FIRMWARE: Originale conservato nel Reparto Bianco.
```

Così gli Atti IV e V hanno una meta. E in `valli_truth` il suo «Di chi è?», che c'è già, diventa la seconda
volta che lo chiede: stavolta qualcuno risponde.

### B3. La voglia di dimenticare

*Solo testi, più una condizione.* Tre passi, perché il Ripristino diventi una tentazione vera.

1. In cima alla Cisterna, appena rivissuto l'annegamento (`cistern_end`):

```
➕ ECO: Il pezzo dell'acqua si può togliere?
➕ FIRMWARE: Rimozione selettiva non disponibile.
➕ ECO: Peccato.
```

2. All'interfono (`final_choice`) Valli dice il prezzo, ed ECO non risponde di no:

```
VALLI: Il ripristino è pronto. Stavolta te lo chiedo. Esci intero. Esci senza ricordare l'acqua.
➕ VALLI: Perdi anche le scale. E chi ti chiamava. Stavolta te lo dico prima.
➕ ECO: Se non so chi è, non le devo delle scuse.
```

3. Oggi chi tiene le crepe con troppe poche memorie finisce nel Bianco senza preavviso. Al Montacarichi,
   ultima culla, solo se ne mancano per il finale Oro (senza mai dire quante):

```
➕ ECO: Mancano dei pezzi. Li sento, giù.
➕ FIRMWARE: Le culle sono collegate. Tornare indietro è ancora possibile.
```

### B4. Valli prima di Valli, Nora dopo Nora

*Testi e agganci già esistenti, nessuna immagine nuova. Qui tutte le righe sono nuove.*

**Tre registrazioni di Valli**, senza nome (etichetta `VOCE REGISTRATA`), entrando in tre stanze che oggi
non hanno battute. Costruiscono un mistero (chi parla, se sono tutti morti?) e mostrano la sua gentilezza
prima della sua colpa. La bibbia le prevede già: «le sue registrazioni sono la cosa più gentile del gioco».

Sala di Contenimento, Atto I (`voce_1`):

```
VOCE: Buongiorno, Dodici. Oggi il battito è rimasto quasi un minuto.
VOCE: Non avere fretta. Qui fuori fa ancora freddo.
FIRMWARE: Voce associata a personale deceduto. Data del file: quattro mesi fa.
ECO: I morti non dicono buongiorno.
```

Vasca di Decantazione, Atto II (`voce_2`):

```
VOCE: Ho acceso la pompa e l'ho spenta. È la terza volta. Scusami, Dodici.
VOCE: Se ti sveglio, la prima cosa che senti è l'acqua. Non so ancora come togliertela.
ECO: C'era qualcuno, dall'altra parte del vetro.
```

Laboratorio delle Colture, Atto II (`voce_3`). La Serra è la zona con meno storia, 19 righe in cinque stanze:

```
VOCE: Le piante le annaffio io. Sono le uniche che non mi chiedono chi erano.
VOCE: Tu me lo chiederai. Vorrei una risposta che non faccia male.
FIRMWARE: Correzione: impianto di coltura sorvegliato. Ultima annaffiatura: ieri.
ECO: ...c'è qualcuno.
```

L'ultima riga risponde a «...c'è qualcuno?» dell'intro. Poi, al Centralino, quella voce chiama.

**Quattro messaggi di Nora**, uno per culla, al primo riposo. È FIRMWARE a farli sentire: prima perché
glielo chiedono, poi di sua iniziativa. Così si vedono passare i nove anni e il litigio trova la sua fine.

Varco di Sicurezza (`nora_1`), prima del «No.»:

```
ECO: Ce n'erano altri, di messaggi.
FIRMWARE: Duecentodieci. Archiviati come spam.
ECO: Uno.
FIRMWARE: ...Accesso consentito. Messaggio 19.
NORA: Oggi è passato uno a chiedere di te. Gli ho detto che eri in ritardo.
```

Avamposto (`nora_2`), dopo il «No.»:

```
FIRMWARE: Messaggio 88. Non richiesto. Riproduzione comunque.
NORA: Quel pomeriggio ti ho detto: allora vattene. Intendevo dalla bottega. Non così.
ECO: Avevo già il giubbotto addosso.
```

Atrio del Reparto Bianco (`nora_3`):

```
FIRMWARE: Messaggio 160. La sala chiede silenzio. Richiesta rifiutata.
NORA: Non ho più niente da chiedere. Volevo dirti che oggi c'era il sole sul bancone.
ECO: Quello basso.
```

Montacarichi della Direzione (`nora_4`), ultima culla:

```
FIRMWARE: Messaggio 214. Ricevuto ieri. Non è spam.
NORA: A fine mese staccano la linea. Se devi dirmi qualcosa, sbrigati. Per una volta.
ECO: Arrivo.
```

Adesso c'è una scadenza, e il «Sei lento.» / «Lo so.» del finale Oro diventa la risposta a questo messaggio.

### B5. La risposta la dà il giocatore

*Codice, un suono, forse un fotogramma.* I tre colpi si vedono sul muro (Condotti), si capiscono nel
rapporto (Varco), si usano (Soglia). L'ultimo passo, rispondere, oggi è una riga di SISTEMA: «Elia batte le
nocche sul pavimento». Deve farlo il giocatore. Storyboard qui sotto.

Due ritocchi di testo lo preparano:

- `brando_meet`, dopo «Non ha mai risposto nessuno.»: ➕ `ECO: Io sentivo. Diglielo.` Elia non dice niente, e
  Brando va avanti. È un debito, e si paga da Moretti.
- `moretti_form2`: la spiegazione di FIRMWARE va **prima** dell'accusa. Oggi «Chiedigli quanto l'ho pagato»
  è seguito da un consiglio di combattimento, che ne spegne l'effetto. Deve essere l'ultima riga.

## C. Storyboard: «La risposta» (`moretti_form3`)

- **Obiettivo:** il giocatore perdona Brando con un gesto, senza una battuta che lo spieghi.
- **Formato:** in gioco, inquadratura normale (320×180 px di mondo), niente `[CARD]`. Circa 40 secondi, letture
  comprese. I tempi sono stime, da provare.
- **Stato di partenza:** secondo corpo di Moretti battuto, terzo corpo intoccabile (`MORPH`). Elia a sinistra,
  Brando vicino alla porta a destra, chino sulla carica (`Brando.Pose.CHARGE`), Moretti in mezzo.

| # | Inquadratura e azione | Testo | Suono | Tempo | Passa al successivo quando |
|---|---|---|---|---|---|
| 1 | Le versioni scartate si montano una sull'altra. Scossa. | MORETTI: Versione successiva. Successiva. Successiva. | Metallo, la musica cala | 4 s | [E] |
| 2 | Moretti tende il braccio verso Elia. Le crepe d'oro di Elia si abbassano. | MORETTI: Firmware Aurea, protocollo del proprietario: consegna la memoria residua. / FIRMWARE: Accesso negato. | Solo la voce di FIRMWARE | 5 s | [E] |
| 3 | Le crepe si riaccendono di colpo. | MORETTI: Ti ho costruito io. / FIRMWARE: ...Annotato. | Il battito torna | 4 s | [E] |
| 4 | Brando si alza dalla carica (`STAND`). Moretti resta fermo. | BRANDO: È vero, ragazzo. La chiusa l'ho aperta io. Mi avevano detto che il quartiere era vuoto. | Musica spenta, solo l'ambiente della stanza | 8 s | [E] |
| 5 | Brando guarda altrove (`LOOK_BACK`). | BRANDO: Poi ho battuto undici notti su un vetro, e dietro c'eri tu. | Niente | 5 s | [E], il riquadro si chiude |
| 6 | **Vuoto.** Nessun riquadro, HUD spento, nessuno si muove. | — | Silenzio | 1,5 s | Tempo |
| 7 | **Gioco.** Elia può solo battere. Ogni colpo accende per un attimo le crepe sue e quelle di Brando. | Dopo 4 s senza colpi: ECO: Adesso le mani le hai. Dopo 8 s: compare `{attack}` | Nocche sul pavimento, una per pressione | Libero | Terzo colpo |
| 8 | **La pausa.** Nessuno risponde. | — | Silenzio | 1,6 s, la stessa pausa della Soglia | Tempo |
| 9 | Brando batte tre colpi a sua volta, piano, sulla carica. | — | Tre colpi più lontani | 2 s | Tempo |
| 10 | Brando di fronte. | BRANDO: ...Eri sveglio. | La musica del terzo corpo parte dal ritmo dei colpi | 3 s | [E] |
| 11 | Moretti si muove. Nel petto un filo d'oro. | ECO: Tre colpi, una pausa. Anche lui fa così, guardalo. Nella pausa si apre l'oro. | Il ritmo diventa quello dei suoi attacchi | 4 s | [E], comincia lo scontro |

**Regole del quadro 7**

- Non si può sbagliare: valgono tre pressioni qualsiasi, senza finestra di tempo.
- Non si può restare bloccati: ogni tasto d'azione (attacco, salto, interagisci) conta come colpo.
- I tasti tenuti premuti dal dialogo prima non contano (0,6 s sordi, come nella scelta finale).
- Se si muore e si ritorna, la scena non si ripete: la battuta è già in `memories_read`.

**Tagliato:** la riga di SISTEMA «Elia batte le nocche sul pavimento», perché ora si vede e si fa.

**Com'è nel gioco** (`scripts/entities/answer.gd`, dettagli in [CONTINUARE.md](CONTINUARE.md), «La risposta»).
Differenze dallo storyboard:

- Quadro 2: Moretti non tende il braccio, perché nei suoi fogli non c'è quella posa.
- Quadri 4, 5, 9 e 10: Brando può essere in fondo alla sala, quindi l'inquadratura si sposta su di lui quanto
  basta. I suoi primi colpi si sentono prima di vederlo.
- Quadro 7: Elia è in ginocchio, con due pose che c'erano già. «Adesso le mani le hai.» è un avviso, non un
  riquadro: il gioco non si ferma.
- Quadri 10 e 11: la musica torna in dissolvenza dopo i colpi di Brando, non a tempo con loro.
- Se si esce a metà scena, al ritorno si rigioca. Finita, non torna più.

**Cosa serviva**

| Elemento | Stato |
|---|---|
| Pose di Brando (carica, in piedi, voltato) | Ci sono (`brando.png`) |
| Posa di Elia che batte | Fatta con `hero_hurt.png`: in ginocchio (6), mano a terra (3). Nessun disegno nuovo |
| Suono delle nocche, vicino e lontano | Fatti: `knock` e `knock_far`, dalla stessa registrazione |
| Codice | Fatto: `Answer`, tra `moretti_form3` e il terzo corpo; il dialogo è diviso in due |
| Rischio principale | Il ritmo dei quadri 6–9: controllato nei tempi, da provare con le mani |

## Ordine consigliato

1. **A + B1 + B2 + B3:** testi, etichette e una condizione. Cambia di più la storia con il minor rischio.
2. **B4:** sette scene brevi, agganciate a stanze e culle che esistono già.
3. **B5:** la scena giocata, per ultima, perché vive di ritmo e va provata. *(Nel gioco dal 24/12.)*

## Da decidere con l'autore

- **Ultimo messaggio di Nora «ricevuto ieri».** Aggiunge una scadenza a una storia che oggi non ne ha. Se
  l'attesa deve restare senza tempo, basta togliere la riga sulla linea staccata.
